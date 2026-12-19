import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

/// Centers the mobile-shaped app at max 480px on desktop viewports.
class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE2E8F0),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          decoration: const BoxDecoration(
            color: PoolUpColors.background,
            boxShadow: [
              BoxShadow(
                color: Color(0x140F172A),
                blurRadius: 32,
                offset: Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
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

  @override
  Widget build(BuildContext context) {
    final index = _selectedIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Color(0x140F172A), blurRadius: 12, offset: Offset(0, -2))],
        ),
        child: NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        indicatorColor: PoolUpColors.primaryGreenSoft,
        onDestinationSelected: (i) => _onTap(context, i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: PoolUpColors.primaryGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car_rounded, color: PoolUpColors.primaryGreen),
            label: 'Rides',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard_rounded, color: PoolUpColors.primaryGreen),
            label: 'Ranks',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_giftcard_outlined),
            selectedIcon: Icon(Icons.card_giftcard_rounded, color: PoolUpColors.primaryGreen),
            label: 'Rewards',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: PoolUpColors.primaryGreen),
            label: 'Profile',
          ),
        ],
      ),
      ),
    );
  }
}
