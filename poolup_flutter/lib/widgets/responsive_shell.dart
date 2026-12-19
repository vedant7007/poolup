import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../theme/app_theme.dart';

/// Centers the mobile-shaped app at max 480px on desktop viewports.
class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PoolUpColors.isDark
          ? const Color(0xFF05070B)
          : PoolUpColors.raised,
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          decoration: BoxDecoration(
            color: PoolUpColors.background,
            border: Border.symmetric(
              vertical: BorderSide(color: PoolUpColors.border),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: MetroBackground(child: child),
        ),
      ),
    );
  }
}

class MainTabShell extends StatelessWidget {
  final Widget child;

  const MainTabShell({super.key, required this.child});

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/ride') ||
        location.startsWith('/crew') ||
        location.startsWith('/plan') ||
        location.startsWith('/payments') ||
        location.startsWith('/requests')) {
      return 1;
    }
    if (location.startsWith('/leaderboard')) return 2;
    if (location.startsWith('/rewards')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/ride/0');
        break;
      case 2:
        context.go('/leaderboard');
        break;
      case 3:
        context.go('/rewards');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  static const _tabs = [
    (Icons.home_rounded, 'Home'),
    (Icons.directions_transit_rounded, 'Rides'),
    (Icons.leaderboard_rounded, 'Ranks'),
    (Icons.redeem_rounded, 'Rewards'),
    (Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final index = _selectedIndex(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color:
                (PoolUpColors.isDark
                        ? PoolUpColors.raised
                        : PoolUpColors.surface)
                    .withAlpha(235),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: PoolUpColors.border),
            boxShadow: [
              BoxShadow(
                color: PoolUpColors.isDark
                    ? const Color(0x99000000)
                    : const Color(0x1F0F172A),
                blurRadius: 24,
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: InkResponse(
                    onTap: () => _onTap(context, i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _tabs[i].$1,
                          size: 22,
                          color: i == index
                              ? PoolUpColors.limeInk
                              : PoolUpColors.textMuted,
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: i == index ? 6 : 0,
                          height: 6,
                          decoration: BoxDecoration(
                            color: PoolUpColors.limeInk,
                            shape: BoxShape.circle,
                            boxShadow: PoolUpColors.limeGlow,
                          ),
                        ),
                        Text(
                          _tabs[i].$2,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: i == index
                                ? PoolUpColors.textPrimary
                                : PoolUpColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
