import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../features/onboarding/intro_video.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';

// Logged-in users never land here: app_router redirects /intro → home.
class IntroScreen extends ConsumerWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: M.background,
      body: SafeArea(
        child: Stack(children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s12,
                Gap.screen,
                Gap.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const PoolUpMark(size: 28),
                      const SizedBox(width: Gap.s8),
                      Text(
                        'PoolUp',
                        style: AppText.headline(
                          context,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(ref.t('f_hyderabad_caps'), style: AppText.sectionLabel(context)),
                      const SizedBox(width: Gap.s8),
                      const LangChip(),
                    ],
                  ),
                  const SizedBox(height: Gap.s12),
                  IntroVideo(height: (screenH * 0.38).clamp(260.0, 340.0)),
                  const SizedBox(height: Gap.s24),
                  Text(
                    ref.t('f_intro_title'),
                    style: AppText.display(context).copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: Gap.s8),
                  Text(
                    ref.t('f_intro_body'),
                    style: AppText.body(context).copyWith(color: M.secondary),
                  ),
                  const SizedBox(height: Gap.s24),
                  Row(
                    children: [
                      Text(
                        ref.t('f_try_demo_caps'),
                        style: AppText.sectionLabel(context),
                      ),
                      const SizedBox(width: Gap.s8),
                      Expanded(
                        child: Container(height: 1, color: M.cardBorder),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.s12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _DemoTicket(
                            role: ref.t('f_rider_caps'),
                            name: ref.t('f_name_ravi'),
                            detail: ref.t('f_rider_detail'),
                            icon: Icons.person_rounded,
                            route: '/login?demo=rider',
                            primary: true,
                          ),
                        ),
                        const SizedBox(width: Gap.s12),
                        Expanded(
                          child: _DemoTicket(
                            role: ref.t('f_driver_caps'),
                            name: ref.t('f_name_sai'),
                            detail: ref.t('f_driver_detail'),
                            icon: Icons.directions_car_filled_rounded,
                            route: '/login?demo=driver',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.s24),
                  PrimaryButton(
                    label: ref.t('a_create_account'),
                    onPressed: () => context.go('/signup'),
                  ),
                  const SizedBox(height: Gap.s12),
                  SecondaryButton(
                    label: ref.t('have_account'),
                    onPressed: () => context.go('/login'),
                  ),
                ],
              ),
            ),
          ),
        ),
        ]),
      ),
    );
  }
}

/// Demo entry styled as a line ticket: coloured line bullet, role, name.
class _DemoTicket extends StatelessWidget {
  const _DemoTicket({
    required this.role,
    required this.name,
    required this.detail,
    required this.icon,
    required this.route,
    this.primary = false,
  });

  final String role, name, detail;
  final IconData icon;
  final String route;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final lineColor = primary ? M.primary : M.ink;
    final onLine = primary ? M.onPrimary : M.card;
    return Semantics(
      button: true,
      label: 'Try $role demo as $name',
      child: AppCard(
        onTap: () => context.go(route),
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: lineColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(Gap.cardRadius),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.s12,
                Gap.s12,
                Gap.s12,
                Gap.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: lineColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 18, color: onLine),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: M.ink,
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.s12),
                  Text(role, style: AppText.sectionLabel(context)),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    maxLines: 2,
                    style: AppText.caption(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
