import 'package:serverpod/serverpod.dart' show Session;
import 'package:poolup_server/src/core/rules.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support/ipv4_fallback.dart';
import 'test_tools/serverpod_test_tools.dart';

var _seq = 0;

Future<Rider> _rider(
  Session session,
  String name, {
  VehicleType vehicle = VehicleType.none,
  double? mileage,
  String? upi,
  int currentStreak = 0,
  DateTime? lastRideDate,
}) {
  _seq++;
  return Rider.db.insertRow(
    session,
    Rider(
      name: name,
      phone: '+9190000${_seq.toString().padLeft(5, '0')}',
      vehicle: vehicle,
      mileageKmpl: mileage,
      upiVpa: upi,
      referralCode: 'REF$_seq',
      currentStreak: currentStreak,
      lastRideDate: lastRideDate,
      createdAt: DateTime.now().toUtc(),
    ),
  );
}

Future<CommutePlan> _plan(
  Session session,
  int riderId,
  PlanRole role, {
  int seats = 3,
  int departMinutes = 510,
}) => CommutePlan.db.insertRow(
  session,
  CommutePlan(
    riderId: riderId,
    role: role,
    type: PlanType.daily,
    vehicle: role == PlanRole.offering ? VehicleType.car : VehicleType.none,
    seats: seats,
    pickupLabel: 'Kondapur',
    pickupLat: 17.4647,
    pickupLng: 78.3639,
    dropLabel: 'HITEC City',
    dropLat: 17.4435,
    dropLng: 78.3772,
    departMinutes: departMinutes,
    flexMinutes: 30,
    days: [1, 2, 3, 4, 5],
    distanceKm: 30,
  ),
);

class _Fixture {
  final Rider driver;
  final Rider r1;
  final Rider r2;
  final Crew crew;
  _Fixture(this.driver, this.r1, this.r2, this.crew);
}

Future<_Fixture> _crew(
  Session session, {
  int crewStreak = 0,
  DateTime? crewLast,
  int r1Streak = 0,
  DateTime? r1Last,
}) async {
  for (final code in [
    'FIRST_POOL',
    'STREAK_7',
    'STREAK_30',
    'CO2_100',
    'EARLY_BIRD',
  ]) {
    final exists = await Badge.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code),
    );
    if (exists == null) {
      await Badge.db.insertRow(
        session,
        Badge(code: code, title: code, description: code, icon: '🏅'),
      );
    }
  }
  final driver = await _rider(
    session,
    'Driver',
    vehicle: VehicleType.car,
    mileage: 15,
    upi: 'driver@upi',
  );
  final r1 = await _rider(
    session,
    'Ravi',
    currentStreak: r1Streak,
    lastRideDate: r1Last,
  );
  final r2 = await _rider(session, 'Sita');
  final plan = await _plan(session, driver.id!, PlanRole.offering);
  final crew = await Crew.db.insertRow(
    session,
    Crew(
      name: 'Kondapur → HITEC 8:30',
      driverId: driver.id!,
      planId: plan.id!,
      memberIds: [r1.id!, r2.id!],
      streak: crewStreak,
      bestStreak: crewStreak,
      lastCompletedDate: crewLast,
    ),
  );
  return _Fixture(driver, r1, r2, crew);
}

