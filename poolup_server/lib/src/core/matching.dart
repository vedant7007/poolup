import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo.dart';
import 'rules.dart';
import 'schedule_rules.dart';
import 'errors.dart';

/// Matching engine (MT-01). Scores every active plan with the opposite
/// role against [plan] and returns the best ones first.
class Matching {
  static Future<List<MatchResult>> findMatches(
    Session session,
    CommutePlan plan, {
    int limit = 20,
    Set<int> excludeRiderIds = const {},
  }) async {
    final me = await Rider.db.findById(session, plan.riderId);
    if (me == null) throw notFound('Rider not found');
    final otherRole = plan.role == PlanRole.offering
        ? PlanRole.seeking
        : PlanRole.offering;
    final candidates = await CommutePlan.db.find(
      session,
      where: (t) =>
          t.role.equals(otherRole) &
          t.active.equals(true) &
          t.riderId.notEquals(plan.riderId),
    );
    final riderIds = candidates.map((c) => c.riderId).toSet();
    final riders = {
      for (final r in await Rider.db.find(
        session,
        where: (t) => t.id.inSet(riderIds.isEmpty ? {-1} : riderIds),
      ))
        r.id!: r,
    };
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
    );
    final crewByPlan = {for (final c in crews) c.planId: c};

    final results = <MatchResult>[];
    for (final c in candidates) {
      if (c.type == PlanType.oneTime &&
          !ScheduleRules.isUpcoming(c, DateTime.now().toUtc())) {
        continue;
      }
      final other = riders[c.riderId];
      if (other == null || excludeRiderIds.contains(other.id)) continue;
      // Safety: "verified only" riders only see people whose college or
      // office email is verified, and are only shown to verified people.
      if ((me.verifiedOnly && !other.orgVerified) ||
          (other.verifiedOnly && !me.orgVerified)) {
        continue;
      }
      if ((me.womenOnly || other.womenOnly) &&
          !(me.gender == 'female' && other.gender == 'female')) {
        continue;
      }
      final r = score(plan, me, c, other);
      if (r == null) continue;
      // Seat check: the offering side must have room.
      final offering = plan.role == PlanRole.offering ? plan : c;
      final crew = crewByPlan[offering.id];
      if (crew != null && crew.memberIds.length >= offering.seats) continue;
      results.add(
        r.copyWith(
          crewId: crewByPlan[c.id]?.id,
          rider: other.copyWith(phone: Rules.maskPhone(other.phone)),
        ),
      );
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results.take(limit).toList();
  }

  /// Pure scoring, see API_CONTRACT section 3. Null means "not a match".
  static MatchResult? score(
    CommutePlan mine,
    Rider me,
    CommutePlan theirs,
    Rider them,
  ) {
    final pickupKm = haversineKm(
      mine.pickupLat,
      mine.pickupLng,
      theirs.pickupLat,
      theirs.pickupLng,
    );
    final dropKm = haversineKm(
      mine.dropLat,
      mine.dropLng,
      theirs.dropLat,
      theirs.dropLng,
    );
    if (pickupKm > Rules.maxMatchKm || dropKm > Rules.maxMatchKm) return null;

    // Daily commutes match daily commutes on shared weekdays; scheduled
    // (one-time) trips match only trips on the same calendar date.
    if (mine.type != theirs.type) return null;
    final shared = mine.days.where(theirs.days.contains).toList()..sort();
    if (mine.type == PlanType.daily && shared.isEmpty) return null;
    if (mine.type == PlanType.oneTime &&
        !ScheduleRules.sameDate(mine.oneTimeDate, theirs.oneTimeDate)) {
      return null;
    }

    final diff = (mine.departMinutes - theirs.departMinutes).abs();
    final window = mine.flexMinutes + theirs.flexMinutes;
    if (diff > window) return null;

    final pickupScore = (1 - pickupKm / Rules.maxMatchKm) * 35;
    final dropScore = (1 - dropKm / Rules.maxMatchKm) * 25;
    final timeScore = window == 0 ? 20.0 : (1 - diff / window) * 20;
    final seekerDays = mine.role == PlanRole.seeking ? mine.days : theirs.days;
    final dayScore = seekerDays.isEmpty
        ? 10.0
        : shared.length / seekerDays.length * 10;
    final sameOrg = me.orgId != null && me.orgId == them.orgId;
    final orgScore = sameOrg ? 5.0 : 0.0;
    final reliabilityScore = them.reliability / 100 * 5;
    final total =
        pickupScore +
        dropScore +
        timeScore +
        dayScore +
        orgScore +
        reliabilityScore;

    final offering = mine.role == PlanRole.offering ? mine : theirs;
    final driver = mine.role == PlanRole.offering ? me : them;
    final dist = offering.distanceKm > 0
        ? offering.distanceKm
        : roadKm(
            offering.pickupLat,
            offering.pickupLng,
            offering.dropLat,
            offering.dropLng,
          );
    final est = Rules.split(
      distanceKm: dist,
      detourKm: 0,
      mileageKmpl: Rules.mileageFor(offering.vehicle.name, driver.mileageKmpl),
      tollCost: 0,
      riders: 1,
    ).perHead;

    return MatchResult(
      plan: theirs,
      rider: them,
      score: total.round().clamp(0, 100),
      pickupScore: round2(pickupScore),
      dropScore: round2(dropScore),
      timeScore: round2(timeScore),
      dayScore: round2(dayScore),
      orgScore: orgScore,
      reliabilityScore: round2(reliabilityScore),
      pickupKm: round2(pickupKm),
      dropKm: round2(dropKm),
      timeDiffMin: diff,
      sharedDays: shared,
      sameOrg: sameOrg,
      estShare: est,
    );
  }
}
