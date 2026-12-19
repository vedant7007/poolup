import 'package:poolup_server/src/core/rules.dart';
import 'package:poolup_server/src/core/seed.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

DateTime nextWeekday(int weekday) {
  final today = Rules.todayIst();
  final ahead = (weekday - today.weekday + 7) % 7;
  return today.add(Duration(days: ahead == 0 ? 7 : ahead));
}

CommutePlan trip(int riderId, PlanRole role, DateTime date, {int seats = 1}) =>
    CommutePlan(
      riderId: riderId,
      role: role,
      type: PlanType.oneTime,
      vehicle: role == PlanRole.offering ? VehicleType.car : VehicleType.none,
      seats: seats,
      pickupLabel: 'Kompally',
      pickupLat: 17.5406,
      pickupLng: 78.4867,
      dropLabel: 'RGIA Airport',
      dropLat: 17.2403,
      dropLng: 78.4294,
      departMinutes: 18 * 60 + 15,
      flexMinutes: 30,
      days: [],
      oneTimeDate: date,
    );

void main() {
  withServerpod('Given the seeded demo', (sb, endpoints) {
    test('rider schedules an airport trip, requests, driver accepts', () async {
      final s = sb.build();
      await Seed.run(s);
      await Seed.run(s);
      expect(
        await CommutePlan.db.count(
          s,
          where: (t) => t.type.equals(PlanType.oneTime),
        ),
        2,
      );
      final ravi = (await Rider.db.findFirstRow(
        s,
        where: (t) => t.phone.equals(Seed.heroPhone),
      ))!;
      final sat = nextWeekday(6);
      final mine = await endpoints.schedule.saveTrip(
        sb,
        trip(ravi.id!, PlanRole.seeking, sat),
      );
      expect(mine.type, PlanType.oneTime);
      expect(mine.days, [6]);

      final matches = await endpoints.schedule.matches(sb, mine.id!);
      expect(matches, isNotEmpty);
      final priya = matches.first;
      expect(priya.rider.name, 'Priya Reddy');
      expect(priya.plan.dropLabel, 'RGIA Airport');

      // A one-time trip never shows up in daily matching.
      final daily = (await CommutePlan.db.findFirstRow(
        s,
        where: (t) =>
            t.riderId.equals(ravi.id!) & t.type.equals(PlanType.daily),
      ))!;
      final dm = await endpoints.plan.findMatches(sb, daily.id!);
      expect(dm.any((m) => m.plan.type == PlanType.oneTime), isFalse);

      final req = await endpoints.schedule.requestSeat(
        sb,
        ravi.id!,
        mine.id!,
        priya.plan.id!,
      );
      expect(req.status, 'pending');
      expect(req.ownerName, 'Priya Reddy');
      // Asking twice returns the same request.
      final again = await endpoints.schedule.requestSeat(
        sb,
        ravi.id!,
        mine.id!,
        priya.plan.id!,
      );
      expect(again.id, req.id);

      final up = await endpoints.schedule.upcoming(sb, priya.rider.id!);
      expect(up.single.requests.single.requesterName, 'Ravi Kumar');
      await expectLater(
        endpoints.schedule.respond(sb, ravi.id!, req.id!, true),
        throwsA(isA<PoolUpException>()),
      );
      final ok = await endpoints.schedule.respond(
        sb,
        priya.rider.id!,
        req.id!,
        true,
      );
      expect(ok.status, 'accepted');
      final up2 = await endpoints.schedule.upcoming(sb, priya.rider.id!);
      expect(up2.single.seatsTaken, 1);

      // Ravi's trip is full now, so it shows no more drivers.
      expect(await endpoints.schedule.matches(sb, mine.id!), isEmpty);

      expect(await endpoints.schedule.cancelTrip(sb, ravi.id!, mine.id!), true);
      expect(await endpoints.schedule.upcoming(sb, ravi.id!), isEmpty);
      final after = await endpoints.schedule.upcoming(sb, priya.rider.id!);
      expect(after.single.requests, isEmpty);
    });

    test('past date and wrong day are refused', () async {
      final s = sb.build();
      await Seed.run(s);
      final ravi = (await Rider.db.findFirstRow(
        s,
        where: (t) => t.phone.equals(Seed.heroPhone),
      ))!;
      await expectLater(
        endpoints.schedule.saveTrip(
          sb,
          trip(
            ravi.id!,
            PlanRole.seeking,
            Rules.todayIst().subtract(const Duration(days: 1)),
          ),
        ),
        throwsA(isA<PoolUpException>()),
      );
      final sun = await endpoints.schedule.saveTrip(
        sb,
        trip(ravi.id!, PlanRole.seeking, nextWeekday(7)),
      );
      final priyaPlan = (await CommutePlan.db.findFirstRow(
        s,
        where: (t) =>
            t.type.equals(PlanType.oneTime) & t.role.equals(PlanRole.offering),
      ))!;
      await expectLater(
        endpoints.schedule.requestSeat(sb, ravi.id!, sun.id!, priyaPlan.id!),
        throwsA(isA<PoolUpException>()),
      );
    });
  });
}