void main() {
  useIpv4FallbackIfNeeded();
  withServerpod('Given RideEndpoint', (sessionBuilder, endpoints) {
    late Session session;
    setUp(() => session = sessionBuilder.build());

    test('todayRide creates one ride with a PIN and pending members', () async {
      final f = await _crew(session);
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      expect(ride.pin, matches(RegExp(r'^\d{4}$')));
      expect(ride.distanceKm, 30);
      expect(ride.date, Rules.todayIst());
      final again = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      expect(again.id, ride.id);
      final members = await endpoints.ride.members(sessionBuilder, ride.id!);
      expect(members, hasLength(2));
      expect(members.every((m) => m.status == MemberStatus.pending), isTrue);
    });

    test('wrong PIN is rejected', () async {
      final f = await _crew(session);
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      final wrong = ride.pin == '0000' ? '1111' : '0000';
      await expectLater(
        endpoints.ride.checkIn(sessionBuilder, ride.id!, f.r1.id!, wrong),
        throwsA(anything),
      );
      final m = await endpoints.ride.checkIn(
        sessionBuilder,
        ride.id!,
        f.r1.id!,
        ride.pin,
      );
      expect(m.status, MemberStatus.checkedIn);
      expect(m.confirmedVia, 'app');
      expect(m.checkedInAt, isNotNull);
    });

    test('completeRide splits, awards points and grows streaks', () async {
      final today = Rules.todayIst();
      final prev = Rules.previousWorkingDay(today);
      final f = await _crew(
        session,
        crewStreak: 2,
        crewLast: prev,
        r1Streak: 3,
        r1Last: prev,
      );
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      await endpoints.ride.startRide(sessionBuilder, ride.id!, f.driver.id!);
      for (final r in [f.r1, f.r2]) {
        await endpoints.ride.checkIn(sessionBuilder, ride.id!, r.id!, ride.pin);
      }

      // Only the driver may complete.
      await expectLater(
        endpoints.ride.completeRide(sessionBuilder, ride.id!, f.r1.id!, 0, 0),
        throwsA(anything),
      );

      final out = await endpoints.ride.completeRide(
        sessionBuilder,
        ride.id!,
        f.driver.id!,
        0,
        0,
      );
      expect(out, hasLength(3));
      final d = out.first;
      expect(d.riderId, f.driver.id);
      expect(d.ride.status, RideStatus.completed);
      expect(d.ride.totalCost, 231.38);
      expect(d.ride.perHead, 77.13);
      expect(d.myShare, 0);
      expect(d.split, isNull);
      expect(d.pointsEarned, 10 + 3 * 2);
      expect(d.crewStreak, 3);

      final s1 = out.firstWhere((s) => s.riderId == f.r1.id);
      expect(s1.myShare, 77.13);
      expect(s1.pointsEarned, 15);
      expect(s1.newStreak, 4);
      expect(s1.split!.amount, 77.13);
      expect(s1.split!.payeeId, f.driver.id);
      expect(s1.split!.upiLink, contains('pa=driver%40upi'));
      expect(s1.split!.upiLink, contains('am=77.13'));
      expect(s1.newBadges.map((b) => b.code), contains('FIRST_POOL'));
      expect(s1.co2SavedKg, 3.48);
      // solo 231.38 - 77.13
      expect(s1.moneySaved, 154.25);

      final r1 = await Rider.db.findById(session, f.r1.id!);
      expect(r1!.points, 15);
      expect(r1.currentStreak, 4);
      expect(r1.ridesCompleted, 1);
      expect(r1.reliability, 82);
      expect(r1.kmPooled, 30);
      final r2 = await Rider.db.findById(session, f.r2.id!);
      expect(r2!.currentStreak, 1);
      final drv = await Rider.db.findById(session, f.driver.id!);
      expect(drv!.points, 16);
      expect(drv.moneySaved, 154.26);

      final crew = await Crew.db.findById(session, f.crew.id!);
      expect(crew!.streak, 3);
      expect(crew.bestStreak, 3);
      expect(crew.lastCompletedDate, today);

      final ledger = await PointsEntry.db.find(
        session,
        where: (t) => t.riderId.equals(f.r1.id!),
      );
      expect(
        ledger.map((e) => e.reason).toSet(),
        containsAll(['ride', 'checkin']),
      );

      // Completing twice throws.
      await expectLater(
        endpoints.ride.completeRide(
          sessionBuilder,
          ride.id!,
          f.driver.id!,
          0,
          0,
        ),
        throwsA(anything),
      );
    });

    test('completeRide with nobody checked in throws', () async {
      final f = await _crew(session);
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      await expectLater(
        endpoints.ride.completeRide(
          sessionBuilder,
          ride.id!,
          f.driver.id!,
          0,
          0,
        ),
        throwsA(anything),
      );
    });

    test('a no-show resets the crew streak and reliability', () async {
      final f = await _crew(session, crewStreak: 4);
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      await endpoints.ride.checkIn(
        sessionBuilder,
        ride.id!,
        f.r1.id!,
        ride.pin,
      );
      final out = await endpoints.ride.completeRide(
        sessionBuilder,
        ride.id!,
        f.driver.id!,
        0,
        0,
      );
      // One rider: 231.38 / 2.
      expect(out.first.ride.perHead, 115.69);
      expect(out.first.crewStreak, 0);
      final members = await endpoints.ride.members(sessionBuilder, ride.id!);
      expect(
        members.firstWhere((m) => m.riderId == f.r2.id).status,
        MemberStatus.noShow,
      );
      final r2 = await Rider.db.findById(session, f.r2.id!);
      expect(r2!.reliability, 70);
      final crew = await Crew.db.findById(session, f.crew.id!);
      expect(crew!.streak, 0);
    });

    test('markNoShow by the driver penalises the rider', () async {
      final f = await _crew(session, crewStreak: 4);
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      await expectLater(
        endpoints.ride.markNoShow(
          sessionBuilder,
          ride.id!,
          f.r2.id!,
          f.r1.id!,
        ),
        throwsA(anything),
      );
      final m = await endpoints.ride.markNoShow(
        sessionBuilder,
        ride.id!,
        f.r2.id!,
        f.driver.id!,
      );
      expect(m.status, MemberStatus.noShow);
      expect((await Rider.db.findById(session, f.r2.id!))!.reliability, 70);
      expect((await Crew.db.findById(session, f.crew.id!))!.streak, 0);
    });

    test('cancel applies the penalty and returns backup matches', () async {
      final f = await _crew(session, crewStreak: 4);
      // A second driver on the same route, with no crew yet.
      final other = await _rider(
        session,
        'Backup',
        vehicle: VehicleType.car,
        mileage: 15,
      );
      final otherPlan = await _plan(session, other.id!, PlanRole.offering);
      // A ride three days out, so the cancel is "early" (−1).
      final ride = await Ride.db.insertRow(
        session,
        Ride(
          crewId: f.crew.id!,
          date: Rules.todayIst().add(const Duration(days: 3)),
          status: RideStatus.scheduled,
          pin: '4321',
          distanceKm: 30,
        ),
      );
      await RideMember.db.insertRow(
        session,
        RideMember(
          rideId: ride.id!,
          riderId: f.r1.id!,
          status: MemberStatus.confirmed,
        ),
      );
      final backups = await endpoints.ride.cancel(
        sessionBuilder,
        ride.id!,
        f.r1.id!,
      );
      expect(backups, isNotEmpty);
      expect(backups.length, lessThanOrEqualTo(3));
      expect(backups.first.plan.id, otherPlan.id);
      expect(backups.any((b) => b.rider.id == f.driver.id), isFalse);
      final r1 = await Rider.db.findById(session, f.r1.id!);
      expect(r1!.reliability, 79);
      final members = await endpoints.ride.members(sessionBuilder, ride.id!);
      expect(members.single.status, MemberStatus.cancelled);
      expect((await Crew.db.findById(session, f.crew.id!))!.streak, 0);

      // Driver cancel: ride cancelled, same backups for the crew route.
      final driverBackups = await endpoints.ride.cancel(
        sessionBuilder,
        ride.id!,
        f.driver.id!,
      );
      expect(driverBackups.first.plan.id, otherPlan.id);
      expect(
        (await Ride.db.findById(session, ride.id!))!.status,
        RideStatus.cancelled,
      );
    });

    test('confirmTomorrow confirms or cancels the member', () async {
      final f = await _crew(session);
      final yes = await endpoints.ride.confirmTomorrow(
        sessionBuilder,
        f.r1.id!,
        true,
        'voice',
      );
      expect(yes.status, MemberStatus.confirmed);
      expect(yes.confirmedVia, 'voice');
      final no = await endpoints.ride.confirmTomorrow(
        sessionBuilder,
        f.r2.id!,
        false,
        'app',
      );
      expect(no.status, MemberStatus.cancelled);
      expect((await Rider.db.findById(session, f.r2.id!))!.reliability, 79);
      final ride = await Ride.db.findById(session, yes.rideId);
      expect(ride!.date, Rules.todayIst().add(const Duration(days: 1)));
    });

    test('dashboard returns crew, nudges and quests', () async {
      final f = await _crew(session, r1Streak: 6, r1Last: DateTime.utc(2020));
      await Quest.db.insert(session, [
        Quest(
          code: 'POOL_4_DAYS',
          title: 'Pool 4 days',
          target: 4,
          rewardPoints: 50,
        ),
        Quest(
          code: 'BRING_RIDER',
          title: 'Bring a rider',
          target: 1,
          rewardPoints: 100,
        ),
        Quest(
          code: 'SETTLE_ALL',
          title: 'Settle all',
          target: 1,
          rewardPoints: 30,
        ),
      ]);
      final ride = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      await endpoints.ride.checkIn(
        sessionBuilder,
        ride.id!,
        f.r1.id!,
        ride.pin,
      );
      await endpoints.ride.checkIn(
        sessionBuilder,
        ride.id!,
        f.r2.id!,
        ride.pin,
      );
      await endpoints.ride.completeRide(
        sessionBuilder,
        ride.id!,
        f.driver.id!,
        0,
        0,
      );
      // Referral created this week.
      final referred = await _rider(session, 'New');
      await Rider.db.updateRow(
        session,
        referred.copyWith(referredById: f.r1.id),
      );

      final dash = await endpoints.ride.dashboard(sessionBuilder, f.r1.id!);
      expect(dash.crew!.id, f.crew.id);
      expect(dash.todayRide!.id, ride.id);
      expect(dash.myMemberStatus, MemberStatus.checkedIn);
      expect(dash.tier, 'Bronze');
      expect(dash.nextTierAt, 500);
      final types = dash.nudges.map((n) => n.type).toList();
      expect(types, containsAll(['confirm', 'savings', 'quest']));
      expect(
        dash.nudges.firstWhere((n) => n.type == 'quest').action,
        '/payments',
      );
      final q = {for (final p in dash.weekQuests) p.quest.code: p};
      expect(q['POOL_4_DAYS']!.progress, 1);
      expect(q['BRING_RIDER']!.progress, 1);
      expect(q['BRING_RIDER']!.completed, isTrue);
      expect(q['SETTLE_ALL']!.progress, 0);

      // Streak nudge: currentStreak 6 -> 7 is one ride away.
      final s = await Rider.db.findById(session, f.r2.id!);
      await Rider.db.updateRow(session, s!.copyWith(currentStreak: 6));
      final d2 = await endpoints.ride.dashboard(sessionBuilder, f.r2.id!);
      expect(d2.nudges.first.title, contains('7-day streak'));

      // No crew: "Find your crew".
      final loner = await _rider(session, 'Loner');
      final d3 = await endpoints.ride.dashboard(sessionBuilder, loner.id!);
      expect(d3.crew, isNull);
      expect(d3.nudges.single.action, '/plan/new');
      expect(d3.weekQuests, hasLength(3));
    });

    test('history lists the crew rides newest first', () async {
      final f = await _crew(session);
      final today = await endpoints.ride.todayRide(sessionBuilder, f.crew.id!);
      await endpoints.ride.confirmTomorrow(
        sessionBuilder,
        f.r1.id!,
        true,
        'app',
      );
      final h = await endpoints.ride.history(sessionBuilder, f.r1.id!);
      expect(h, hasLength(2));
      expect(h.last.id, today.id);
      expect(
        await endpoints.ride.history(sessionBuilder, f.driver.id!),
        hasLength(2),
      );
    });
  });
}
