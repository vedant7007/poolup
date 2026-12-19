import 'package:poolup_server/src/core/live_pool.dart';
import 'package:poolup_server/src/core/safety.dart';
import 'package:poolup_server/src/core/transit.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

// Kompally -> CMRTC, Medchal road.
const kompally = (17.5406, 78.4867);
const cmrtc = (17.5946, 78.4875);

/// Monday 22 Dec 2026, [h]:[m] IST as UTC.
DateTime istAt(int h, int m) =>
    DateTime.utc(2026, 12, 22, h, m).subtract(const Duration(minutes: 330));

CommutePlan offer({int depart = 510, List<int> days = const [1, 2, 3, 4, 5]}) =>
    CommutePlan(
      id: 7,
      riderId: 2,
      role: PlanRole.offering,
      type: PlanType.daily,
      vehicle: VehicleType.car,
      seats: 3,
      pickupLabel: 'Kompally',
      pickupLat: kompally.$1,
      pickupLng: kompally.$2,
      dropLabel: 'CMRTC',
      dropLat: cmrtc.$1,
      dropLng: cmrtc.$2,
      departMinutes: depart,
      flexMinutes: 30,
      days: days,
    );

Rider person(
  int id, {
  String gender = 'male',
  bool verified = true,
  bool womenOnly = false,
  bool verifiedOnly = false,
}) => Rider(
  id: id,
  name: 'P$id',
  phone: '900000000$id',
  gender: gender,
  orgVerified: verified,
  vehicle: VehicleType.car,
  mileageKmpl: 15,
  womenOnly: womenOnly,
  verifiedOnly: verifiedOnly,
  referralCode: 'P${id}10',
  createdAt: DateTime.utc(2026),
);

LiveRequest req({
  (double, double) from = kompally,
  (double, double) to = cmrtc,
  DateTime? created,
  String status = 'searching',
}) {
  final c = created ?? istAt(8, 10);
  return LiveRequest(
    id: 1,
    riderId: 1,
    fromLabel: 'A',
    fromLat: from.$1,
    fromLng: from.$2,
    toLabel: 'B',
    toLat: to.$1,
    toLng: to.$2,
    status: status,
    createdAt: c,
    expiresAt: c.add(LivePool.validFor),
  );
}

