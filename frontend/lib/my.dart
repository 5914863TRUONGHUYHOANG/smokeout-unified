import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'services/api_client.dart';
import 'setting.dart' show SettingsScreen;

const Color green = Color(0xFF5E8B45);
const Color lightGreen = Color(0xFFECF3E5);
const Color background = Color(0xFFF3F6EB);

class ProfilePhoto {
  static final ValueNotifier<Uint8List?> image =
      ValueNotifier<Uint8List?>(null);

  static Future<void> pickImage() async {
    final picker = ImagePicker();

    final XFile? selectedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (selectedImage != null) {
      image.value = await selectedImage.readAsBytes();
    }
  }
}

class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSession.instance,
      builder: (context, _) {
        final summary = AppSession.instance.summary;
        final nickname = summary?.user.nickname ?? '사용자';
        final email = summary?.user.email ?? 'user@example.com';
        final smokeDays = summary?.smoking.smokeFreeDays ?? 0;
        final savedMoney = summary?.smoking.savedMoney ?? 0;
        final exerciseCount = summary?.activity.totalExerciseCount ?? 0;
        final exerciseMinutes = summary?.activity.totalExerciseMinutes ?? 0;
        final currentRank = summary?.points.currentRank ?? 1;

        return Scaffold(
          backgroundColor: background,
          body: SafeArea(
            child: RefreshIndicator(
              color: green,
              onRefresh: () => AppSession.instance.refreshSummary(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Text(
                              'Smoke Out',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: green,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.eco, color: green),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: green,
                            size: 26,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'MY',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '나의 금연 여정을 확인해 보세요!',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Profile Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: _cardDecoration(),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            ValueListenableBuilder<Uint8List?>(
  valueListenable: ProfilePhoto.image,
  builder: (context, photo, child) {
    return CircleAvatar(
      radius: 34,
      backgroundColor: const Color(0xFFE5EDD8),
      backgroundImage: photo != null ? MemoryImage(photo) : null,
      child: photo == null
          ? const Icon(
              Icons.person,
              size: 46,
              color: Color(0xFF7CA065),
            )
          : null,
    );
  },
),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          nickname,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.eco,
                                        color: green,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    email,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: lightGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      '🌿 금연 도전 중',
                                      style: TextStyle(
                                        color: green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 18,
                              color: Colors.black45,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // My Smoking Record
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2E7),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '나의 금연 기록',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: _smokingStat(
                                  '$smokeDays일',
                                  '금연 유지 일수',
                                ),
                              ),
                              Expanded(
                                child: _smokingStat(
                                  '${formatNumber(savedMoney)}원',
                                  '절약한 금액',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // My Activity
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: _cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '나의 활동',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 18),
                          _activityItem(
                            Icons.directions_walk,
                            '총 운동 횟수',
                            '${formatNumber(exerciseCount)}회',
                          ),
                          const Divider(
                            height: 30,
                            color: Color(0xFFEEEEEE),
                          ),
                          _activityItem(
                            Icons.access_time,
                            '누적 운동 시간',
                            '${formatNumber(exerciseMinutes)}분',
                          ),
                          const Divider(
                            height: 30,
                            color: Color(0xFFEEEEEE),
                          ),
                          _activityItem(
                            Icons.emoji_events_outlined,
                            '나의 랭킹',
                            '$currentRank위',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '지금도 충분히 잘하고 있어요! ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7CA065),
                            ),
                          ),
                          Icon(
                            Icons.favorite,
                            color: Color(0xFF7CA065),
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _smokingStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4F805C),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _activityItem(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 30, color: const Color(0xFF5D8464)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

// ==========================================
// PROFILE SCREEN (백엔드 /api/profile 연동)
// ==========================================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Map<String, String> _healthFlagLabels = {
    'HEART_CONDITION': '심장 질환',
    'HYPERTENSION': '고혈압',
    'ASTHMA': '천식',
    'PREGNANCY': '임신',
    'JOINT_PAIN': '관절 통증',
    'BACK_PAIN': '허리 통증',
  };

  late TextEditingController _nicknameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _dailyCigsCtrl;
  late TextEditingController _packPriceCtrl;
  late String _fitnessLevel;
  late Set<String> _healthFlags;

  bool _isEditing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _syncFromSession();
  }

  void _syncFromSession() {
    final user = AppSession.instance.summary?.user;
    _nicknameCtrl = TextEditingController(text: user?.nickname ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _dailyCigsCtrl = TextEditingController(
      text: (user?.dailyCigaretteCount ?? 10).toString(),
    );
    _packPriceCtrl = TextEditingController(
      text: (user?.packPrice ?? 4500).toString(),
    );
    _fitnessLevel = user?.fitnessLevel ?? 'BEGINNER';
    _healthFlags = Set<String>.from(user?.healthFlags ?? const []);
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _emailCtrl.dispose();
    _dailyCigsCtrl.dispose();
    _packPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_nicknameCtrl.text.trim().length < 2 || _emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('닉네임(2자 이상)과 이메일을 올바르게 입력해 주세요.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await AppSession.instance.updateProfile(
        nickname: _nicknameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        dailyCigaretteCount: int.tryParse(_dailyCigsCtrl.text.trim()),
        packPrice: int.tryParse(_packPriceCtrl.text.trim()),
        fitnessLevel: _fitnessLevel,
        healthFlags: _healthFlags.toList(),
      );
      if (!mounted) return;
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('프로필이 서버에 저장되었습니다!'),
          backgroundColor: green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Text(
          '프로필 관리',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        leading: const BackButton(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
  child: GestureDetector(
    onTap: () async {
      await ProfilePhoto.pickImage();
    },
    child: ValueListenableBuilder<Uint8List?>(
      valueListenable: ProfilePhoto.image,
      builder: (context, photo, child) {
        return Stack(
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: const Color(0xFFE5EDD8),
              backgroundImage:
                  photo != null ? MemoryImage(photo) : null,
              child: photo == null
                  ? const Icon(
                      Icons.person,
                      size: 70,
                      color: Color(0xFF7CA065),
                    )
                  : null,
            ),
            const Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 17,
                backgroundColor: green,
                child: Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        );
      },
    ),
  ),
),
            const SizedBox(height: 28),
            _profileField('닉네임', _nicknameCtrl, Icons.person_outline),
            const SizedBox(height: 18),
            _profileField('이메일', _emailCtrl, Icons.email_outlined),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _profileField(
                    '하루 흡연량 (개비)',
                    _dailyCigsCtrl,
                    Icons.smoke_free_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _profileField(
                    '담배 1갑 가격 (원)',
                    _packPriceCtrl,
                    Icons.payments_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              '체력 수준 (AI 운동 추천 기준)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'BEGINNER', label: Text('초급')),
                ButtonSegment(value: 'INTERMEDIATE', label: Text('중급')),
                ButtonSegment(value: 'ADVANCED', label: Text('고급')),
              ],
              selected: {_fitnessLevel},
              onSelectionChanged: _isEditing
                  ? (s) => setState(() => _fitnessLevel = s.first)
                  : null,
              showSelectedIcon: false,
            ),
            const SizedBox(height: 22),
            const Text(
              '건강 주의사항 (해당 시 안전한 운동만 추천)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _healthFlagLabels.entries.map((entry) {
                final selected = _healthFlags.contains(entry.key);
                return FilterChip(
                  label: Text(entry.value),
                  selected: selected,
                  selectedColor: lightGreen,
                  checkmarkColor: green,
                  onSelected: _isEditing
                      ? (v) => setState(() {
                            if (v) {
                              _healthFlags.add(entry.key);
                            } else {
                              _healthFlags.remove(entry.key);
                            }
                          })
                      : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _saving
                    ? null
                    : () {
                        if (_isEditing) {
                          _saveProfile();
                        } else {
                          setState(() => _isEditing = true);
                        }
                      },
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditing ? '저장하기' : '프로필 수정',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  final user = AppSession.instance.summary?.user;
                  setState(() {
                    _nicknameCtrl.text = user?.nickname ?? '';
                    _emailCtrl.text = user?.email ?? '';
                    _dailyCigsCtrl.text =
                        (user?.dailyCigaretteCount ?? 10).toString();
                    _packPriceCtrl.text = (user?.packPrice ?? 4500).toString();
                    _fitnessLevel = user?.fitnessLevel ?? 'BEGINNER';
                    _healthFlags =
                        Set<String>.from(user?.healthFlags ?? const []);
                    _isEditing = false;
                  });
                },
                child: const Text('취소', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _profileField(
    String title,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: !_isEditing,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: green),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
