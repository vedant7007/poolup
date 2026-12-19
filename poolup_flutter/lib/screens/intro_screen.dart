import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/intro_video.dart';
import '../l10n/locale_provider.dart';

// Logged-in users never land here: app_router redirects /intro → home.
class IntroScreen extends ConsumerWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final screenH = MediaQuery.of(context).size.height;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return Scaffold(
      body: SafeArea(
        child: Stack(children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntroVideo(height: (screenH * 0.48).clamp(280.0, 440.0)),
                  const SizedBox(height: 24),
                  Text(
                    ref.t('a_hero'),
                    style: tt.displaySmall?.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ref.t('a_hero_body'),
                    style: tt.bodyLarge
                        ?.copyWith(color: cs.onSurface.withAlpha(170)),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: shape,
                      textStyle: tt.labelLarge,
                    ),
                    onPressed: () => context.go('/signup'),
                    child: Text(ref.t('a_create_account'),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: shape,
                      textStyle: tt.labelLarge,
                    ),
                    onPressed: () => context.go('/login'),
                    child: Text(ref.t('have_account'),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _DemoCard(
                          icon: Icons.person_pin_circle_rounded,
                          title: ref.t('a_try_rider'),
                          subtitle: ref.t('demo_rider'),
                          route: '/login?demo=rider',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DemoCard(
                          icon: Icons.directions_car_filled_rounded,
                          title: ref.t('a_try_driver'),
                          subtitle: ref.t('demo_driver'),
                          route: '/login?demo=driver',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned(top: 4, right: 4, child: LangChip()),
        ]),
      ),
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(16);
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: cs.outline.withAlpha(80)),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => context.go(route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withAlpha(28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF16A34A)),
              ),
              const SizedBox(height: 12),
              Text(title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelLarge?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall
                      ?.copyWith(color: cs.onSurface.withAlpha(160))),
            ],
          ),
        ),
      ),
    );
  }
}
