import 'package:material_ui/material_ui.dart';

import 'forgot_password.dart';
import 'services/api_client.dart';

/* ============================================================
  Theme Colors — global constants used across all screens
   ============================================================ */
const Color cream = Color(0xFFF8F7E9);
const Color card = Color(0xFFFDFDF6);
const Color darkGreen = Color(0xFF315C29);
const Color mainGreen = Color(0xFF4D8039);
const Color green = Color(0xFF587B3D);
const Color lightGreen = Color(0xFFE5F0D1);
const Color paleGreen = Color(0xFFF5F9E9);
const Color litGreen = Color(0xFFEEF2DE);
const Color borderGreen = Color(0xFFD2DDBD);
const Color grayText = Color(0xFF777B70);
const Color mutedText = Color(0xFF77796D);

/* ============================================================
  1) LOGIN SCREEN
   ============================================================ */
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;

    setState(() => _isLoading = true);
    try {
      await AppSession.instance.login(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      _message(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _message(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : darkGreen,
      ),
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: c, width: w),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFAAA99D), fontSize: 14),
      prefixIcon: Icon(icon, color: green, size: 21),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFFFEF8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: b(borderGreen),
      enabledBorder: b(borderGreen),
      focusedBorder: b(green, 1.7),
      errorBorder: b(Colors.redAccent),
      focusedErrorBorder: b(Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paleGreen,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    const MascotHeader(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 25, 26, 28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                '다시 만나요! 🍃',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: darkGreen,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                '오늘도 건강한 나를 위해 시작해요.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: mutedText,
                                ),
                              ),
                              const SizedBox(height: 25),
                              const FieldLabel('이메일'),
                              const SizedBox(height: 9),
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: _decoration(
                                  hint: '이메일을 입력하세요',
                                  icon: Icons.mail_outline_rounded,
                                ),
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) return '이메일을 입력해 주세요.';
                                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch(text)) {
                                    return '올바른 이메일을 입력해 주세요.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 19),
                              const FieldLabel('비밀번호'),
                              const SizedBox(height: 9),
                              TextFormField(
                                controller: _password,
                                obscureText: _hidePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _login(),
                                decoration: _decoration(
                                  hint: '비밀번호를 입력하세요',
                                  icon: Icons.lock_outline_rounded,
                                  suffix: IconButton(
                                    onPressed: () => setState(
                                      () => _hidePassword = !_hidePassword,
                                    ),
                                    icon: Icon(
                                      _hidePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: mutedText,
                                      size: 21,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return '비밀번호를 입력해 주세요.';
                                  }
                                  if (value.length < 6) {
                                    return '비밀번호는 6자 이상 입력해 주세요.';
                                  }
                                  return null;
                                },
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _isLoading
                                      ? null
                                      : () async {
                                          final result = await Navigator.push<
                                              Map<String, String>>(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ForgotPasswordScreen(
                                                initialEmail:
                                                    _email.text.trim(),
                                              ),
                                            ),
                                          );
                                          if (!mounted || result == null) {
                                            return;
                                          }
                                          final resetEmail =
                                              result['email'] ?? '';
                                          if (resetEmail.isNotEmpty) {
                                            _email.text = resetEmail;
                                          }
                                          _password.clear();
                                          _message(
                                            result['message'] ??
                                                '비밀번호가 변경되었습니다. 새 비밀번호로 로그인해 주세요.',
                                          );
                                        },
                                  child: const Text(
                                    '비밀번호 찾기',
                                    style: TextStyle(
                                      color: green,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 55,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '로그인',
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                              const SizedBox(height: 21),
                              const Row(
                                children: [
                                  Expanded(child: Divider(color: borderGreen)),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 13,
                                    ),
                                    child: Text(
                                      '아직 회원이 아니신가요?',
                                      style: TextStyle(
                                        color: mutedText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: borderGreen)),
                                ],
                              ),
                              const SizedBox(height: 17),
                              OutlinedButton(
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const SignupScreen(),
                                          ),
                                        );
                                      },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: darkGreen,
                                  minimumSize: const Size.fromHeight(52),
                                  side: const BorderSide(
                                    color: borderGreen,
                                    width: 1.3,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: const Text(
                                  '회원가입',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 23),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.eco_rounded,
                                    size: 15,
                                    color: green,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    '작은 변화가 만드는 건강한 내일',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/* ============================================================
  2) SIGNUP SCREEN (백엔드 /api/auth/signup 연동)
   ============================================================ */
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nickname = TextEditingController();
  final _dailyCigs = TextEditingController(text: '10');
  final _packPrice = TextEditingController(text: '4500');

  String _fitnessLevel = 'BEGINNER';
  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _nickname.dispose();
    _dailyCigs.dispose();
    _packPrice.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;

    setState(() => _isLoading = true);
    try {
      await AppSession.instance.signup(
        email: _email.text.trim(),
        password: _password.text,
        nickname: _nickname.text.trim(),
        dailyCigaretteCount: int.tryParse(_dailyCigs.text.trim()) ?? 10,
        packPrice: int.tryParse(_packPrice.text.trim()) ?? 4500,
        fitnessLevel: _fitnessLevel,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _decoration(String hint, IconData icon, {Widget? suffix}) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFAAA99D), fontSize: 14),
      prefixIcon: Icon(icon, color: green, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFFFEF8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: b(borderGreen),
      enabledBorder: b(borderGreen),
      focusedBorder: b(green, 1.6),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paleGreen,
      appBar: AppBar(
        backgroundColor: paleGreen,
        elevation: 0,
        title: const Text(
          '회원가입',
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: darkGreen),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '금연 여정을 시작해요 🌱',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '입력한 정보는 금연 현황 계산과 AI 맞춤 운동 추천에 사용됩니다.',
                      style: TextStyle(fontSize: 13, color: mutedText),
                    ),
                    const SizedBox(height: 20),
                    const FieldLabel('닉네임'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nickname,
                      decoration:
                          _decoration('2자 이상 닉네임', Icons.person_outline),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.length < 2) return '닉네임은 2자 이상 입력해 주세요.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const FieldLabel('이메일'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _decoration(
                          '이메일을 입력하세요', Icons.mail_outline_rounded),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
                          return '올바른 이메일을 입력해 주세요.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const FieldLabel('비밀번호'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _password,
                      obscureText: _hidePassword,
                      decoration: _decoration(
                        '6자 이상 비밀번호',
                        Icons.lock_outline_rounded,
                        suffix: IconButton(
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: mutedText,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if ((v ?? '').length < 6) {
                          return '비밀번호는 6자 이상 입력해 주세요.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FieldLabel('하루 흡연량 (개비)'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _dailyCigs,
                                keyboardType: TextInputType.number,
                                decoration: _decoration(
                                    '예: 10', Icons.smoke_free_outlined),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FieldLabel('담배 1갑 가격 (원)'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _packPrice,
                                keyboardType: TextInputType.number,
                                decoration: _decoration(
                                    '예: 4500', Icons.payments_outlined),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const FieldLabel('평소 체력 수준 (AI 운동 추천 기준)'),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'BEGINNER', label: Text('초급')),
                        ButtonSegment(
                            value: 'INTERMEDIATE', label: Text('중급')),
                        ButtonSegment(value: 'ADVANCED', label: Text('고급')),
                      ],
                      selected: {_fitnessLevel},
                      onSelectionChanged: (s) =>
                          setState(() => _fitnessLevel = s.first),
                      showSelectedIcon: false,
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                '가입하고 시작하기',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        color: darkGreen,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/* ---------- Login header (mascot) ---------- */
class MascotHeader extends StatelessWidget {
  const MascotHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: HeaderClipper(),
      child: Container(
        width: double.infinity,
        height: 295,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F2DE), Color(0xFFE0E9C8)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              bottom: -45,
              child: _hill(190, 115, const Color(0xFFD6E1BD)),
            ),
            Positioned(
              right: -25,
              bottom: -60,
              child: _hill(220, 145, const Color(0xFFC8D8AA)),
            ),
            Positioned(left: 12, top: 22, child: _leaf(25, -0.6)),
            Positioned(left: 42, top: 120, child: _leaf(17, 0.5)),
            Positioned(right: 34, top: 30, child: _leaf(24, 0.8)),
            Positioned(right: 24, top: 145, child: _leaf(17, -0.5)),
            Positioned(
              left: 27,
              top: 33,
              child: Row(
                children: [
                  const Text(
                    'Smoke Out',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.0,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Transform.rotate(
                    angle: -0.35,
                    child: const Icon(
                      Icons.eco_rounded,
                      color: green,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 29,
              top: 78,
              child: Text(
                '조금씩 더 건강한 나를 위해',
                style: TextStyle(color: mutedText, fontSize: 14),
              ),
            ),
            Positioned(
              right: -30,
              bottom: 10,
              child: Image.asset(
                'assets/cat_mascot.png',
                width: 250,
                height: 250,
                errorBuilder: (_, __, ___) => const SizedBox(
                  width: 150,
                  height: 150,
                  child: Center(
                    child: Text('🌱🐱', style: TextStyle(fontSize: 64)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hill(double width, double height, Color color) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.vertical(
            top: Radius.elliptical(width, height),
          ),
        ),
      );

  Widget _leaf(double size, double angle) => Transform.rotate(
        angle: angle,
        child:
            Icon(Icons.eco_rounded, size: size, color: const Color(0xFFA8BE80)),
      );
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 17)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 7,
        size.width,
        size.height - 17,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
