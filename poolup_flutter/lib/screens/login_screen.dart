import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/intro'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _otpSent ? _buildOtpStep(context) : _buildPhoneStep(context),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneStep(BuildContext context) {
    return Form(
      key: _phoneFormKey,
      child: Column(
        key: const ValueKey('phone-step'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: PoolUpColors.primaryGreenSoft,
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Text(
              'HYDERABAD COMMUTERS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: PoolUpColors.primaryGreenDark,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Enter your phone number',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'We will send a quick verification code to sign you in.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Mobile number',
              prefixText: '+91 ',
              counterText: '',
              hintText: '9000000001',
            ),
            validator: (v) {
              final cleaned = (v ?? '').trim();
              if (cleaned.length != 10) {
                return 'Enter a valid 10-digit Indian mobile number';
              }
              return null;
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: PoolUpColors.danger, fontSize: 13),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : _sendOtp,
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Send OTP'),
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: () {
                _phoneController.text = '9000000001';
                _sendOtp();
              },
              child: const Text('Demo: Ravi (rider)'),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () {
                _phoneController.text = '9000000002';
                _sendOtp();
              },
              child: const Text('Demo: Sai Teja (driver)'),
            ),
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
        Text(
          'Verify OTP',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Sent to +91 ${_phoneController.text.trim()}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: PoolUpColors.streakOrangeSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: PoolUpColors.streakOrange,
              ),
              SizedBox(width: 8),
              Text(
                'Demo OTP: 1234',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: PoolUpColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(4, (i) {
            return SizedBox(
              width: 68,
              child: TextField(
                controller: _otpControllers[i],
                focusNode: _otpFocusNodes[i],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: Theme.of(context).textTheme.headlineMedium,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: ''),
                onChanged: (val) {
                  if (val.isNotEmpty && i < 3) {
                    _otpFocusNodes[i + 1].requestFocus();
                  } else if (val.isEmpty && i > 0) {
                    _otpFocusNodes[i - 1].requestFocus();
                  }
                },
              ),
            );
          }),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(
            _error!,
            style: const TextStyle(color: PoolUpColors.danger, fontSize: 13),
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _loading ? null : _verifyOtp,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Verify & Continue'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 4,
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  _otpSent = false;
                  _error = null;
                });
              },
              child: const Text('Change number'),
            ),
            TextButton(
              onPressed: () {
                const demo = '1234';
                for (var i = 0; i < 4; i++) {
                  _otpControllers[i].text = demo[i];
                }
              },
              child: const Text('Fill 1234'),
            ),
          ],
        ),
      ],
    );
  }
}
