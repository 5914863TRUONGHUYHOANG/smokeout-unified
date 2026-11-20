import 'package:material_ui/material_ui.dart';

import 'services/api_client.dart';

class HomeStatusScreen extends StatefulWidget {
  const HomeStatusScreen({super.key});

  @override
  State<HomeStatusScreen> createState() => _HomeStatusScreenState();
}

class _HomeStatusScreenState extends State<HomeStatusScreen> {
  bool _busy = false;

  Future<void> _claimMilestones() async {
    setState(() => _busy = true);
    try {
      final result = await AppSession.instance.claimMilestones();
      if (!mounted) return;
      final msg = result.totalPointsGranted > 0
          ? '축하해요! 금연 보상 +${result.totalPointsGranted}P를 획득했어요!'
          : '현재 받을 수 있는 새 마일스톤 보상이 없습니다. (연속 금연 ${result.smokeFreeDays}일)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: const Color(0xFF3F5C2B)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _recordSmoke() async {
    final cigsCtrl = TextEditingController(text: '1');
    final causeCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFDFDF6),
        title: const Text('흡연 기록하기'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cigsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '피운 개비 수'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: causeCtrl,
              decoration: const InputDecoration(labelText: '원인/상황 (선택)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('기록'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final cigs = int.tryParse(cigsCtrl.text.trim()) ?? 1;
    setState(() => _busy = true);
    try {
      await AppSession.instance.recordSmokeLog(
        cigarettesSmoked: cigs > 0 ? cigs : 1,
        triggerCause: causeCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('흡연 기록이 저장되었습니다. 다시 시작해봐요!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSession.instance,
      builder: (context, _) {
        final summary = AppSession.instance.summary;
        final days = summary?.smoking.smokeFreeDays ?? 0;
        final cigs = summary?.smoking.cigarettesAvoided ?? 0;
        final saved = summary?.smoking.savedMoney ?? 0;
        final nextDay = summary?.points.nextMilestoneDay;
        final nextPts = summary?.points.nextMilestonePoints;

        return AlertDialog(
          backgroundColor: const Color(0xFFFDFDF6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            '금연 현황 상세보기',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3F5C2B),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row('금연 유지 일수', '$days일'),
              const SizedBox(height: 10),
              _row('참은 담배', '${formatNumber(cigs)}개비'),
              const SizedBox(height: 10),
              _row('절약한 금액', '${formatNumber(saved)}원'),
              if (nextDay != null && nextPts != null) ...[
                const SizedBox(height: 10),
                _row('다음 금연 보상', '$nextDay일 달성 시 +${nextPts}P'),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy ? null : _recordSmoke,
                      child: const Text('흡연 기록', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5B7E3D),
                        foregroundColor: Colors.white,
                        elevation: 0,
                      ),
                      onPressed: _busy ? null : _claimMilestones,
                      child: const Text('보상 받기', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기'),
            ),
          ],
        );
      },
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF5F5F55))),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF3F5C2B),
          ),
        ),
      ],
    );
  }
}
