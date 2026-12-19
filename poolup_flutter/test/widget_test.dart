import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:poolup/main.dart';

void main() {
  testWidgets('PoolUpApp full demo smoke test at 390x844', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const ProviderScope(child: PoolUpApp()));

    // Wait for splash -> onboarding transition
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Pool daily. Save ₹3,000/month.'), findsOneWidget);

    // Go to Login
    await tester.tap(find.text('I have an account'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Enter your phone number'), findsOneWidget);

    // Send OTP
    await tester.tap(find.text('Send OTP'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Demo OTP: 1234'), findsOneWidget);

    // Fill 1234 and verify
    await tester.tap(find.text('Fill 1234'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Verify & Continue'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Home Dashboard (Ravi Kumar)
    expect(find.textContaining('Ravi'), findsWidgets);
    expect(find.text('Personal streak'), findsOneWidget);
    expect(find.text('Kompally → CMRTC 8:30'), findsOneWidget);

    // Open Leaderboard tab
    await tester.tap(find.text('Leaderboard'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Colleges & Offices'), findsOneWidget);

    // Open Rewards tab
    await tester.tap(find.text('Rewards'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Rewards Store'), findsOneWidget);

    // Open Profile tab
    await tester.tap(find.text('Profile'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Reliability: 86 / 100'), findsOneWidget);
  });

  testWidgets('PoolUpApp renders centered on desktop 1280x800', (tester) async {
    SharedPreferences.setMockInitialValues({'poolup_rider_id': 1});
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pumpWidget(const ProviderScope(child: PoolUpApp()));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Personal streak'), findsOneWidget);
  });
}
