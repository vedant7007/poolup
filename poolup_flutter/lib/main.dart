import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'client.dart';
import 'data/errors.dart';
import 'providers/app_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  // Preload fonts (incl. emoji) so the first frames don't show boxes.
  GoogleFonts.unbounded();
  GoogleFonts.spaceGrotesk();
  GoogleFonts.inter();
  GoogleFonts.notoColorEmoji();
  GoogleFonts.notoSansTelugu();
  GoogleFonts.notoSansDevanagari();
  try {
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 4));
  } catch (_) {}
  final container = ProviderContainer(
    // Show the error state instead of retrying failed loads forever.
    retry: (_, _) => null,
    observers: [_SessionGuard()],
  );
  PlatformDispatcher.instance.onError = (e, _) {
    if (isRiderGone(e)) {
      container.read(sessionProvider.notifier).expire();
    } else {
      showError(e);
    }
    return true;
  };
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const PoolUpApp(),
    ),
  );
}

/// Any load that fails with "Rider not found" ends the stale session.
final class _SessionGuard extends ProviderObserver {
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (isRiderGone(error)) {
      context.container.read(sessionProvider.notifier).expire();
    }
  }
}

class PoolUpApp extends ConsumerWidget {
  const PoolUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final mode = ref.watch(themeModeProvider);
    final ready = ref.watch(sessionProvider.select((s) => s.initialized));
    final platform = MediaQuery.platformBrightnessOf(context);
    final dark =
        mode == ThemeMode.dark ||
        (mode == ThemeMode.system && platform == Brightness.dark);
    // Screens read PoolUpColors statically, so set the palette before the
    // tree builds; the router subtree is keyed on it so everything rebuilds.
    PoolUpColors.active = dark ? PoolUpPalette.night : PoolUpPalette.day;
    return MaterialApp.router(
      title: 'PoolUp: Pool daily. Keep the streak.',
      debugShowCheckedModeBanner: false,
      theme: PoolUpTheme.light(),
      darkTheme: PoolUpTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      // Hold every screen until the saved session is read, so a deep link
      // (for example /#/live) never runs with no rider id.
      builder: (context, child) => KeyedSubtree(
        key: ValueKey(dark),
        child: ready
            ? (child ?? const SizedBox())
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
