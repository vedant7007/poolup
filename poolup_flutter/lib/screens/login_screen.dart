import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../design/metro.dart';
import '../features/tour/tour.dart';
import '../l10n/locale_provider.dart';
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
    final role = demo == 'driver' ? TourRole.driver : TourRole.rider;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _useDemo(phone, role));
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
        _error = errorText(e, tr('err_send_otp', ref.read(langProvider)));
      });
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpControllers.map((c) => c.text.trim()).join();
    if (otp.length != 4) {
      setState(() => _error = tr('enter_otp', ref.read(langProvider)));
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
        _error = errorText(e, tr('err_verify_otp', ref.read(langProvider)));
      });
    }
  }

  Future<void> _useDemo(String phone, TourRole role) async {
    // This screen is gone after sign-in, so keep the container, not ref.
    final container = ProviderScope.containerOf(context, listen: false);
    _phoneController.text = phone;
    await _sendOtp();
    if (!_otpSent) return;
    _fillDemoOtp();
    await _verifyOtp();
    if (container.read(sessionProvider).isLoggedIn) {
      container.read(tourProvider.notifier).startTour(role);
    }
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
          tooltip: ref.t('a_back'),
          icon: Icon(Icons.arrow_back_rounded, color: M.ink),
          onPressed: () => context.go('/intro'),
        ),
        actions: const [LangChip(), SizedBox(width: Gap.s8)],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s8,
                Gap.screen,
                Gap.s32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Enter(child: PoolUpMark(size: 44)),
                  const SizedBox(height: Gap.s24),
                  Enter(
                    index: 1,
                    child: Text(
                      _otpSent ? ref.t('a_enter_code') : ref.t('a_welcome_back'),
                      style: AppText.title(context).copyWith(color: M.ink),
                    ),
                  ),
                  const SizedBox(height: Gap.s4),
                  Enter(
                    index: 1,
                    child: Text(
                      _otpSent
                          ? ref.t('a_code_sent', {'phone': _phoneController.text.trim()})
                          : ref.t('a_signin_body'),
                      style: AppText.body(context).copyWith(color: M.secondary),
                    ),
                  ),
                  const SizedBox(height: Gap.s24),
                  AnimatedSwitcher(
                    duration: Motion.medium,
                    switchInCurve: Motion.curve,
                    switchOutCurve: Motion.curve,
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
    padding: const EdgeInsets.only(top: Gap.s12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline_rounded, size: 16, color: M.danger),
        const SizedBox(width: Gap.s8),
        Expanded(
          child: Text(
            _error!,
            style: AppText.label(context).copyWith(color: M.danger),
          ),
        ),
      ],
    ),
  );

  Widget _buildPhoneStep() {
    return Form(
      key: _phoneFormKey,
      child: Column(
        key: const ValueKey('phone-step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Enter(
            index: 2,
            child: Text(
              ref.t('a_mobile_number'),
              style: AppText.label(context).copyWith(color: M.secondary),
            ),
          ),
          const SizedBox(height: Gap.s8),
          Enter(
            index: 2,
            child: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              cursorColor: M.primaryInk,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppText.body(context).copyWith(
                color: M.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                hintText: '98765 43210',
                counterText: '',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: Gap.s16, right: Gap.s8),
                  child: Text(
                    '+91',
                    style: AppText.body(context).copyWith(color: M.secondary),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minHeight: 0),
              ),
              validator: (v) {
                final cleaned = (v ?? '').trim();
                if (cleaned.length != 10) {
                  return tr('err_mobile', ref.read(langProvider));
                }
                return null;
              },
            ),
          ),
          if (_error != null) _errorLine(),
          const SizedBox(height: Gap.s16),
          Enter(
            index: 3,
            child: PrimaryButton(
              label: ref.t('a_continue'),
              loading: _loading,
              onPressed: _sendOtp,
            ),
          ),
          const SizedBox(height: Gap.s32),
          Enter(
            index: 4,
            child: Text(
              ref.t('a_try_demo'),
              style: AppText.headline(context).copyWith(color: M.ink),
            ),
          ),
          const SizedBox(height: Gap.s4),
          Enter(
            index: 4,
            child: Text(
              ref.t('a_one_tap'),
              style: AppText.caption(context),
            ),
          ),
          const SizedBox(height: Gap.s12),
          Enter(
            index: 5,
            child: _DemoCard(
              title: ref.t('a_rider_demo'),
              subtitle: ref.t('a_rider_demo_body'),
              icon: Icons.person_outline_rounded,
              onTap: _loading ? null : () => _useDemo('9000000001', TourRole.rider),
            ),
          ),
          const SizedBox(height: Gap.s12),
          Enter(
            index: 6,
            child: _DemoCard(
              title: ref.t('a_driver_demo'),
              subtitle: ref.t('a_driver_demo_body'),
              icon: Icons.two_wheeler_rounded,
              onTap: _loading ? null : () => _useDemo('9000000002', TourRole.driver),
            ),
          ),
          const SizedBox(height: Gap.s24),
          Enter(
            index: 6,
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(ref.t('a_new_here'), style: AppText.body(context).copyWith(color: M.secondary)),
                TextLink(ref.t('a_create_account'), onTap: () => context.go('/signup')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return Column(
      key: const ValueKey('otp-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Enter(
          child: Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(ref.t('a_demo_code'), icon: Icons.info_outline_rounded),
          ),
        ),
        const SizedBox(height: Gap.s16),
        Enter(
          index: 1,
          child: Row(
            children: List.generate(4, (i) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : Gap.s12),
                  child: TextField(
                    controller: _otpControllers[i],
                    focusNode: _otpFocusNodes[i],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    cursorColor: M.primaryInk,
                    style: AppText.title(context).copyWith(
                      color: M.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.symmetric(vertical: Gap.s12),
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
        const SizedBox(height: Gap.s24),
        Enter(
          index: 2,
          child: PrimaryButton(
            label: ref.t('a_continue'),
            loading: _loading,
            onPressed: _verifyOtp,
          ),
        ),
        const SizedBox(height: Gap.s8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: M.secondary,
                minimumSize: const Size(0, Gap.minTap),
              ),
              onPressed: () {
                setState(() {
                  _otpSent = false;
                  _error = null;
                });
              },
              child: Text(ref.t('change_number')),
            ),
            TextLink(
              ref.t('a_fill_demo_code'),
              onTap: () {
                _fillDemoOtp();
                _verifyOtp();
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// One-tap demo account card.
class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: title,
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: M.primaryGreenSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: M.primaryInk, size: 22),
            ),
            const SizedBox(width: Gap.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline(context).copyWith(color: M.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.caption(context)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: M.muted),
          ],
        ),
      ),
    );
  }
}
