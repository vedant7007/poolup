import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/errors.dart';
import '../design/metro.dart';
import '../providers/app_providers.dart';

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

  bool _demoStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // /login?demo=rider|driver signs straight into a demo account.
    if (_demoStarted) return;
    final demo = GoRouterState.of(context).uri.queryParameters['demo'];
    final phone = switch (demo) {
      'rider' => '9000000001',
      'driver' => '9000000002',
      _ => null,
    };
    if (phone == null) return;
    _demoStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _useDemo(phone));
  }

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: M.textPrimary),
          onPressed: () => context.go('/intro'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Enter(
                    child: Text('POOLUP · HYDERABAD', style: overline()),
                  ),
                  const SizedBox(height: 14),
                  Enter(
                    index: 1,
                    child: Text.rich(
                      TextSpan(
                        style: displayStyle(38).copyWith(height: 1.1),
                        children: [
                          TextSpan(text: 'Pool daily.\nKeep the '),
                          TextSpan(
                            text: 'streak.',
                            style: TextStyle(color: M.limeInk),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _otpSent ? _buildOtpStep() : _buildPhoneStep(),
                  ),
                ],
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
        Icon(Icons.error_outline_rounded, size: 16, color: M.danger),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _error!,
            style: heading(13, color: M.danger).copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );

  InputDecoration _fieldDecoration({String? hint, Widget? prefix}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: M.textMuted.withAlpha(M.isDark ? 110 : 180)),
      prefixIcon: prefix,
      counterText: '',
      filled: true,
      fillColor: M.raised,
      errorStyle: TextStyle(color: M.danger),
      enabledBorder: border(M.border),
      focusedBorder: border(M.limeInk, 1.5),
      errorBorder: border(M.danger),
      focusedErrorBorder: border(M.danger, 1.5),
      border: border(M.border),
    );
  }

  Widget _buildPhoneStep() {
    final mono = GoogleFonts.jetBrainsMono(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: 2,
      color: M.textPrimary,
    );
    return Form(
      key: _phoneFormKey,
      child: Column(
        key: const ValueKey('phone-step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Enter(
            index: 2,
            child: Text('MOBILE NUMBER', style: overline()),
          ),
          const SizedBox(height: 10),
          Enter(
            index: 2,
            child: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              cursorColor: M.limeInk,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: mono,
              decoration: _fieldDecoration(
                hint: '9000000001',
                prefix: Padding(
                  padding: const EdgeInsets.only(left: 18, right: 10),
                  child: Text(
                    '+91',
                    style: mono.copyWith(color: M.limeInk),
                  ),
                ),
              ).copyWith(
                prefixIconConstraints: const BoxConstraints(minHeight: 0),
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
              ),
              validator: (v) {
                final cleaned = (v ?? '').trim();
                if (cleaned.length != 10) {
                  return 'Enter a valid 10-digit Indian mobile number';
                }
                return null;
              },
            ),
          ),
          if (_error != null) _errorLine(),
          const SizedBox(height: 20),
          Enter(
            index: 3,
            child: LimeButton(
              label: 'Send OTP',
              icon: Icons.arrow_forward_rounded,
              loading: _loading,
              onPressed: _sendOtp,
            ),
          ),
          const SizedBox(height: 32),
          Enter(
            index: 4,
            child: Text('OR HOP IN WITH A DEMO TICKET', style: overline()),
          ),
          const SizedBox(height: 12),
          Enter(
            index: 5,
            child: _TicketStub(
              name: 'Ravi · Rider',
              icon: Icons.person_rounded,
              onTap: _loading ? null : () => _useDemo('9000000001'),
            ),
          ),
          const SizedBox(height: 12),
          Enter(
            index: 6,
            child: _TicketStub(
              name: 'Sai Teja · Driver',
              icon: Icons.two_wheeler_rounded,
              onTap: _loading ? null : () => _useDemo('9000000002'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    final tileBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: M.border),
    );
    return Column(
      key: const ValueKey('otp-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Enter(
          child: Text('VERIFY OTP', style: overline()),
        ),
        const SizedBox(height: 6),
        Enter(
          child: Text(
            'Sent to +91 ${_phoneController.text.trim()}',
            style: heading(18),
          ),
        ),
        const SizedBox(height: 14),
        const Enter(
          index: 1,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SignalChip('Demo OTP: 1234'),
          ),
        ),
        const SizedBox(height: 22),
        Enter(
          index: 2,
          child: Row(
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
                    cursorColor: M.limeInk,
                    style: displayStyle(30),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: M.raised,
                      contentPadding: const EdgeInsets.symmetric(vertical: 22),
                      border: tileBorder,
                      enabledBorder: tileBorder,
                      focusedBorder: tileBorder.copyWith(
                        borderSide: BorderSide(
                          color: M.limeInk,
                          width: 1.5,
                        ),
                      ),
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
        ),
        if (_error != null) _errorLine(),
        const SizedBox(height: 24),
        Enter(
          index: 3,
          child: LimeButton(
            label: 'Verify & Continue',
            icon: Icons.check_rounded,
            loading: _loading,
            onPressed: _verifyOtp,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 4,
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: M.textMuted),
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
              style: TextButton.styleFrom(foregroundColor: M.limeInk),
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

/// Demo account as a ticket: info on the left, perforation, icon stub right.
class _TicketStub extends StatelessWidget {
  const _TicketStub({required this.name, required this.icon, this.onTap});

  final String name;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: M.raised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: M.border),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DEMO TICKET', style: overline()),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: heading(18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'OTP 1234 · one tap',
                        style: heading(13, color: M.textMuted).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                width: 20,
                child: CustomPaint(painter: _Perforation(vertical: true)),
              ),
              SizedBox(
                width: 72,
                child: Icon(icon, color: M.limeInk, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dashed tear line with two half-circle notches bitten out of the card
/// edges (painted in the page colour over the card's hairline).
class _Perforation extends CustomPainter {
  const _Perforation({required this.vertical});
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 10.0;
    final len = vertical ? size.height : size.width;
    final mid = (vertical ? size.width : size.height) / 2;
    Offset at(double along, double across) =>
        vertical ? Offset(across, along) : Offset(along, across);

    final dash = Paint()
      ..color = M.border
      ..strokeWidth = 1.5;
    for (var d = r + 4; d < len - r - 4; d += 9) {
      canvas.drawLine(
        at(d, mid),
        at((d + 5).clamp(0, len - r - 4), mid),
        dash,
      );
    }
    final hole = Paint()..color = M.background;
    final rim = Paint()
      ..color = M.border
      ..style = PaintingStyle.stroke;
    for (final first in [true, false]) {
      final c = at(first ? -1 : len + 1, mid);
      canvas.drawCircle(c, r, hole);
      // Only the inward half of the rim, so nothing rings outside the card.
      final start = vertical
          ? (first ? 0.0 : math.pi)
          : (first ? -math.pi / 2 : math.pi / 2);
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), start, math.pi,
          false, rim);
    }
  }

  @override
  bool shouldRepaint(_Perforation old) => old.vertical != vertical;
}
