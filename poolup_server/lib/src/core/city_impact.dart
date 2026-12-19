import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo.dart';

/// City-wide impact numbers for the landing page, the deck and the
/// in-app impact screen.
class CityImpacts {
  /// A mature tree absorbs about 21 kg of CO2 a year.
  static const kgCo2PerTreeYear = 21.0;

  static Future<CityImpact> compute(Session session) async {
    final riders = await Rider.db.find(session);
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
    );
    final orgs = await Org.db.count(session);
    final rides = await Ride.db.find(
      session,
      where: (t) => t.status.equals(RideStatus.completed),
    );
    final rideIds = {for (final r in rides) r.id!};
    final members = rideIds.isEmpty
        ? <RideMember>[]
        : await RideMember.db.find(
            session,
            where: (t) => t.rideId.inSet(rideIds),
          );
    final planIds = {for (final c in crews) c.planId};
    final plans = planIds.isEmpty
        ? <CommutePlan>[]
        : await CommutePlan.db.find(
            session,
            where: (t) => t.id.inSet(planIds),
          );

    final checkedIn = members
        .where((m) => m.status == MemberStatus.checkedIn)
        .length;
    final noShows = members
        .where((m) => m.status == MemberStatus.noShow)
        .length;
    final days = {for (final r in rides) r.date}.length;

    return CityImpact(
      riders: riders.length,
      activeCrews: crews.length,
      orgs: orgs,
      rides: rides.length,
      seatsShared: plans.fold(0, (a, p) => a + p.seats),
      moneySaved: round2(riders.fold(0.0, (a, r) => a + r.moneySaved)),
      co2SavedKg: round2(riders.fold(0.0, (a, r) => a + r.co2SavedKg)),
      kmPooled: round2(riders.fold(0.0, (a, r) => a + r.kmPooled)),
      // Every checked-in rider is one solo trip that did not happen.
      carTripsAvoided: checkedIn,
      carsOffRoadDaily: days == 0 ? 0 : round2(checkedIn / days),
      treesEquivalent: round2(
        riders.fold(0.0, (a, r) => a + r.co2SavedKg) / kgCo2PerTreeYear,
      ),
      avgCrewStreak: crews.isEmpty
          ? 0
          : round2(crews.fold(0, (a, c) => a + c.streak) / crews.length),
      noShowRate: members.isEmpty ? 0 : round2(noShows / members.length),
    );
  }
}
