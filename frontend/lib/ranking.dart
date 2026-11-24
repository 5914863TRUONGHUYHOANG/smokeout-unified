import 'package:material_ui/material_ui.dart';

import 'services/api_client.dart';

// -------------------------------------------------------------
// 랭킹 화면 (RankingScreen) - 백엔드 /api/rankings 연동
// -------------------------------------------------------------
class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  bool _isThisWeek = true; // 이번 주 / 전체 탭 상태
  bool _loading = true;
  String? _error;
  List<RankingEntry> _rankings = const [];

  @override
  void initState() {
    super.initState();
    AppSession.instance.addListener(_onSessionChanged);
    _loadRankings();
  }

  @override
  void dispose() {
    AppSession.instance.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted && AppSession.instance.isLoggedIn && !_loading) {
      _loadRankings(silent: true);
    }
  }

  Future<void> _loadRankings({bool silent = false}) async {
    if (!AppSession.instance.isLoggedIn) return;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final list =
          await AppSession.instance.fetchRankings(weekly: _isThisWeek);
      if (!mounted) return;
      setState(() {
        _rankings = list;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _switchPeriod(bool isThisWeek) async {
    if (_isThisWeek == isThisWeek) return;
    setState(() => _isThisWeek = isThisWeek);
    await _loadRankings();
  }

  Future<void> _claimMilestones() async {
    try {
      final res = await AppSession.instance.claimMilestones();
      if (!mounted) return;
      final msg = res.totalPointsGranted > 0
          ? '금연 마일스톤 보상 +${res.totalPointsGranted}P를 획득했어요!'
          : '현재 받을 수 있는 새 금연 보상이 없습니다. (연속 금연 ${res.smokeFreeDays}일)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: const Color(0xFF4A5D3F)),
      );
      await _loadRankings(silent: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUserId = AppSession.instance.userId;
    final summary = AppSession.instance.summary;
    final myPoints = _isThisWeek
        ? (summary?.points.weeklyPoints ?? 0)
        : (summary?.points.totalPoints ?? 0);

    final first = _rankings.isNotEmpty ? _rankings[0] : null;
    final second = _rankings.length > 1 ? _rankings[1] : null;
    final third = _rankings.length > 2 ? _rankings[2] : null;
    final rest =
        _rankings.length > 3 ? _rankings.sublist(3) : const <RankingEntry>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F0),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF4A5D3F),
          onRefresh: () async {
            await AppSession.instance.refreshSummary();
            await _loadRankings();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 상단 타이틀 및 고양이 캐릭터 영역
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.emoji_events,
                                color: Color(0xFF4A5D3F), size: 28),
                            SizedBox(width: 8),
                            Text(
                              '랭킹',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B4E32),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          '운동하고 포인트를 모아보세요!',
                          style:
                              TextStyle(fontSize: 13, color: Color(0xFF7A8B6F)),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: 100,
                      height: 70,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Positioned(
                            bottom: 0,
                            left: 0,
                            child: Container(
                              width: 60,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE2EAD8),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(30),
                                  topRight: Radius.circular(30),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 80,
                              height: 45,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD4E2C7),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(50),
                                  topRight: Radius.circular(40),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 5,
                            child: SizedBox(
                              width: 65,
                              height: 65,
                              child: Image.asset(
                                'assets/running_cat.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.pets,
                                      color: Color(0xFF4A5D3F), size: 40);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 이번 주 / 전체 토글 버튼
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2EAD8),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _switchPeriod(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _isThisWeek
                                  ? const Color(0xFF4A5D3F)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Text(
                              '이번 주',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _isThisWeek
                                    ? Colors.white
                                    : const Color(0xFF7A8B6F),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _switchPeriod(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: !_isThisWeek
                                  ? const Color(0xFF4A5D3F)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Text(
                              '전체',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: !_isThisWeek
                                    ? Colors.white
                                    : const Color(0xFF7A8B6F),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF4A5D3F)),
                    ),
                  )
                else if (_error != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.wifi_off_rounded,
                            color: Colors.grey, size: 36),
                        const SizedBox(height: 8),
                        Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _loadRankings,
                          icon: const Icon(Icons.refresh),
                          label: const Text('다시 시도'),
                        ),
                      ],
                    ),
                  )
                else if (_rankings.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text(
                        '아직 랭킹 데이터가 없습니다. 운동을 완료하고 첫 포인트를 모아보세요!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF7A8B6F)),
                      ),
                    ),
                  )
                else ...[
                  // 상위 1, 2, 3위 포디움 영역
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (second != null)
                        _buildTopRankItem(
                          rank: '${second.rank}',
                          name: second.nickname,
                          score: '${formatNumber(second.points)} P',
                          color: const Color(0xFF8FA182),
                          radius: 28,
                          isMe: second.userId == myUserId,
                        )
                      else
                        const SizedBox(width: 72),
                      if (first != null)
                        Transform.translate(
                          offset: const Offset(0, -10),
                          child: _buildFirstRankItem(
                            name: first.nickname,
                            score: '${formatNumber(first.points)} P',
                            isMe: first.userId == myUserId,
                          ),
                        ),
                      if (third != null)
                        _buildTopRankItem(
                          rank: '${third.rank}',
                          name: third.nickname,
                          score: '${formatNumber(third.points)} P',
                          color: const Color(0xFFB5A28D),
                          radius: 28,
                          isMe: third.userId == myUserId,
                        )
                      else
                        const SizedBox(width: 72),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 4위부터 순위 리스트
                  if (rest.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (int i = 0; i < rest.length; i++) ...[
                            _buildRankRow(rest[i],
                                isMe: rest[i].userId == myUserId),
                            if (i != rest.length - 1)
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                                color: Color(0xFFF0F4EC),
                              ),
                          ],
                        ],
                      ),
                    ),
                ],

                const SizedBox(height: 16),

                // 하단 나의 포인트 배너 (탭 시 금연 마일스톤 보상 수령)
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: _claimMilestones,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A5D3F),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.monetization_on,
                                color: Colors.amber, size: 36),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('나의 포인트 (탭하여 금연 보상 확인)',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                                SizedBox(height: 2),
                                Text('조금만 더 힘내세요!',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          '${formatNumber(myPoints)} P >',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFirstRankItem({
    required String name,
    required String score,
    required bool isMe,
  }) {
    return Column(
      children: [
        const Icon(Icons.emoji_events, color: Colors.amber, size: 30),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: Color(0xFF4A5D3F),
              child: CircleAvatar(
                radius: 33,
                backgroundColor: Color(0xFFE5EFE2),
                child: Icon(Icons.pets, color: Color(0xFF4A5D3F), size: 32),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
              ),
              child: const Text('1',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: Colors.white)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          isMe ? '$name (나)' : name,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF3B4E32)),
        ),
        const SizedBox(height: 2),
        Text(score,
            style: const TextStyle(fontSize: 13, color: Color(0xFF7A8B6F))),
      ],
    );
  }

  Widget _buildTopRankItem({
    required String rank,
    required String name,
    required String score,
    required Color color,
    required double radius,
    required bool isMe,
  }) {
    return Column(
      children: [
        const SizedBox(height: 34),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: radius,
              backgroundColor: color.withValues(alpha: 0.3),
              child: CircleAvatar(
                radius: radius - 3,
                backgroundColor: color,
                child: const Icon(Icons.person, color: Colors.white, size: 24),
              ),
            ),
            CircleAvatar(
              radius: 11,
              backgroundColor: Colors.white,
              child: Text(rank,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 11, color: color)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          isMe ? '$name (나)' : name,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF3B4E32)),
        ),
        const SizedBox(height: 2),
        Text(score,
            style: const TextStyle(fontSize: 13, color: Color(0xFF7A8B6F))),
      ],
    );
  }

  Widget _buildRankRow(RankingEntry entry, {required bool isMe}) {
    return Container(
      color: isMe ? const Color(0xFFE5EFE2) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${entry.rank}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isMe ? const Color(0xFF3B4E32) : Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 16),
          CircleAvatar(
            radius: 20,
            backgroundColor:
                isMe ? const Color(0xFF4A5D3F) : const Color(0xFFF0F4EC),
            child: Icon(
              isMe ? Icons.pets : Icons.person,
              color: isMe ? Colors.white : const Color(0xFF8FA182),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          if (isMe) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: Color(0xFF3B4E32),
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: const Text('나',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              entry.nickname,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF3B4E32),
              ),
            ),
          ),
          Text(
            '${formatNumber(entry.points)} P',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF4A5D3F),
            ),
          ),
        ],
      ),
    );
  }
}
