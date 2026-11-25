import 'dart:math' as math;

import 'home_smoke_sataus.dart';
import 'services/api_client.dart';
import 'services/health_sync_service.dart';

import 'package:material_ui/material_ui.dart';

// 기존 홈 화면 (백엔드 /api/me/summary 실시간 연동)
class HomeScreen extends StatelessWidget {
  final VoidCallback onGoToExercise;
  final VoidCallback onGoToRanking;

  const HomeScreen({
    super.key,
    required this.onGoToExercise,
    required this.onGoToRanking,
  });

  static const Color cream = Color.fromRGBO(248, 248, 236, 1.0);
  static const Color card = Color.fromRGBO(253, 253, 246, 1.0);
  static const Color darkGreen = Color.fromRGBO(63, 92, 43, 1.0);
  static const Color green = Color.fromRGBO(91, 126, 61, 1.0);
  static const Color lightGreen = Color.fromRGBO(232, 242, 207, 1.0);
  static const Color litGreen = Color(0xFFEEF2DE);
  static const Color borderGreen = Color.fromRGBO(210, 220, 190, 1.0);
  static const Color textGray = Color.fromRGBO(95, 95, 85, 1.0);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSession.instance,
        HealthSyncService.instance,
      ]),
      builder: (context, _) {
        final summary = AppSession.instance.summary;
        final smokeDays = summary?.smoking.smokeFreeDays ?? 0;
        final cigsAvoided = summary?.smoking.cigarettesAvoided ?? 0;
        final savedMoney = summary?.smoking.savedMoney ?? 0;
        final currentRank = summary?.points.currentRank ?? 1;
        final todaySteps = HealthSyncService.instance.hasSynced
            ? HealthSyncService.instance.liveSteps
            : math.max(
                summary?.activity.todaySteps ?? 0,
                HealthSyncService.instance.liveSteps,
              );
        final todayCalories = HealthSyncService.instance.hasSynced
            ? HealthSyncService.instance.liveCalories
            : math.max(
                summary?.activity.todayCalories ?? 0,
                HealthSyncService.instance.liveCalories,
              );
        final todayMinutes = summary?.activity.todayExerciseMinutes ?? 0;

        return Scaffold(
          backgroundColor: cream,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: cream,
            elevation: 0,
            toolbarHeight: 130,
            titleSpacing: 0,
            title: Stack(
              children: [
                Image.asset(
                  'assets/SmokeOut_banner.png',
                  width: double.infinity,
                  height: 130,
                  fit: BoxFit.cover,
                ),
                const Positioned(
                  left: 25,
                  top: 25,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 15),
                      Row(
                        children: [
                          Text(
                            'Smoke Out',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: darkGreen,
                            ),
                          ),
                          Icon(Icons.eco, color: green, size: 22),
                        ],
                      ),
                      SizedBox(height: 5),
                      Text(
                        '조금씩 더 건강한 나를 위해',
                        style: TextStyle(fontSize: 12, color: textGray),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: RefreshIndicator(
            color: green,
            onRefresh: () async {
              await HealthSyncService.instance.syncTodaySteps(
                forceBackendSync: true,
              );
              await AppSession.instance.refreshSummary();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // ==================================================
                  // 금연 현황
                  // ==================================================
                  Container(
                    height: 124,
                    margin: const EdgeInsets.fromLTRB(6, 3, 6, 6),
                    padding: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderGreen, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.leaderboard_outlined,
                              color: darkGreen,
                              size: 21,
                            ),
                            const SizedBox(width: 2),
                            const Text(
                              '금연 현황',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              margin: const EdgeInsets.only(right: 5),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: lightGreen,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) =>
                                        const HomeStatusScreen(),
                                  );
                                },
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '상세보기',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: darkGreen,
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 17,
                                      color: darkGreen,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 74,
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.calendar_month,
                                      color: darkGreen,
                                      size: 22,
                                    ),
                                    const Text(
                                      '금연한 일',
                                      style: TextStyle(
                                          fontSize: 12, color: textGray),
                                    ),
                                    Text(
                                      '$smokeDays일',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: darkGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                  width: 1, height: 60, color: borderGreen),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      'assets/smoke_free.png',
                                      width: 24,
                                      height: 24,
                                    ),
                                    const Text(
                                      '참은 담배',
                                      style: TextStyle(
                                          fontSize: 12, color: textGray),
                                    ),
                                    Text(
                                      '${formatNumber(cigsAvoided)}개비',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: darkGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                  width: 1, height: 60, color: borderGreen),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.payment,
                                      color: darkGreen,
                                      size: 22,
                                    ),
                                    const Text(
                                      '아낀 금액',
                                      style: TextStyle(
                                          fontSize: 12, color: textGray),
                                    ),
                                    Text(
                                      '${formatNumber(savedMoney)}원',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: darkGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ==================================================
                  // 랭킹 + 운동하기
                  // ==================================================
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onGoToRanking,
                          child: Container(
                            height: 110,
                            margin: const EdgeInsets.fromLTRB(6, 3, 3, 5),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: litGreen,
                              borderRadius: BorderRadius.circular(17),
                              border:
                                  Border.all(color: borderGreen, width: 1.5),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.emoji_events,
                                  size: 43,
                                  color: darkGreen,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '랭킹',
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: darkGreen,
                                        ),
                                      ),
                                      const Text(
                                        '현재 나의 순위',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: textGray,
                                        ),
                                      ),
                                      Text(
                                        '$currentRank위',
                                        style: const TextStyle(
                                          fontSize: 23,
                                          fontWeight: FontWeight.bold,
                                          color: darkGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 28,
                                  color: darkGreen,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: onGoToExercise,
                          child: Container(
                            height: 110,
                            margin: const EdgeInsets.fromLTRB(3, 3, 6, 5),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: green,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.fitness_center,
                                    size: 43, color: cream),
                                SizedBox(width: 5),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '운동하기',
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: cream,
                                        ),
                                      ),
                                      Text(
                                        '오늘도 금연 성공해요!',
                                        style: TextStyle(
                                            fontSize: 10, color: cream),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: cream,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ==================================================
                  // 운동 현황
                  // ==================================================
                  Container(
                    height: 165,
                    margin: const EdgeInsets.fromLTRB(6, 3, 6, 5),
                    padding: const EdgeInsets.fromLTRB(7, 5, 7, 8),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderGreen, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.directions_run,
                              color: darkGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 3),
                            const Text(
                              '운동 현황',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: lightGreen,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                todayMinutes > 0
                                    ? '오늘 $todayMinutes분 운동!'
                                    : '오늘도 화이팅!',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: darkGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: litGreen,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.directions_walk,
                                        size: 38,
                                        color: darkGreen,
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              '오늘의 걸음 수',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: textGray,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${formatNumber(todaySteps)} 걸음',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: darkGreen,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: litGreen,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.local_fire_department,
                                        size: 34,
                                        color: darkGreen,
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              '오늘의 소모 칼로리',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: textGray,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${formatNumber(todayCalories)} kcal',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: darkGreen,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),

                  // ==================================================
                  // 금연의 이로움
                  // ==================================================
                  Container(
                    margin: const EdgeInsets.fromLTRB(6, 3, 6, 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(239, 246, 220, 1.0),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderGreen, width: 1.5),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.eco, color: darkGreen, size: 23),
                            SizedBox(width: 4),
                            Text(
                              '금연의 이로움',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3),
                        Text(
                          '금연을 시작한 순간부터 몸은 회복되기 시작해요.',
                          style: TextStyle(fontSize: 10, color: textGray),
                        ),
                        SizedBox(height: 12),
                        _BenefitItem(
                          time: '20분',
                          text: '혈압과 심장박동이 정상으로 돌아오고 손발 체온이 상승합니다.',
                        ),
                        _BenefitItem(
                          time: '12시간',
                          text: '혈중 산소량이 정상으로 올라가고 일산화탄소 수치가 정상화됩니다.',
                        ),
                        _BenefitItem(
                          time: '2주~3개월',
                          text: '혈액순환이 원활해지고 폐 기능이 향상됩니다.',
                        ),
                        _BenefitItem(
                            time: '1년', text: '심장마비 및 심장병 발생 위험이 감소합니다.'),
                        _BenefitItem(
                            time: '10년', text: '폐암 및 각종 암 위험이 크게 낮아집니다.'),
                        _BenefitItem(
                            time: '15년', text: '심혈관질환 위험이 비흡연자 수준으로 낮아집니다.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final String time;
  final String text;

  const _BenefitItem({required this.time, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 65,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              color: HomeScreen.green,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              time,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: HomeScreen.cream,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 10,
                height: 1.3,
                color: HomeScreen.textGray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
