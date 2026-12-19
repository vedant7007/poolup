import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'rules.dart';

/// Weekly quest progress (PRD 6.8). Weeks start on Monday, IST.
class GameQuests {
  /// Monday of the IST week that contains [now], as a UTC date-only value
  /// (the same keying Ride.date uses).
  static DateTime weekStartIst([DateTime? now]) {
    final today = Rules.todayIst(now);
    return today.subtract(Duration(days: today.weekday - 1));
  }

  static Future<List<QuestProgress>> progressFor(
    Session session,
    int riderId, {
    DateTime? now,
  }) async {
    final quests = await Quest.db.find(session, orderBy: (t) => t.id);
    if (quests.isEmpty) return [];

    final weekStart = weekStartIst(now);
    final weekEnd = weekStart.add(const Duration(days: 7));
    // Real instant at which the IST week started (Monday 00:00 IST).
    final weekStartInstant = weekStart.subtract(
      const Duration(hours: 5, minutes: 30),
    );

    final weekRides = await Ride.db.find(
      session,
      where: (t) =>
          (t.date >= weekStart) &
          (t.date < weekEnd) &
          t.status.notEquals(RideStatus.cancelled),
    );

    final progress = <String, int>{};
    final codes = quests.map((q) => q.code).toSet();

    if (codes.contains('POOL_4_DAYS')) {
      progress['POOL_4_DAYS'] = await _pooledDays(
        session,
        riderId,
        weekRides.where((r) => r.status == RideStatus.completed).toList(),
      );
    }
    if (codes.contains('BRING_RIDER')) {
      progress['BRING_RIDER'] = await Rider.db.count(
        session,
        where: (t) =>
            t.referredById.equals(riderId) & (t.createdAt >= weekStartInstant),
      );
    }
    if (codes.contains('SETTLE_ALL')) {
      final open = await Split.db.count(
        session,
        where: (t) =>
            t.payerId.equals(riderId) &
            t.status.inSet({SplitStatus.unpaid, SplitStatus.paidClaimed}),
      );
      final weekRideIds = weekRides.map((r) => r.id!).toSet();
      final thisWeek = weekRideIds.isEmpty
          ? 0
          : await Split.db.count(
              session,
              where: (t) =>
                  t.payerId.equals(riderId) & t.rideId.inSet(weekRideIds),
            );
      progress['SETTLE_ALL'] = (open == 0 && thisWeek > 0) ? 1 : 0;
    }

    return [
      for (final q in quests)
        QuestProgress(
          quest: q,
          progress: progress[q.code] ?? 0,
          completed: (progress[q.code] ?? 0) >= q.target,
        ),
    ];
  }

  /// Distinct days this week with a completed ride where the rider drove
  /// or checked in.
  static Future<int> _pooledDays(
    Session session,
    int riderId,
    List<Ride> completed,
  ) async {
    if (completed.isEmpty) return 0;
    final crewIds = completed.map((r) => r.crewId).toSet();
    final crews = await Crew.db.find(
      session,
      where: (t) => t.id.inSet(crewIds),
    );
    final drivenCrews = {
      for (final c in crews)
        if (c.driverId == riderId) c.id!,
    };
    final checkedIn = await RideMember.db.find(
      session,
      where: (t) =>
          t.riderId.equals(riderId) &
          t.rideId.inSet(completed.map((r) => r.id!).toSet()) &
          t.status.equals(MemberStatus.checkedIn),
    );
    final checkedInRides = checkedIn.map((m) => m.rideId).toSet();
    final days = <DateTime>{
      for (final r in completed)
        if (drivenCrews.contains(r.crewId) || checkedInRides.contains(r.id))
          Rules.dateOnly(r.date),
    };
    return days.length;
  }
}
