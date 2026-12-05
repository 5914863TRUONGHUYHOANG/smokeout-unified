import { pool, tx } from '../db.js';

const weeklyRewards = new Map([
  [1, 100],
  [2, 70],
  [3, 50],
]);
const KST_OFFSET_MS = 9 * 60 * 60 * 1000;

export function weeklySettlementDate(now = new Date()) {
  const kst = new Date(now.getTime() + KST_OFFSET_MS);
  if (kst.getUTCDay() !== 0 || kst.getUTCHours() < 22) return null;
  return kst.toISOString().slice(0, 10);
}

export function calculateWeeklyAwards(scores) {
  let previousPoints = null;
  let rank = 0;

  return scores
    .filter(({ weekly_points }) => Number(weekly_points) > 0)
    .sort((a, b) => Number(b.weekly_points) - Number(a.weekly_points)
      || String(a.user_id).localeCompare(String(b.user_id)))
    .flatMap((score, index) => {
      const points = Number(score.weekly_points);
      if (points !== previousPoints) rank = index + 1;
      previousPoints = points;
      const reward = weeklyRewards.get(rank);
      return reward ? [{ userId: score.user_id, rank, points: reward }] : [];
    });
}

export async function ensureWeeklyRankingTables() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS weekly_ranking_settlements (
      week_ending DATE PRIMARY KEY,
      completed_at TIMESTAMPTZ NOT NULL DEFAULT now()
    )
  `);
  await pool.query(`
    ALTER TABLE point_logs
    DROP CONSTRAINT IF EXISTS point_logs_point_type_check
  `);
  await pool.query(`
    ALTER TABLE point_logs
    ADD CONSTRAINT point_logs_point_type_check
    CHECK (point_type IN (
      'AI_EXERCISE', 'QUIT_MILESTONE', 'SMOKE_FREE_MILESTONE',
      'ATTENDANCE', 'ATTENDANCE_MILESTONE', 'DAILY_EXERCISE_GOAL',
      'WEEKLY_RANKING'
    ))
  `);
}

export async function settleWeeklyRanking(now = new Date()) {
  const weekEnding = weeklySettlementDate(now);
  if (!weekEnding) return { settled: false, reason: 'NOT_DUE' };

  return tx(async (client) => {
    const { rowCount } = await client.query(
      `INSERT INTO weekly_ranking_settlements(week_ending)
       VALUES($1::date)
       ON CONFLICT (week_ending) DO NOTHING`,
      [weekEnding],
    );
    if (!rowCount) return { settled: false, reason: 'ALREADY_SETTLED' };

    await client.query('LOCK TABLE user_ranks IN EXCLUSIVE MODE');
    const { rows } = await client.query(
      `SELECT user_id, weekly_points
       FROM user_ranks
       WHERE weekly_points > 0
       ORDER BY weekly_points DESC, user_id ASC`,
    );
    const awards = calculateWeeklyAwards(rows);

    for (const award of awards) {
      const { rowCount: inserted } = await client.query(
        `INSERT INTO point_logs(user_id, point_type, points, reference_id, idempotency_key, earned_on)
         VALUES($1, 'WEEKLY_RANKING', $2, $3, $4, $5::date)
         ON CONFLICT (idempotency_key) WHERE idempotency_key IS NOT NULL DO NOTHING`,
        [
          award.userId,
          award.points,
          award.rank,
          `WEEKLY_RANKING:${weekEnding}:${award.userId}`,
          weekEnding,
        ],
      );
      if (inserted) {
        await client.query(
          `UPDATE user_ranks
           SET total_points = total_points + $2,
               monthly_points = monthly_points + $2
           WHERE user_id = $1`,
          [award.userId, award.points],
        );
      }
    }

    await client.query('UPDATE user_ranks SET weekly_points = 0, updated_at = now()');
    return { settled: true, weekEnding, awards };
  });
}
