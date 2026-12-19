import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'ride_engine.dart';
import 'rules.dart';

/// Weekly quest progress (computed, not stored).
class Quests {
  /// Monday of the current ISO week, as an IST calendar day.
  static DateTime weekStartIst([DateTime? now]) {
    final today = Rules.todayIst(now);
    return today.subtract(Duration(days: today.weekday - 1));
  }

  /// The same Monday as a UTC instant (IST midnight).
  static DateTime weekStartUtc([DateTime? now]) =>
      weekStartIst(now).subtract(const Duration(hours: 5, minutes: 30));

  static Future<List<QuestProgress>> progressFor(
    Session session,
    int riderId, {
    DateTime? now,
  }) async {
    final quests = await Quest.db.find(session, orderBy: (t) => t.id);
    if (quests.isEmpty) return [];
    final weekStart = weekStartIst(now);

    final result = <QuestProgress>[];
    for (final q in quests) {
      final progress = switch (q.code) {
        'POOL_4_DAYS' => await _poolDays(session, riderId, weekStart),
        'BRING_RIDER' => await Rider.db.count(
          session,
          where: (t) =>
              t.referredById.equals(riderId) &
              (t.createdAt >= weekStartUtc(now)),
        ),
        'SETTLE_ALL' => await _settleAll(session, riderId, weekStart),
        _ => 0,
      };
      result.add(
        QuestProgress(
          quest: q,
          progress: progress,
          completed: progress >= q.target,
        ),
      );
    }
    return result;
  }

  static Future<int> _poolDays(
    Session session,
    int riderId,
    DateTime weekStart,
  ) async {
    final rides = await RideEngine.participatedRides(
      session,
      riderId,
      status: RideStatus.completed,
      from: weekStart,
    );
    return rides.map((r) => Rules.dateOnly(r.date)).toSet().length;
  }

  static Future<int> _settleAll(
    Session session,
    int riderId,
    DateTime weekStart,
  ) async {
    final open = await Split.db.count(
      session,
      where: (t) =>
          t.payerId.equals(riderId) &
          t.status.inSet({SplitStatus.unpaid, SplitStatus.paidClaimed}),
    );
    if (open > 0) return 0;
    final splits = await Split.db.find(
      session,
      where: (t) => t.payerId.equals(riderId),
    );
    if (splits.isEmpty) return 0;
    final rideIds = splits.map((s) => s.rideId).toSet();
    final thisWeek = await Ride.db.count(
      session,
      where: (t) => t.id.inSet(rideIds) & (t.date >= weekStart),
    );
    return thisWeek > 0 ? 1 : 0;
  }
}
