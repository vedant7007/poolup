import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: PoolUpApp()));
}

class PoolUpApp extends ConsumerWidget {
  const PoolUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'PoolUp — Pool daily. Keep the streak.',
      debugShowCheckedModeBanner: false,
      theme: PoolUpTheme.light(),
      routerConfig: router,
    );
  }
}
