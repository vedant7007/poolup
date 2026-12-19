import 'package:poolup_server/src/core/quests.dart';
import 'package:poolup_server/src/core/ride_engine.dart';
import 'package:poolup_server/src/core/rules.dart';
import 'package:test/test.dart';

void main() {
  group('Rules.nextStreak', () {
    final friday = DateTime.utc(2026, 12, 18);
    final thursday = DateTime.utc(2026, 12, 17);
    final monday = DateTime.utc(2026, 12, 21);

    test('Friday to Monday continues the streak', () {
      final r = Rules.nextStreak(
        current: 3,
        freezes: 0,
        lastRide: friday,
        today: monday,
      );
      expect(r.streak, 4);
      expect(r.usedFreeze, isFalse);
    });

    test('one missed working day uses a freeze', () {
      final r = Rules.nextStreak(
        current: 6,
        freezes: 1,
        lastRide: thursday,
        today: monday,
      );
      expect(r.streak, 7);
      expect(r.freezes, 0);
      expect(r.usedFreeze, isTrue);
    });

    test('one missed day without a freeze resets', () {
      final r = Rules.nextStreak(
        current: 6,
        freezes: 0,
        lastRide: thursday,
        today: monday,
      );
      expect(r.streak, 1);
    });

    test('same day keeps the streak', () {
      final r = Rules.nextStreak(
        current: 2,
        freezes: 0,
        lastRide: monday,
        today: monday,
      );
      expect(r.streak, 2);
    });

    test('reaching 5 earns a freeze', () {
      final r = Rules.nextStreak(
        current: 4,
        freezes: 0,
        lastRide: friday,
        today: monday,
      );
      expect(r.streak, 5);
      expect(r.freezes, 1);
    });
  });

  group('RideEngine.cancelPenalty', () {
    // Ride on 21 Dec leaving 08:30 IST = 03:00 UTC.
    final day = DateTime.utc(2026, 12, 21);
    test('under 2 hours before departure is -5', () {
      final now = DateTime.utc(2026, 12, 21, 1, 30);
      expect(RideEngine.cancelPenalty(day, 510, now: now), -5);
    });
    test('more than 2 hours before departure is -1', () {
      final now = DateTime.utc(2026, 12, 20, 15);
      expect(RideEngine.cancelPenalty(day, 510, now: now), -1);
    });
  });

  test('week starts on Monday in IST', () {
    // Sunday 20 Dec 2026, 20:00 UTC is already Monday 21 Dec in IST.
    expect(
      Quests.weekStartIst(DateTime.utc(2026, 12, 20, 20)),
      DateTime.utc(2026, 12, 21),
    );
    expect(
      Quests.weekStartIst(DateTime.utc(2026, 12, 19, 10)),
      DateTime.utc(2026, 12, 14),
    );
  });
}