void main() {
  group('LivePool', () {
    test('request expires after 20 minutes', () {
      final r = req();
      expect(LivePool.effectiveStatus(r, istAt(8, 29)), 'searching');
      expect(LivePool.secondsLeft(r, istAt(8, 29)), 60);
      expect(LivePool.effectiveStatus(r, istAt(8, 30)), 'expired');
      expect(LivePool.secondsLeft(r, istAt(8, 31)), 0);
    });

    test('route within 3 km fits, far away does not', () {
      expect(LivePool.routeFit(offer(), req()), isNotNull);
      final off = req(from: (17.4483, 78.3915)); // HITEC City
      expect(LivePool.routeFit(offer(), off), isNull);
    });

    test('wrong direction on the same road still fits via reverse', () {
      expect(
        LivePool.routeFit(offer(), req(from: cmrtc, to: kompally)),
        isNotNull,
      );
    });

    test('departing within 30 minutes only', () {
      expect(LivePool.departsSoon(offer(depart: 510), istAt(8, 10)), isTrue);
      expect(LivePool.departsSoon(offer(depart: 510), istAt(7, 30)), isFalse);
      expect(LivePool.departsSoon(offer(depart: 510), istAt(8, 45)), isFalse);
      expect(
        LivePool.departsSoon(offer(days: const [6, 7]), istAt(8, 10)),
        isFalse,
      );
    });

    test('eligible respects women-only', () {
      final now = istAt(8, 10);
      final woman = person(1, gender: 'female', womenOnly: true);
      expect(
        LivePool.eligible(
          req: req(),
          rider: woman,
          plan: offer(),
          driver: person(2),
          profile: null,
          nowUtc: now,
        ),
        isNull,
      );
      expect(
        LivePool.eligible(
          req: req(),
          rider: woman,
          plan: offer(),
          driver: person(2, gender: 'female'),
          profile: null,
          nowUtc: now,
        ),
        isNotNull,
      );
    });

    test('verified-only and night rule', () {
      final unverified = person(2, verified: false);
      expect(
        LivePool.safetyAllows(
          person(1, verifiedOnly: true),
          unverified,
          istAt(8, 0),
        ),
        isFalse,
      );
      expect(LivePool.safetyAllows(person(1), unverified, istAt(8, 0)), isTrue);
      expect(LivePool.isNight(istAt(21, 5)), isTrue);
      expect(
        LivePool.safetyAllows(person(1), unverified, istAt(21, 5)),
        isFalse,
      );
    });

    test('accepted or expired requests are not eligible', () {
      expect(
        LivePool.eligible(
          req: req(status: 'accepted'),
          rider: person(1),
          plan: offer(),
          driver: person(2),
          profile: null,
          nowUtc: istAt(8, 10),
        ),
        isNull,
      );
    });

    test('driving now overrides the departure window', () {
      final now = istAt(14, 0);
      final p = DriverProfile(
        riderId: 2,
        drivingNowUntil: now.add(const Duration(minutes: 30)),
      );
      final r = req(created: now);
      expect(
        LivePool.eligible(
          req: r,
          rider: person(1),
          plan: offer(),
          driver: person(2),
          profile: p,
          nowUtc: now,
        ),
        isNotNull,
      );
    });

    test('rider cannot match themselves', () {
      expect(LivePool.safetyAllows(person(1), person(1), istAt(8, 0)), isFalse);
    });
  });

  group('Safety', () {
    TripSafety fresh() => TripSafety(tripKey: 'live:1', driverId: 2);
    final t0 = DateTime.utc(2026, 12, 22, 3);

    test('overspeed counts only after more than 10 seconds', () {
      var s = fresh();
      for (var sec = 0; sec <= 9; sec++) {
        final r = Safety.applyPing(
          s,
          lat: 1,
          lng: 1,
          speedKmh: 92,
          at: t0.add(Duration(seconds: sec)),
        );
        expect(r.newEvent, isFalse);
        s = r.state;
      }
      final r = Safety.applyPing(
        s,
        lat: 1,
        lng: 1,
        speedKmh: 92,
        at: t0.add(const Duration(seconds: 10)),
      );
      expect(r.newEvent, isTrue);
      expect(r.state.overspeedEvents, 1);
      // Staying fast does not add more events.
      final again = Safety.applyPing(
        r.state,
        lat: 1,
        lng: 1,
        speedKmh: 95,
        at: t0.add(const Duration(seconds: 15)),
      );
      expect(again.newEvent, isFalse);
      expect(again.state.maxSpeedKmh, 95);
    });

    test('a short spike is ignored', () {
      var s = Safety.applyPing(
        fresh(),
        lat: 1,
        lng: 1,
        speedKmh: 120,
        at: t0,
      ).state;
      s = Safety.applyPing(
        s,
        lat: 1,
        lng: 1,
        speedKmh: 40,
        at: t0.add(const Duration(seconds: 3)),
      ).state;
      final r = Safety.applyPing(
        s,
        lat: 1,
        lng: 1,
        speedKmh: 85,
        at: t0.add(const Duration(seconds: 12)),
      );
      expect(r.newEvent, isFalse);
      expect(Safety.safeDrive(r.state), isTrue);
    });

    test('exactly 80 is not overspeed, NaN is zero', () {
      final r = Safety.applyPing(fresh(), lat: 1, lng: 1, speedKmh: 80, at: t0);
      expect(r.state.overspeedSince, isNull);
      expect(
        Safety.applyPing(
          fresh(),
          lat: 1,
          lng: 1,
          speedKmh: double.nan,
          at: t0,
        ).state.lastSpeedKmh,
        0,
      );
    });

    test('helplines: 1091 only for female riders', () {
      expect(Safety.helplinesFor('male').map((h) => h.number), ['112', '100']);
      expect(Safety.helplinesFor('female').map((h) => h.number), [
        '112',
        '100',
        '1091',
      ]);
      expect(Safety.helplinesFor(null).length, 2);
    });

    test('score penalty is clamped', () {
      expect(Safety.penalise(90), 85);
      expect(Safety.penalise(3), 0);
    });

    test('phone and plate cleaning', () {
      expect(Safety.cleanPhone('+91 98490 12345'), '9849012345');
      expect(Safety.cleanPhone('12345'), isNull);
      expect(Safety.cleanPhone('5849012345'), isNull);
      expect(Safety.cleanPlate('ts8ek4521'), 'TS 08 EK 4521');
      expect(Safety.cleanPlate('hello'), isNull);
    });

    test('trip keys and tokens', () {
      expect(Safety.parseTripKey('live:5'), ('live', 5));
      expect(Safety.parseTripKey('ride:x'), isNull);
      expect(Safety.parseTripKey('bus:1'), isNull);
      final a = Safety.newToken(), b = Safety.newToken();
      expect(a.length, 16);
      expect(a, isNot(b));
    });

    test('invite text uses PoolPoints and no fare wording', () {
      final t = Safety.inviteText('Ravi Kumar', 'RAVI42');
      expect(t, contains('RAVI42'));
      expect(t, contains('PoolPoints'));
      expect(t.toLowerCase(), isNot(contains('fare')));
    });
  });

  group('Transit', () {
    test('always has a bus, labelled approximate', () {
      final o = Transit.options(kompally.$1, kompally.$2, cmrtc.$1, cmrtc.$2);
      expect(o.any((x) => x.mode == 'bus'), isTrue);
      expect(o.every((x) => x.detail.contains('Approximate')), isTrue);
    });

    test('Miyapur to HITEC City offers metro', () {
      final o = Transit.options(17.4969, 78.3732, 17.4483, 78.3915);
      expect(o.any((x) => x.mode == 'metro'), isTrue);
      for (var i = 1; i < o.length; i++) {
        expect(o[i].approxMinutes >= o[i - 1].approxMinutes, isTrue);
      }
    });
  });
}
