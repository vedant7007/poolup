import 'package:poolup_server/src/core/identity.dart';
import 'package:poolup_server/src/core/matching.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

CommutePlan plan(
  PlanRole role, {
  double lat = 17.5406,
  int depart = 510,
  List<int> days = const [1, 2, 3, 4, 5],
}) => CommutePlan(
  id: 1,
  riderId: 1,
  role: role,
  type: PlanType.daily,
  vehicle: role == PlanRole.offering ? VehicleType.car : VehicleType.none,
  seats: 3,
  pickupLabel: 'A',
  pickupLat: lat,
  pickupLng: 78.4867,
  dropLabel: 'B',
  dropLat: 17.5946,
  dropLng: 78.4875,
  departMinutes: depart,
  flexMinutes: 30,
  days: days,
);

Rider rider({int? orgId, int reliability = 80}) => Rider(
  id: 1,
  name: 'R',
  phone: '9000000000',
  orgId: orgId,
  vehicle: VehicleType.car,
  mileageKmpl: 15,
  reliability: reliability,
  referralCode: 'RXXX10',
  createdAt: DateTime.utc(2026),
);

void main() {
  group('Matching.score', () {
    test('identical route, same org, full reliability scores 100', () {
      final r = Matching.score(
        plan(PlanRole.seeking),
        rider(orgId: 1),
        plan(PlanRole.offering),
        rider(orgId: 1, reliability: 100),
      )!;
      expect(r.score, 100);
      expect(r.sameOrg, isTrue);
      expect(r.estShare, greaterThan(0));
    });

    test('farther pickup and later time lower the score', () {
      final best = Matching.score(
        plan(PlanRole.seeking),
        rider(),
        plan(PlanRole.offering),
        rider(),
      )!;
      final worse = Matching.score(
        plan(PlanRole.seeking),
        rider(),
        plan(PlanRole.offering, lat: 17.53, depart: 530, days: [1, 3]),
        rider(),
      )!;
      expect(worse.score, lessThan(best.score));
      expect(worse.sharedDays, [1, 3]);
      expect(worse.dayScore, closeTo(4, 0.01));
    });

    test('drops candidates too far, without shared days or out of time', () {
      final me = plan(PlanRole.seeking, days: [1, 2]);
      expect(
        Matching.score(
          me,
          rider(),
          plan(PlanRole.offering, lat: 17.50),
          rider(),
        ),
        isNull,
      );
      expect(
        Matching.score(
          me,
          rider(),
          plan(PlanRole.offering, days: [6, 7]),
          rider(),
        ),
        isNull,
      );
      expect(
        Matching.score(
          me,
          rider(),
          plan(PlanRole.offering, depart: 600),
          rider(),
        ),
        isNull,
      );
    });
  });

  group('Identity', () {
    test('phones, codes, domains and crew names', () {
      expect(Identity.normalizePhone('+91 90000-00001'), '9000000001');
      expect(Identity.referralPrefix('Al'), 'ALXX');
      expect(
        Identity.emailMatchesDomain('a@staff.vce.ac.in', 'staff.vce.ac.in'),
        isTrue,
      );
      expect(
        Identity.emailMatchesDomain('a@vce.ac.in', 'staff.vce.ac.in'),
        isFalse,
      );
      expect(
        Identity.crewName('Kompally', 'CMRTC', 510),
        'Kompally → CMRTC 8:30 AM',
      );
      expect(Identity.timeLabel(0), '12:00 AM');
      expect(Identity.timeLabel(13 * 60 + 5), '1:05 PM');
    });
  });
}
