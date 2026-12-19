/// Admin metrics computed from plain rows, so the maths is unit-testable.
library;

import '../generated/protocol.dart';
import 'geo.dart';
import 'rules.dart';

class Metrics {
  static Map<String, double> compute({
    required List<Ride> rides,
    required List<RideMember> members,
    required List<Split> splits,
    required List<Rider> riders,
    required Map<int, int> driverByCrew,
    DateTime? now,
  }) {
    final completed = rides
        .where((r) => r.status == RideStatus.completed)
        .toList();
    final completedIds = {for (final r in completed) r.id!};
    final rideMembers = members
        .where((m) => completedIds.contains(m.rideId))
        .toList();
    final noShows = rideMembers
        .where((m) => m.status == MemberStatus.noShow)
        .length;

    final since = Rules.todayIst(now).subtract(const Duration(days: 7));
    final recent = {
      for (final r in completed)
        if (!r.date.isBefore(since)) r.id!: r,
    };
    final active = <int>{};
    for (final m in rideMembers) {
      if (recent.containsKey(m.rideId) && m.status == MemberStatus.checkedIn) {
        active.add(m.riderId);
      }
    }
    for (final r in recent.values) {
      final driver = driverByCrew[r.crewId];
      if (driver != null) active.add(driver);
    }

    final settled = splits.where((s) => s.status == SplitStatus.settled).length;
    return {
      'rides': completed.length.toDouble(),
      'activeRiders': active.length.toDouble(),
      'noShowRate': rideMembers.isEmpty
          ? 0
          : round2(noShows / rideMembers.length),
      'settlementRate': splits.isEmpty ? 0 : round2(settled / splits.length),
      'co2SavedKg': round2(riders.fold(0.0, (a, r) => a + r.co2SavedKg)),
      'moneySaved': round2(riders.fold(0.0, (a, r) => a + r.moneySaved)),
    };
  }
}
