import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/intro_video.dart';

// Logged-in users never land here: app_router redirects /intro → home.
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final screenH = MediaQuery.of(context).size.height;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return Scaffold(
      body: SafeArea(
        child: Center(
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
                    'Pool daily. Keep the streak.',
                    style: tt.displaySmall?.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Daily carpools for Hyderabad colleges and offices.',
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
                    child: const Text('Create account'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: shape,
                      textStyle: tt.labelLarge,
                    ),
                    onPressed: () => context.go('/login'),
                    child: const Text('I have an account'),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Expanded(
                        child: _DemoCard(
                          icon: Icons.person_pin_circle_rounded,
                          title: 'Try rider demo',
                          subtitle: 'Ravi · Rider',
                          route: '/login?demo=rider',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _DemoCard(
                          icon: Icons.directions_car_filled_rounded,
                          title: 'Try driver demo',
                          subtitle: 'Sai Teja · Driver',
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
