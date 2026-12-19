import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'client.dart';
import 'data/errors.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  // Preload fonts (incl. emoji) so the first frames don't show boxes.
  GoogleFonts.plusJakartaSans();
  GoogleFonts.inter();
  GoogleFonts.notoColorEmoji();
  try {
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 4));
  } catch (_) {}
  PlatformDispatcher.instance.onError = (e, _) {
    showError(e);
    return true;
  };
  runApp(const ProviderScope(child: PoolUpApp()));
}

class PoolUpApp extends ConsumerWidget {
  const PoolUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'PoolUp: Pool daily. Keep the streak.',
      debugShowCheckedModeBanner: false,
      theme: PoolUpTheme.light(),
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
    );
  }
}
