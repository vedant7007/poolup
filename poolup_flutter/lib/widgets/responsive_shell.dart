import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';

/// Phone-shaped app. Narrow screens: fills the screen. Wider: a centred
/// 430 x min(viewport, 900) frame (radius 32) on a neutral backdrop.
class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  static const _maxW = 430.0, _maxH = 900.0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    if (size.width <= 500) return MetroBackground(child: child);
    final h = size.height < _maxH ? size.height : _maxH;
    final framed = size.height > h + 32;
    final frameH = framed ? h : size.height;
    final radius = BorderRadius.circular(framed ? 32 : 0);
    return ColoredBox(
      color: PoolUpColors.isDark
          ? const Color(0xFF05070B)
          : const Color(0xFFEDEDE8),
      child: Center(
        child: Container(
          width: _maxW,
          height: frameH,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: PoolUpColors.cardBorder),
            boxShadow: PoolUpColors.isDark
                ? const [BoxShadow(color: Color(0x66000000), blurRadius: 40)]
                : const [
                    BoxShadow(
                      color: Color(0x140B0D12),
                      blurRadius: 40,
                      offset: Offset(0, 16),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            // Screens see a phone-sized viewport with no desktop insets.
            child: MediaQuery(
              data: mq.copyWith(
                size: Size(_maxW, frameH),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
                viewInsets: EdgeInsets.zero,
              ),
              child: MetroBackground(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class MainTabShell extends ConsumerWidget {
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
    (Icons.home_rounded, 'nav_home'),
    (Icons.directions_transit_rounded, 'nav_rides'),
    (Icons.leaderboard_rounded, 'nav_ranks'),
    (Icons.redeem_rounded, 'nav_rewards'),
    (Icons.person_rounded, 'nav_profile'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = _selectedIndex(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: PoolUpColors.cardBorder)),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => _onTap(context, i),
          destinations: [
            for (final t in _tabs)
              NavigationDestination(icon: Icon(t.$1), label: ref.t(t.$2)),
          ],
        ),
      ),
    );
  }
}
