import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

const _ink = Color(0xFF0F172A);
const _body = Color(0xFF334155);
const _muted = Color(0xFF64748B);
const _cardShadow = [
  BoxShadow(color: Color(0x0F0F172A), blurRadius: 24, offset: Offset(0, 8)),
];

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(4, (_) => FocusNode());

  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!(_phoneFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(repoProvider).requestOtp(_phoneController.text.trim());
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _loading = false;
      });
      _otpFocusNodes.first.requestFocus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorText(e, 'Could not send OTP. Please try again.');
      });
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpControllers.map((c) => c.text.trim()).join();
    if (otp.length != 4) {
      setState(() => _error = 'Enter the 4-digit OTP.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rider = await ref
          .read(repoProvider)
          .verifyOtp(_phoneController.text.trim(), otp);
      if (!mounted) return;
      if (rider != null) {
        await ref.read(sessionProvider.notifier).login(rider.id);
        if (!mounted) return;
        context.go('/home');
      } else {
        context.go('/signup', extra: _phoneController.text.trim());
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorText(e, 'Could not verify OTP');
      });
    }
  }

  Future<void> _useDemo(String phone) async {
    _phoneController.text = phone;
    await _sendOtp();
    if (!_otpSent) return;
    _fillDemoOtp();
    await _verifyOtp();
  }

  void _fillDemoOtp() {
    const demo = '1234';
    for (var i = 0; i < 4; i++) {
      _otpControllers[i].text = demo[i];
    }
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PoolUpColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _ink),
          onPressed: () => context.go('/intro'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: _FadeIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Brand(),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _otpSent
                          ? _buildOtpStep(context)
                          : _buildPhoneStep(context),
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

  Widget _errorLine() => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 16, color: PoolUpColors.danger),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _error!,
                style:
                    const TextStyle(color: PoolUpColors.danger, fontSize: 13),
              ),
            ),
          ],
        ),
      );

  Widget _primaryButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        onPressed: _loading ? null : onPressed,
        child: _loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    String? label,
    String? hint,
    String? prefix,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefix,
      counterText: '',
      filled: true,
      fillColor: Colors.white,
      enabledBorder: border(PoolUpColors.border),
      focusedBorder: border(PoolUpColors.primaryGreen, 1.5),
      errorBorder: border(PoolUpColors.danger),
      focusedErrorBorder: border(PoolUpColors.danger, 1.5),
      border: border(PoolUpColors.border),
    );
  }

  Widget _buildPhoneStep(BuildContext context) {
    return Form(
      key: _phoneFormKey,
      child: Column(
        key: const ValueKey('phone-step'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sign in with your phone',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _ink,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'We will send a quick verification code to sign you in.',
            style: TextStyle(fontSize: 15, color: _body, height: 1.4),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: _ink,
              letterSpacing: 0.5,
            ),
            decoration: _fieldDecoration(
              label: 'Mobile number',
              prefix: '+91 ',
              hint: '9000000001',
            ),
            validator: (v) {
              final cleaned = (v ?? '').trim();
              if (cleaned.length != 10) {
                return 'Enter a valid 10-digit Indian mobile number';
              }
              return null;
            },
          ),
          if (_error != null) _errorLine(),
          const SizedBox(height: 20),
          _primaryButton('Send OTP', _sendOtp),
          const SizedBox(height: 24),
          const Text(
            'DEMO ACCOUNTS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: _muted,
            ),
          ),
          const SizedBox(height: 12),
          _DemoCard(
            icon: Icons.person_rounded,
            title: 'Continue as Ravi · Rider',
            onTap: _loading ? null : () => _useDemo('9000000001'),
          ),
          const SizedBox(height: 12),
          _DemoCard(
            icon: Icons.two_wheeler_rounded,
            title: 'Continue as Sai Teja · Driver',
            onTap: _loading ? null : () => _useDemo('9000000002'),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep(BuildContext context) {
    return Column(
      key: const ValueKey('otp-step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verify OTP',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sent to +91 ${_phoneController.text.trim()}',
          style: const TextStyle(fontSize: 15, color: _body),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: PoolUpColors.primaryGreenSoft,
            borderRadius: BorderRadius.circular(99),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.key_rounded,
                size: 16,
                color: PoolUpColors.primaryGreenDark,
              ),
              SizedBox(width: 8),
              Text(
                'Demo OTP: 1234',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: List.generate(4, (i) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 12),
                child: TextField(
                  controller: _otpControllers[i],
                  focusNode: _otpFocusNodes[i],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _fieldDecoration().copyWith(
                    contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  onChanged: (val) {
                    if (val.isNotEmpty && i < 3) {
                      _otpFocusNodes[i + 1].requestFocus();
                    } else if (val.isEmpty && i > 0) {
                      _otpFocusNodes[i - 1].requestFocus();
                    }
                  },
                ),
              ),
            );
          }),
        ),
        if (_error != null) _errorLine(),
        const SizedBox(height: 24),
        _primaryButton('Verify & Continue', _verifyOtp),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _otpSent = false;
                  _error = null;
                });
              },
              icon: const Icon(Icons.edit_rounded, size: 16),
              label: const Text('Change number'),
            ),
            TextButton.icon(
              onPressed: () {
                _fillDemoOtp();
                _verifyOtp();
              },
              icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
              label: const Text('Fill 1234'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: PoolUpColors.primaryGreen,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3316A34A),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.directions_car_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'PoolUp',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _ink,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _DemoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _DemoCard({required this.icon, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: PoolUpColors.primaryGreenSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: PoolUpColors.primaryGreenDark),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Demo account · OTP 1234',
                        style: TextStyle(fontSize: 13, color: _muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: _muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FadeIn extends StatelessWidget {
  final Widget child;

  const _FadeIn({required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
