// 더 이상 수정 안 해도 돼요!!!!!!

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'login.dart'
    show
        FieldLabel,
        borderGreen,
        card,
        darkGreen,
        green,
        lightGreen,
        mutedText,
        paleGreen;
import 'services/api_client.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordScreen({
    super.key,
    this.initialEmail = '',
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _email;
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  int _step = 0; // 0: 이메일 입력, 1: 인증 코드 확인, 2: 새 비밀번호 입력
  bool _isLoading = false;
  bool _hideNewPassword = true;
  bool _hideConfirmPassword = true;

  String _verifiedEmail = '';
  String _verifiedCode = '';
  String? _devCodeHint;

  Timer? _countdownTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _countdownTimer?.cancel();
    setState(() => _remainingSeconds = seconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  String _formatRemaining(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : darkGreen,
      ),
    );
  }

  Future<void> _sendCode({bool isResend = false}) async {
    if (!isResend && !_emailFormKey.currentState!.validate()) return;
    if (_isLoading) return;

    final emailText = (isResend ? _verifiedEmail : _email.text).trim();
    setState(() => _isLoading = true);
    try {
      final result = await AppSession.instance.requestPasswordReset(
        email: emailText,
      );
      if (!mounted) return;
      _verifiedEmail = result.email;
      _devCodeHint = result.devCode;
      if (isResend) {
        _code.clear();
      }
      setState(() => _step = 1);
      _startTimer(result.expiresInSeconds);
      _showSnack(
        isResend ? '인증 코드를 다시 발송했습니다.' : result.message,
      );
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyCode() async {
    if (!_codeFormKey.currentState!.validate() || _isLoading) return;
    if (_remainingSeconds <= 0) {
      _showSnack('인증 코드가 만료되었습니다. 재발송 버튼을 눌러 주세요.', isError: true);
      return;
    }

    final codeText = _code.text.trim();
    setState(() => _isLoading = true);
    try {
      await AppSession.instance.verifyPasswordResetCode(
        email: _verifiedEmail,
        code: codeText,
      );
      if (!mounted) return;
      _verifiedCode = codeText;
      setState(() => _step = 2);
      _showSnack('이메일 인증이 완료되었습니다. 새 비밀번호를 설정해 주세요.');
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!_passwordFormKey.currentState!.validate() || _isLoading) return;

    setState(() => _isLoading = true);
    try {
      final message = await AppSession.instance.confirmPasswordReset(
        email: _verifiedEmail,
        code: _verifiedCode,
        newPassword: _newPassword.text,
      );
      if (!mounted) return;
      _countdownTimer?.cancel();
      Navigator.pop<Map<String, String>>(context, {
        'email': _verifiedEmail,
        'message': message,
      });
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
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
      errorBorder: b(Colors.redAccent),
      focusedErrorBorder: b(Colors.redAccent),
    );
  }

  Widget _buildStepIndicator() {
    const labels = ['이메일 입력', '인증 코드', '비밀번호 변경'];
    return Row(
      children: List.generate(labels.length * 2 - 1, (index) {
        if (index.isOdd) {
          final done = (index ~/ 2) < _step;
          return Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: done ? green : borderGreen,
            ),
          );
        }
        final stepIdx = index ~/ 2;
        final isActive = stepIdx == _step;
        final isDone = stepIdx < _step;
        return Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isDone || isActive ? green : card,
                border: Border.all(
                  color: isDone || isActive ? green : borderGreen,
                  width: 1.5,
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isDone
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : Text(
                      '${stepIdx + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.white : mutedText,
                      ),
                    ),
            ),
            const SizedBox(height: 5),
            Text(
              labels[stepIdx],
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive || isDone ? darkGreen : mutedText,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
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
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '가입한 이메일을 입력해 주세요 ✉️',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '입력하신 이메일로 6자리 비밀번호 재설정 인증 코드를 보내드립니다.',
            style: TextStyle(fontSize: 13.5, color: mutedText, height: 1.45),
          ),
          const SizedBox(height: 24),
          const FieldLabel('이메일'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _sendCode(),
            decoration: _decoration(
              hint: '가입하신 이메일을 입력하세요',
              icon: Icons.mail_outline_rounded,
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return '이메일을 입력해 주세요.';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                return '올바른 이메일을 입력해 주세요.';
              }
              return null;
            },
          ),
          const SizedBox(height: 26),
          _buildPrimaryButton(
            label: '인증 코드 받기',
            onPressed: _sendCode,
          ),
        ],
      ),
    );
  }

  Widget _buildCodeStep() {
    final isExpired = _remainingSeconds <= 0;
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '인증 코드를 입력해 주세요 🔐',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_verifiedEmail 로 발송된 6자리 인증 코드를 입력해 주세요.',
            style: const TextStyle(
              fontSize: 13.5,
              color: mutedText,
              height: 1.45,
            ),
          ),
          if (_devCodeHint != null && _devCodeHint!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderGreen),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: darkGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '개발 모드(SMTP 미설정) 인증 코드: $_devCodeHint',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: darkGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const FieldLabel('인증 코드 (6자리)'),
              Text(
                isExpired
                    ? '인증 시간 만료'
                    : '남은 시간 ${_formatRemaining(_remainingSeconds)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isExpired ? Colors.redAccent : green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _code,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _verifyCode(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 8,
              color: darkGreen,
            ),
            decoration: _decoration(
              hint: '000000',
              icon: Icons.verified_user_outlined,
            ).copyWith(counterText: ''),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (!RegExp(r'^\d{6}$').hasMatch(text)) {
                return '6자리 숫자 인증 코드를 입력해 주세요.';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        _countdownTimer?.cancel();
                        setState(() {
                          _step = 0;
                          _code.clear();
                          _devCodeHint = null;
                        });
                      },
                child: const Text(
                  '이메일 변경',
                  style: TextStyle(color: mutedText, fontSize: 13),
                ),
              ),
              TextButton(
                onPressed: _isLoading ? null : () => _sendCode(isResend: true),
                child: const Text(
                  '인증 코드 재발송',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildPrimaryButton(
            label: '인증 확인',
            onPressed: _verifyCode,
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStep() {
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '새 비밀번호를 설정해 주세요 🔑',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_verifiedEmail 계정의 새 비밀번호를 입력해 주세요.',
            style: const TextStyle(
              fontSize: 13.5,
              color: mutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          const FieldLabel('새 비밀번호'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _newPassword,
            obscureText: _hideNewPassword,
            textInputAction: TextInputAction.next,
            decoration: _decoration(
              hint: '6자 이상 새 비밀번호',
              icon: Icons.lock_outline_rounded,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _hideNewPassword = !_hideNewPassword),
                icon: Icon(
                  _hideNewPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: mutedText,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').length < 6) {
                return '비밀번호는 6자 이상 입력해 주세요.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          const FieldLabel('새 비밀번호 확인'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _confirmPassword,
            obscureText: _hideConfirmPassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _resetPassword(),
            decoration: _decoration(
              hint: '새 비밀번호를 한 번 더 입력하세요',
              icon: Icons.lock_reset_rounded,
              suffix: IconButton(
                onPressed: () => setState(
                  () => _hideConfirmPassword = !_hideConfirmPassword,
                ),
                icon: Icon(
                  _hideConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: mutedText,
                ),
              ),
            ),
            validator: (value) {
              if (value != _newPassword.text) {
                return '비밀번호가 일치하지 않습니다.';
              }
              return null;
            },
          ),
          const SizedBox(height: 26),
          _buildPrimaryButton(
            label: '비밀번호 변경하기',
            onPressed: _resetPassword,
          ),
        ],
      ),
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
          '비밀번호 찾기',
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: darkGreen),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStepIndicator(),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderGreen),
                    ),
                    child: switch (_step) {
                      0 => _buildEmailStep(),
                      1 => _buildCodeStep(),
                      _ => _buildPasswordStep(),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
