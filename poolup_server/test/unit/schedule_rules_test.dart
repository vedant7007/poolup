import 'package:poolup_server/src/core/matching.dart';
import 'package:poolup_server/src/core/schedule_rules.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

CommutePlan trip(
  PlanRole role, {
  int riderId = 1,
  DateTime? date,
  int depart = 18 * 60,
  double pickupLat = 17.5406,
  PlanType type = PlanType.oneTime,
  int seats = 2,
}) => CommutePlan(
  id: riderId,
  riderId: riderId,
  role: role,
  type: type,
  vehicle: role == PlanRole.offering ? VehicleType.car : VehicleType.none,
  seats: role == PlanRole.offering ? seats : 1,
  pickupLabel: 'Kompally',
  pickupLat: pickupLat,
  pickupLng: 78.4867,
  dropLabel: 'RGIA Airport',
  dropLat: 17.2403,
  dropLng: 78.4294,
  departMinutes: depart,
  flexMinutes: 30,
  days: [(date ?? DateTime.utc(2026, 12, 26)).weekday],
  oneTimeDate: type == PlanType.oneTime
      ? (date ?? DateTime.utc(2026, 12, 26))
      : null,
);

Rider rider(int id) => Rider(
  id: id,
  name: 'R$id',
  phone: '90000000$id',
  vehicle: VehicleType.none,
  reliability: 80,
  referralCode: 'R$id',
  createdAt: DateTime.utc(2026),
);

void main() {
  final sat = DateTime.utc(2026, 12, 26);
  final sun = DateTime.utc(2026, 12, 27);
  // Sat 19 Dec 2026, 14:00 UTC = 19:30 IST.
  final now = DateTime.utc(2026, 12, 19, 14);

  group('dates', () {
    test('dateOf strips time', () {
      expect(
        ScheduleRules.dateOf(DateTime.utc(2026, 12, 26, 23, 59)),
        DateTime.utc(2026, 12, 26),
      );
    });
    test('past dates and far dates are rejected', () {
      expect(ScheduleRules.dateProblem(null, now), isNotNull);
      expect(
        ScheduleRules.dateProblem(DateTime.utc(2026, 12, 18), now),
        isNotNull,
      );
      expect(
        ScheduleRules.dateProblem(DateTime.utc(2026, 12, 19), now),
        isNull,
      );
      expect(ScheduleRules.dateProblem(sat, now), isNull);
      expect(
        ScheduleRules.dateProblem(DateTime.utc(2027, 2, 1), now),
        isNotNull,
      );
    });
    test('IST rollover: 19:00 UTC is already the next IST day', () {
      final late = DateTime.utc(2026, 12, 19, 19);
      expect(
        ScheduleRules.dateProblem(DateTime.utc(2026, 12, 19), late),
        isNotNull,
      );
    });
    test('isUpcoming needs active one-time plan dated today or later', () {
      expect(ScheduleRules.isUpcoming(trip(PlanRole.seeking), now), isTrue);
      expect(
        ScheduleRules.isUpcoming(
          trip(PlanRole.seeking, date: DateTime.utc(2026, 12, 1)),
          now,
        ),
        isFalse,
      );
      expect(
        ScheduleRules.isUpcoming(
          trip(PlanRole.seeking).copyWith(active: false),
          now,
        ),
        isFalse,
      );
      expect(
        ScheduleRules.isUpcoming(
          trip(PlanRole.seeking, type: PlanType.daily),
          now,
        ),
        isFalse,
      );
    });
  });

  group('pairing', () {
    test('opposite roles on the same date pair', () {
      expect(
        ScheduleRules.canPair(
          trip(PlanRole.seeking, riderId: 1),
          trip(PlanRole.offering, riderId: 2),
        ),
        isTrue,
      );
    });
    test('same role, same rider or different date do not pair', () {
      expect(
        ScheduleRules.canPair(
          trip(PlanRole.seeking, riderId: 1),
          trip(PlanRole.seeking, riderId: 2),
        ),
        isFalse,
      );
      expect(
        ScheduleRules.canPair(
          trip(PlanRole.seeking, riderId: 1),
          trip(PlanRole.offering, riderId: 1),
        ),
        isFalse,
      );
      expect(
        ScheduleRules.canPair(
          trip(PlanRole.seeking, riderId: 1, date: sat),
          trip(PlanRole.offering, riderId: 2, date: sun),
        ),
        isFalse,
      );
    });
    test('seats left never negative', () {
      final d = trip(PlanRole.offering, seats: 2);
      expect(ScheduleRules.seatsLeft(d, 0), 2);
      expect(ScheduleRules.seatsLeft(d, 2), 0);
      expect(ScheduleRules.seatsLeft(d, 5), 0);
    });
  });

  group('Matching.score for one-time trips', () {
    final me = trip(PlanRole.seeking, riderId: 1);
    test('same date, close pickup, overlapping time matches', () {
      final r = Matching.score(
        me,
        rider(1),
        trip(PlanRole.offering, riderId: 2, depart: 18 * 60 + 20),
        rider(2),
      );
      expect(r, isNotNull);
      expect(r!.timeDiffMin, 20);
    });
    test('different date does not match', () {
      expect(
        Matching.score(
          me,
          rider(1),
          trip(PlanRole.offering, riderId: 2, date: sun),
          rider(2),
        ),
        isNull,
      );
    });
    test('time windows that do not overlap do not match', () {
      expect(
        Matching.score(
          me,
          rider(1),
          trip(PlanRole.offering, riderId: 2, depart: 19 * 60 + 5),
          rider(2),
        ),
        isNull,
      );
    });
    test('pickup more than 3 km away does not match', () {
      expect(
        Matching.score(
          me,
          rider(1),
          trip(PlanRole.offering, riderId: 2, pickupLat: 17.58),
          rider(2),
        ),
        isNull,
      );
    });
    test('a one-time trip never matches a daily commute', () {
      expect(
        Matching.score(
          me,
          rider(1),
          trip(PlanRole.offering, riderId: 2, type: PlanType.daily),
          rider(2),
        ),
        isNull,
      );
    });
  });
}
