import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the demo seed', (sessionBuilder, endpoints) {
    Future<Rider> ravi() async {
      final r = await endpoints.auth.verifyOtp(
        sessionBuilder,
        '9000000001',
        '1234',
      );
      return r!;
    }

    test('city impact adds up', () async {
      await endpoints.admin.seed(sessionBuilder);
      final c = await endpoints.game.cityImpact(sessionBuilder);
      expect(c.riders, 20);
      expect(c.rides, greaterThan(0));
      expect(c.carTripsAvoided, greaterThan(0));
      expect(c.carsOffRoadDaily, greaterThan(0));
      expect(c.co2SavedKg, greaterThan(0));
      expect(c.treesEquivalent, closeTo(c.co2SavedKg / 21, 0.01));
    });

    test('voice reminder script in Telugu, Hindi and English', () async {
      await endpoints.admin.seed(sessionBuilder);
      final r = await ravi();
      final te = await endpoints.voice.reminderScript(
        sessionBuilder,
        r.id!,
        'te',
      );
      expect(te.hasRide, isTrue);
      expect(te.text, contains('నమస్తే Ravi'));
      final hi = await endpoints.voice.reminderScript(
        sessionBuilder,
        r.id!,
        'hi',
      );
      expect(hi.text, contains('नमस्ते Ravi'));
      final en = await endpoints.voice.reminderScript(
        sessionBuilder,
        r.id!,
        'xx',
      );
      expect(en.language, 'en');
      expect(en.text, contains('8:30 AM'));
    });

    test('public reminders endpoint masks phones', () async {
      await endpoints.admin.seed(sessionBuilder);
      final list = await endpoints.voice.remindersForTomorrow(sessionBuilder);
      for (final r in list) {
        expect(r.phone, startsWith('******'));
      }
    });

    test('verified-only riders are hidden from unverified people', () async {
      await endpoints.admin.seed(sessionBuilder);
      final r = await ravi();
      final plans = await endpoints.plan.myPlans(sessionBuilder, r.id!);
      final before = await endpoints.plan.findMatches(
        sessionBuilder,
        plans.first.id!,
      );
      expect(before, isNotEmpty);
      // Make every candidate verified-only, and Ravi unverified.
      for (final m in before) {
        final other = (await Rider.db.findById(
          sessionBuilder.build(),
          m.rider.id!,
        ))!;
        await Rider.db.updateRow(
          sessionBuilder.build(),
          other.copyWith(verifiedOnly: true),
        );
      }
      await Rider.db.updateRow(
        sessionBuilder.build(),
        r.copyWith(orgVerified: false),
      );
      final after = await endpoints.plan.findMatches(
        sessionBuilder,
        plans.first.id!,
      );
      expect(after, isEmpty);
    });

    test('errors reach the app as PoolUpException with a message', () async {
      await expectLater(
        endpoints.auth.verifyOtp(sessionBuilder, '9000000001', '0000'),
        throwsA(
          isA<PoolUpException>().having(
            (e) => e.code,
            'code',
            'invalid_input',
          ),
        ),
      );
    });
  });
}
