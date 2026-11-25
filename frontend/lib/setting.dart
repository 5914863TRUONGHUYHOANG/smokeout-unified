import 'package:material_ui/material_ui.dart';

import 'my.dart' show ProfileScreen;
import 'services/api_client.dart';
import 'services/notification_service.dart';

// -------------------------------------------------------------
// 설정 화면 (Settings Screen) - 백엔드 연동
// -------------------------------------------------------------
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _updatingToggle = false;

  Future<void> _updateNotifications({
    bool? exerciseReminder,
    bool? quitReminder,
    bool? rankingAlert,
  }) async {
    if (_updatingToggle) return;
    final current = AppSession.instance.summary?.notifications ??
        const NotificationSettingsData(
          exerciseReminder: true,
          quitReminder: true,
          rankingAlert: false,
        );
    final next = NotificationSettingsData(
      exerciseReminder: exerciseReminder ?? current.exerciseReminder,
      quitReminder: quitReminder ?? current.quitReminder,
      rankingAlert: rankingAlert ?? current.rankingAlert,
    );

    setState(() => _updatingToggle = true);
    try {
      await AppSession.instance.updateNotificationSettings(next);
      await NotificationService.instance.syncFromSettings(
        next,
        requestPermissionIfNeeded: true,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('설정 저장 실패: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _updatingToggle = false);
    }
  }

  Future<void> _claimMilestones() async {
    try {
      final res = await AppSession.instance.claimMilestones();
      if (!mounted) return;
      final msg = res.totalPointsGranted > 0
          ? '금연 마일스톤 보상 +${res.totalPointsGranted}P를 획득했어요!'
          : '현재 받을 수 있는 새 보상이 없습니다. (연속 금연 ${res.smokeFreeDays}일)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: const Color(0xFF3B5323)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  void _logout() {
    AppSession.instance.logout();
    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
  }

  void _showInfoDialog(String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFDFDF6),
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSession.instance,
      builder: (context, _) {
        final summary = AppSession.instance.summary;
        final nickname = summary?.user.nickname ?? '사용자';
        final email = summary?.user.email ?? 'user@example.com';
        final totalPoints = summary?.points.totalPoints ?? 0;
        final notif = summary?.notifications ??
            const NotificationSettingsData(
              exerciseReminder: true,
              quitReminder: true,
              rankingAlert: false,
            );

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6F0),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF4F6F0),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF3B5323)),
              onPressed: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
            ),
            title: const Text(
              '설정',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3B5323),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '더 나은 금연과 운동을 위한 설정을 관리해요!',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  // 프로필 카드 영역
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: Color(0xFFD6E5D0),
                          child: Icon(
                            Icons.person,
                            size: 32,
                            color: Color(0xFF556B2F),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nickname,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E1B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                email,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5EFE2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.edit,
                                    size: 14, color: Color(0xFF556B2F)),
                                SizedBox(width: 4),
                                Text(
                                  '프로필 수정',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF556B2F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 알림 설정 섹션
                  Row(
                    children: [
                      const Icon(Icons.notifications,
                          color: Color(0xFF3B5323), size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        '알림 설정',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B5323),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () async {
                          final ok = await NotificationService.instance
                              .showTestNotification();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? '테스트 알림을 보냈어요!'
                                    : '알림 권한을 허용해 주세요.',
                              ),
                              backgroundColor: ok
                                  ? const Color(0xFF3B5323)
                                  : Colors.redAccent,
                            ),
                          );
                        },
                        icon: const Icon(Icons.notifications_none,
                            size: 16, color: Color(0xFF556B2F)),
                        label: const Text(
                          '알림 테스트',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF556B2F),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.notifications_active,
                              color: Color(0xFF3B5323)),
                          title: const Text('운동 알림',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: const Text('추천 운동 및 운동 시간 알림을 받아요',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                          value: notif.exerciseReminder,
                          activeThumbColor: const Color(0xFF556B2F),
                          onChanged: (v) =>
                              _updateNotifications(exerciseReminder: v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.smoke_free,
                              color: Color(0xFF3B5323)),
                          title: const Text('금연 알림',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: const Text('금연 상태와 팁을 알려드려요',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                          value: notif.quitReminder,
                          activeThumbColor: const Color(0xFF556B2F),
                          onChanged: (v) =>
                              _updateNotifications(quitReminder: v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.emoji_events,
                              color: Color(0xFF3B5323)),
                          title: const Text('랭킹 알림',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: const Text('주간 랭킹 업데이트를 알려드려요',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                          value: notif.rankingAlert,
                          activeThumbColor: const Color(0xFF556B2F),
                          onChanged: (v) =>
                              _updateNotifications(rankingAlert: v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 포인트 및 혜택 섹션
                  const Row(
                    children: [
                      Icon(Icons.star, color: Color(0xFF3B5323), size: 20),
                      SizedBox(width: 8),
                      Text(
                        '포인트 및 혜택',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B5323),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _claimMilestones,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.monetization_on,
                              color: Colors.amber, size: 36),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('보유 크레딧',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15)),
                                SizedBox(height: 2),
                                Text('탭하여 금연 마일스톤 보상을 확인하세요!',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5EFE2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${formatNumber(totalPoints)} P >',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3B5323)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 앱 정보 섹션
                  const Row(
                    children: [
                      Icon(Icons.settings_suggest,
                          color: Color(0xFF3B5323), size: 20),
                      SizedBox(width: 8),
                      Text(
                        '앱 정보',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B5323),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const ListTile(
                          leading: Icon(Icons.info_outline,
                              color: Color(0xFF3B5323)),
                          title: Text('버전 정보'),
                          trailing: Text('v1.0.0',
                              style: TextStyle(color: Colors.grey)),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined,
                              color: Color(0xFF3B5323)),
                          title: const Text('개인정보 처리방침'),
                          trailing: const Icon(Icons.arrow_forward_ios,
                              size: 16, color: Colors.grey),
                          onTap: () => _showInfoDialog(
                            '개인정보 처리방침',
                            'Smoke Out은 금연 기록과 맞춤형 운동 추천 제공을 위해 '
                                '이메일, 닉네임, 체력 및 건강 주의사항 정보만을 안전하게 저장합니다.',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.support_agent,
                              color: Color(0xFF3B5323)),
                          title: const Text('고객센터'),
                          trailing: const Icon(Icons.arrow_forward_ios,
                              size: 16, color: Colors.grey),
                          onTap: () => _showInfoDialog(
                            '고객센터',
                            '문의사항이 있으시면 smokeoutapp@gmail.com 으로 연락해 주세요.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 로그아웃 버튼 영역
                  Center(
                    child: TextButton.icon(
                      onPressed: _logout,
                      icon:
                          const Icon(Icons.logout, color: Color(0xFF556B2F)),
                      label: const Text(
                        '로그아웃',
                        style: TextStyle(
                            color: Color(0xFF556B2F),
                            fontWeight: FontWeight.bold),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFE5EFE2),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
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
