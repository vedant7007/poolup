import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/locale_provider.dart';

/// App bar leading for pushed screens. When there is a page to go back to
/// it returns null so the normal back arrow shows. When the screen was
/// opened straight from a link or after a page reload there is nothing to
/// pop, so it returns an arrow that goes home instead of leaving the person
/// stuck on a screen with no way out.
Widget? backOrHome(BuildContext context) {
  if (Navigator.of(context).canPop()) return null;
  var path = '';
  try {
    path = GoRouterState.of(context).uri.path;
  } catch (_) {}
  const roots = {
    '/home',
    '/leaderboard',
    '/rewards',
    '/profile',
    '/intro',
    '/login',
  };
  if (roots.contains(path) || RegExp(r'^/ride/\d+$').hasMatch(path)) {
    return null;
  }
  return _BackHomeButton(target: path == '/signup' ? '/login' : '/home');
}

class _BackHomeButton extends ConsumerWidget {
  const _BackHomeButton({required this.target});
  final String target;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: ref.t('m_back_home'),
    icon: const BackButtonIcon(),
    onPressed: () => context.go(target),
  );
}
