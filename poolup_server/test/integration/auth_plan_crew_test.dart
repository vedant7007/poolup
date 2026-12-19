import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

CommutePlan _plan(
  int riderId,
  PlanRole role, {
  double pickupLat = 17.5406,
  double pickupLng = 78.4867,
  VehicleType vehicle = VehicleType.none,
  int seats = 1,
  int depart = 510,
}) => CommutePlan(
  riderId: riderId,
  role: role,
  type: PlanType.daily,
  vehicle: vehicle,
  seats: seats,
  pickupLabel: 'Kompally',
  pickupLat: pickupLat,
  pickupLng: pickupLng,
  dropLabel: 'CMRTC',
  dropLat: 17.5946,
  dropLng: 78.4875,
  departMinutes: depart,
  flexMinutes: 30,
  days: [1, 2, 3, 4, 5],
);

void main() {
  withServerpod('Given the auth endpoint', (sessionBuilder, endpoints) {
    test('register gives both riders referral points', () async {
      final a = await endpoints.auth.register(
        sessionBuilder,
        '9100000001',
        'Ravi Kumar',
        null,
        VehicleType.none,
        null,
        null,
        null,
      );
      expect(a.referralCode, matches(RegExp(r'^RAVI\d{2}$')));
      expect(a.points, 0);
      expect(a.reliability, 80);

      final b = await endpoints.auth.register(
        sessionBuilder,
        '+91 91000 00002',
        'Sai Teja',
        null,
        VehicleType.bike,
        45,
        'saiteja@okaxis',
        a.referralCode.toLowerCase(),
      );
      expect(b.phone, '9100000002');
      expect(b.referredById, a.id);
      expect(b.points, 100);

      final again = await endpoints.auth.verifyOtp(
        sessionBuilder,
        '9100000001',
        '1234',
      );
      expect(again!.points, 100);
      expect(again.lifetimePoints, 100);
    });

    test('duplicate phone throws', () async {
      Future<Rider> reg() => endpoints.auth.register(
        sessionBuilder,
        '9100000003',
        'Priya',
        null,
        VehicleType.none,
        null,
        null,
        null,
      );
      await reg();
      await expectLater(reg(), throwsA(anything));
    });

    test('verifyOtp: wrong otp throws, new phone returns null', () async {
      await expectLater(
        endpoints.auth.verifyOtp(sessionBuilder, '9100000009', '0000'),
        throwsA(anything),
      );
      expect(
        await endpoints.auth.verifyOtp(sessionBuilder, '9100000009', '1234'),
        isNull,
      );
    });

    test('verifyOrgEmail checks the domain', () async {
      final orgs = await endpoints.admin.seed(sessionBuilder);
      expect(orgs, isTrue);
      final cmrtc = (await endpoints.auth.listOrgs(
        sessionBuilder,
      )).firstWhere((o) => o.emailDomain == 'cmrtc.ac.in');
      final r = await endpoints.auth.register(
        sessionBuilder,
        '9100000010',
        'Meena',
        cmrtc.id,
        VehicleType.none,
        null,
        null,
        null,
      );
      await expectLater(
        endpoints.auth.verifyOrgEmail(sessionBuilder, r.id!, 'meena@gmail.com'),
        throwsA(anything),
      );
      final ok = await endpoints.auth.verifyOrgEmail(
        sessionBuilder,
        r.id!,
        'Meena@CMRTC.ac.in',
      );
      expect(ok.orgVerified, isTrue);

      final edited = await endpoints.auth.updateProfile(
        sessionBuilder,
        ok.copyWith(name: 'Meena K', points: 99999, reliability: 100),
      );
      expect(edited.name, 'Meena K');
      expect(edited.points, 0);
      expect(edited.reliability, 80);
      expect(edited.orgVerified, isTrue);
    });
  });

  withServerpod('Given plans and crews', (sessionBuilder, endpoints) {
    Future<Rider> rider(String phone, String name, VehicleType v) =>
        endpoints.auth.register(
          sessionBuilder,
          phone,
          name,
          null,
          v,
          v == VehicleType.none ? null : 15,
          v == VehicleType.none ? null : 'driver@okaxis',
          null,
        );

    test('savePlan computes distance and clamps seats', () async {
      final d = await rider('9200000001', 'Driver', VehicleType.bike);
      final p = await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(d.id!, PlanRole.offering, vehicle: VehicleType.bike, seats: 3),
      );
      expect(p.id, isNotNull);
      expect(p.seats, 1);
      expect(p.distanceKm, closeTo(7.8, 0.5));

      final edited = await endpoints.plan.savePlan(
        sessionBuilder,
        p.copyWith(departMinutes: 540),
      );
      expect(edited.id, p.id);
      expect(edited.departMinutes, 540);

      await expectLater(
        endpoints.plan.savePlan(
          sessionBuilder,
          _plan(d.id!, PlanRole.seeking).copyWith(days: []),
        ),
        throwsA(anything),
      );
      expect(await endpoints.plan.deletePlan(sessionBuilder, p.id!), isTrue);
      expect(await endpoints.plan.myPlans(sessionBuilder, d.id!), isEmpty);
    });

    test('findMatches ranks the closer plan first', () async {
      final seeker = await rider('9200000002', 'Seeker', VehicleType.none);
      final near = await rider('9200000003', 'Near', VehicleType.car);
      final far = await rider('9200000004', 'Far', VehicleType.car);
      final mine = await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(seeker.id!, PlanRole.seeking),
      );
      await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(
          far.id!,
          PlanRole.offering,
          vehicle: VehicleType.car,
          seats: 3,
          pickupLat: 17.5250,
        ),
      );
      await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(
          near.id!,
          PlanRole.offering,
          vehicle: VehicleType.car,
          seats: 3,
          pickupLat: 17.5420,
        ),
      );
      final matches = await endpoints.plan.findMatches(
        sessionBuilder,
        mine.id!,
      );
      expect(matches.length, 2);
      expect(matches.first.rider.id, near.id);
      expect(matches.first.score, greaterThan(matches.last.score));
      expect(matches.first.rider.phone, startsWith('******'));
    });

    test('crew join request then accept', () async {
      final d = await rider('9200000005', 'Sai Teja', VehicleType.bike);
      final r = await rider('9200000006', 'Ravi', VehicleType.none);
      final other = await rider('9200000007', 'Late', VehicleType.none);
      final dp = await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(d.id!, PlanRole.offering, vehicle: VehicleType.bike),
      );
      final rp = await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(r.id!, PlanRole.seeking),
      );
      final op = await endpoints.plan.savePlan(
        sessionBuilder,
        _plan(other.id!, PlanRole.seeking),
      );
      final crew = await endpoints.crew.createCrew(
        sessionBuilder,
        d.id!,
        dp.id!,
        null,
      );
      expect(crew.name, 'Kompally → CMRTC 8:30 AM');
      final same = await endpoints.crew.createCrew(
        sessionBuilder,
        d.id!,
        dp.id!,
        'Other',
      );
      expect(same.id, crew.id);

      final req = await endpoints.crew.requestJoin(
        sessionBuilder,
        crew.id!,
        r.id!,
        rp.id!,
      );
      expect(req.status, 'pending');
      await expectLater(
        endpoints.crew.requestJoin(sessionBuilder, crew.id!, r.id!, rp.id!),
        throwsA(anything),
      );
      final pending = await endpoints.crew.pendingRequests(
        sessionBuilder,
        d.id!,
      );
      expect(pending.map((p) => p.id), [req.id]);

      final done = await endpoints.crew.respond(sessionBuilder, req.id!, true);
      expect(done.status, 'accepted');
      final mine = await endpoints.crew.myCrew(sessionBuilder, r.id!);
      expect(mine!.memberIds, [r.id]);
      final members = await endpoints.crew.crewMembers(
        sessionBuilder,
        crew.id!,
      );
      expect(members.map((m) => m.id), [d.id, r.id]);
      expect(members.first.phone, '******0005');

      final badges = await endpoints.crew.pendingRequests(
        sessionBuilder,
        d.id!,
      );
      expect(badges, isEmpty);

      // Bike has one seat, so the crew is now full.
      await expectLater(
        endpoints.crew.requestJoin(sessionBuilder, crew.id!, other.id!, op.id!),
        throwsA(anything),
      );

      expect(
        await endpoints.crew.leaveCrew(sessionBuilder, crew.id!, r.id!),
        isTrue,
      );
      expect(await endpoints.crew.myCrew(sessionBuilder, r.id!), isNull);
      expect(
        await endpoints.crew.leaveCrew(sessionBuilder, crew.id!, d.id!),
        isTrue,
      );
      expect(await endpoints.crew.myCrew(sessionBuilder, d.id!), isNull);
    });
  });

  withServerpod('Given the demo seed', (sessionBuilder, endpoints) {
    test('seed loads data, metrics add up and Ravi has matches', () async {
      expect(await endpoints.admin.seed(sessionBuilder), isTrue);
      // Seeding twice must also work (it wipes first).
      expect(await endpoints.admin.seed(sessionBuilder), isTrue);

      expect((await endpoints.auth.listOrgs(sessionBuilder)).length, 5);
      final ravi = await endpoints.auth.verifyOtp(
        sessionBuilder,
        '9000000001',
        '1234',
      );
      expect(ravi, isNotNull);
      expect(ravi!.name, 'Ravi Kumar');
      expect(ravi.points, 420);
      expect(ravi.lifetimePoints, 420);
      expect(ravi.currentStreak, 6);
      expect(ravi.reliability, 86);
      expect(ravi.orgVerified, isTrue);

      final crew = await endpoints.crew.myCrew(sessionBuilder, ravi.id!);
      expect(crew!.name, 'Kompally → CMRTC 8:30 AM');
      expect(crew.streak, 6);

      final plans = await endpoints.plan.myPlans(sessionBuilder, ravi.id!);
      final matches = await endpoints.plan.findMatches(
        sessionBuilder,
        plans.single.id!,
      );
      expect(matches.length, greaterThanOrEqualTo(3));
      expect(matches.map((m) => m.score).toSet().length, greaterThan(1));

      final m = await endpoints.admin.metrics(sessionBuilder);
      expect(m['rides'], greaterThan(30));
      expect(m['activeRiders'], greaterThan(5));
      expect(m['noShowRate'], greaterThan(0));
      expect(m['noShowRate'], lessThan(0.1));
      expect(m['settlementRate'], inInclusiveRange(0.7, 0.95));
      expect(m['co2SavedKg'], greaterThan(0));
      expect(m['moneySaved'], greaterThan(0));
    });
  });
}
