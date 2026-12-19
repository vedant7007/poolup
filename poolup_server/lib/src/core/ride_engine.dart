import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo.dart';
import 'matching.dart';
import 'rewards_engine.dart';
import 'rules.dart';
import 'errors.dart';

/// Ride lifecycle logic (MT-03): daily rides, check-in, completion,
/// cancellations and no-shows. Endpoints stay thin and call into here.
class RideEngine {
  static final _random = math.Random.secure();

  static String newPin() => _random.nextInt(10000).toString().padLeft(4, '0');

  static bool isInCrew(Crew crew, int riderId) =>
      crew.driverId == riderId || crew.memberIds.contains(riderId);

  /// The rider's active crew, as driver first, then as member.
  static Future<Crew?> activeCrewFor(
    Session session,
    int riderId, {
    Transaction? transaction,
  }) async {
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
      orderBy: (t) => t.id,
      transaction: transaction,
    );
    for (final c in crews) {
      if (c.driverId == riderId) return c;
    }
    for (final c in crews) {
      if (c.memberIds.contains(riderId)) return c;
    }
    return null;
  }

  /// Every crew (active or not) the rider drives or belongs to.
  static Future<List<Crew>> crewsOf(
    Session session,
    int riderId, {
    Transaction? transaction,
  }) async {
    final crews = await Crew.db.find(session, transaction: transaction);
    return crews.where((c) => isInCrew(c, riderId)).toList();
  }

  static Future<CommutePlan> planOf(
    Session session,
    Crew crew, {
    Transaction? transaction,
  }) async {
    final plan = await CommutePlan.db.findById(
      session,
      crew.planId,
      transaction: transaction,
    );
    if (plan == null) throw notFound('Crew plan not found');
    return plan;
  }

  static double distanceOf(CommutePlan plan) => plan.distanceKm > 0
      ? plan.distanceKm
      : roadKm(plan.pickupLat, plan.pickupLng, plan.dropLat, plan.dropLng);

  /// Finds or creates the crew's ride for [date] and makes sure every
  /// current crew member has a RideMember row.
  static Future<Ride> ensureRide(
    Session session,
    Crew crew,
    DateTime date, {
    Transaction? transaction,
  }) async {
    final day = Rules.dateOnly(date);
    var ride = await Ride.db.findFirstRow(
      session,
      where: (t) => t.crewId.equals(crew.id!) & t.date.equals(day),
      transaction: transaction,
    );
    if (ride == null) {
      final plan = await planOf(session, crew, transaction: transaction);
      ride = await Ride.db.insertRow(
        session,
        Ride(
          crewId: crew.id!,
          date: day,
          status: RideStatus.scheduled,
          pin: newPin(),
          distanceKm: distanceOf(plan),
        ),
        transaction: transaction,
      );
    }
    final existing = await RideMember.db.find(
      session,
      where: (t) => t.rideId.equals(ride!.id!),
      transaction: transaction,
    );
    final have = existing.map((m) => m.riderId).toSet();
    final missing = crew.memberIds.where((id) => !have.contains(id)).toList();
    if (missing.isNotEmpty) {
      await RideMember.db.insert(
        session,
        [
          for (final id in missing)
            RideMember(
              rideId: ride.id!,
              riderId: id,
              status: MemberStatus.pending,
            ),
        ],
        transaction: transaction,
      );
    }
    return ride;
  }

  static Future<Ride> rideById(
    Session session,
    int rideId, {
    Transaction? transaction,
  }) async {
    final ride = await Ride.db.findById(
      session,
      rideId,
      transaction: transaction,
    );
    if (ride == null) throw notFound('Ride not found');
    return ride;
  }

  static Future<Crew> crewOf(
    Session session,
    Ride ride, {
    Transaction? transaction,
  }) async {
    final crew = await Crew.db.findById(
      session,
      ride.crewId,
      transaction: transaction,
    );
    if (crew == null) throw notFound('Crew not found');
    return crew;
  }

  static Future<RideMember?> memberRow(
    Session session,
    int rideId,
    int riderId, {
    Transaction? transaction,
  }) => RideMember.db.findFirstRow(
    session,
    where: (t) => t.rideId.equals(rideId) & t.riderId.equals(riderId),
    transaction: transaction,
  );

  /// Departure instant (UTC) of a ride on [rideDate] (an IST calendar
  /// day) leaving at [departMinutes] after IST midnight.
  static DateTime departureUtc(DateTime rideDate, int departMinutes) =>
      Rules.dateOnly(rideDate)
          .add(Duration(minutes: departMinutes))
          .subtract(const Duration(hours: 5, minutes: 30));

  /// Reliability penalty for cancelling: −5 when under 2 hours before
  /// departure (or later), −1 otherwise.
  static int cancelPenalty(
    DateTime rideDate,
    int departMinutes, {
    DateTime? now,
  }) {
    final dep = departureUtc(rideDate, departMinutes);
    final n = now ?? DateTime.now().toUtc();
    return dep.difference(n) < const Duration(hours: 2)
        ? Rules.reliabilityLateCancel
        : Rules.reliabilityEarlyCancel;
  }

  static Future<Rider> adjustReliability(
    Session session,
    int riderId,
    int delta, {
    Transaction? transaction,
  }) async {
    final r = await Rider.db.findById(
      session,
      riderId,
      transaction: transaction,
    );
    if (r == null) throw notFound('Rider not found');
    return Rider.db.updateRow(
      session,
      r.copyWith(reliability: Rules.clampReliability(r.reliability + delta)),
      transaction: transaction,
    );
  }

  static Future<Crew> resetCrewStreak(
    Session session,
    int crewId, {
    Transaction? transaction,
  }) async {
    final crew = await Crew.db.findById(
      session,
      crewId,
      transaction: transaction,
    );
    if (crew == null) throw notFound('Crew not found');
    if (crew.streak == 0) return crew;
    return Crew.db.updateRow(
      session,
      crew.copyWith(streak: 0),
      transaction: transaction,
    );
  }

  /// Ride ids the rider actually took part in: as driver of the crew, or
  /// as a checked-in member.
  static Future<List<Ride>> participatedRides(
    Session session,
    int riderId, {
    RideStatus? status,
    DateTime? from,
    Transaction? transaction,
  }) async {
    final checked = await RideMember.db.find(
      session,
      where: (t) =>
          t.riderId.equals(riderId) & t.status.equals(MemberStatus.checkedIn),
      transaction: transaction,
    );
    final rideIds = checked.map((m) => m.rideId).toSet();
    final drivenCrews = await Crew.db.find(
      session,
      where: (t) => t.driverId.equals(riderId),
      transaction: transaction,
    );
    final crewIds = drivenCrews.map((c) => c.id!).toSet();
    if (rideIds.isEmpty && crewIds.isEmpty) return [];
    return Ride.db.find(
      session,
      where: (t) {
        Expression e =
            t.id.inSet(rideIds.isEmpty ? {-1} : rideIds) |
            t.crewId.inSet(crewIds.isEmpty ? {-1} : crewIds);
        if (status != null) e = e & t.status.equals(status);
        if (from != null) e = e & (t.date >= Rules.dateOnly(from));
        return e;
      },
      orderBy: (t) => t.date.desc(),
      transaction: transaction,
    );
  }

  // ---------------------------------------------------------------------
  // Completion
  // ---------------------------------------------------------------------

  static Future<List<RideSummary>> complete(
    Session session, {
    required int rideId,
    required int driverId,
    required double tollCost,
    required double detourKm,
  }) {
    if (tollCost < 0 || detourKm < 0) {
      throw notAllowed('Toll and detour cannot be negative');
    }
    return session.db.transaction((tx) async {
      var ride = await rideById(session, rideId, transaction: tx);
      var crew = await crewOf(session, ride, transaction: tx);
      if (crew.driverId != driverId) {
        throw notAllowed('Only the driver can complete the ride');
      }
      if (ride.status == RideStatus.completed) {
        throw notAllowed('Ride already completed');
      }
      if (ride.status == RideStatus.cancelled) {
        throw notAllowed('Ride was cancelled');
      }
      final plan = await planOf(session, crew, transaction: tx);
      final driver = await Rider.db.findById(
        session,
        driverId,
        transaction: tx,
      );
      if (driver == null) throw notFound('Driver not found');

      final members = await RideMember.db.find(
        session,
        where: (t) => t.rideId.equals(rideId),
        transaction: tx,
      );
      final checkedIn = members
          .where((m) => m.status == MemberStatus.checkedIn)
          .toList();
      if (checkedIn.isEmpty) throw notAllowed('No riders checked in');
      final n = checkedIn.length;

      final distance = ride.distanceKm;
      final split = Rules.split(
        distanceKm: distance,
        detourKm: detourKm,
        mileageKmpl: Rules.mileageFor(plan.vehicle.name, driver.mileageKmpl),
        tollCost: tollCost,
        riders: n,
        petrol: ride.petrolPrice,
      );
      final day = Rules.dateOnly(ride.date);

      // Mark the ride completed first, so badge counts include it.
      ride = await Ride.db.updateRow(
        session,
        ride.copyWith(
          status: RideStatus.completed,
          totalCost: split.total,
          perHead: split.perHead,
          tollCost: tollCost,
          detourKm: detourKm,
          completedAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );

      // No-shows: anyone still pending or confirmed.
      var anyNoShow = false;
      for (final m in members) {
        if (m.status == MemberStatus.pending ||
            m.status == MemberStatus.confirmed) {
          anyNoShow = true;
          await RideMember.db.updateRow(
            session,
            m.copyWith(status: MemberStatus.noShow),
            transaction: tx,
          );
          await adjustReliability(
            session,
            m.riderId,
            Rules.reliabilityNoShow,
            transaction: tx,
          );
        }
      }

      // Crew streak.
      final everyone =
          members.isNotEmpty &&
          members.every((m) => m.status == MemberStatus.checkedIn) &&
          crew.memberIds.every(
            (id) => checkedIn.any((m) => m.riderId == id),
          );
      if (anyNoShow) {
        crew = await Crew.db.updateRow(
          session,
          crew.copyWith(streak: 0),
          transaction: tx,
        );
      } else if (everyone &&
          (crew.lastCompletedDate == null ||
              Rules.dateOnly(crew.lastCompletedDate!) != day)) {
        final s = crew.streak + 1;
        crew = await Crew.db.updateRow(
          session,
          crew.copyWith(
            streak: s,
            bestStreak: math.max(s, crew.bestStreak),
            lastCompletedDate: day,
          ),
          transaction: tx,
        );
      }

      final co2 = Rules.co2Saved(distance);
      final solo = Rules.soloCost(distance);
      final riderSaved = math.max(0.0, round2(solo - split.perHead));
      final driverRecovered = round2(split.perHead * n);

      final summaries = <RideSummary>[];

      // Driver first.
      final d = await _creditParticipant(
        session,
        riderId: driverId,
        day: day,
        distance: distance,
        moneySaved: driverRecovered,
        co2: co2,
        basePoints: [
          (Rules.ridePoints, 'ride'),
          (Rules.driverPerRiderPoints * n, 'driverBonus'),
        ],
        departMinutes: plan.departMinutes,
        transaction: tx,
      );
      summaries.add(
        RideSummary(
          riderId: driverId,
          ride: ride,
          myShare: 0,
          pointsEarned: d.points,
          newStreak: d.streak,
          crewStreak: crew.streak,
          moneySaved: driverRecovered,
          co2SavedKg: co2,
          newBadges: d.badges,
          split: null,
        ),
      );

      for (final m in checkedIn) {
        final s = await Split.db.insertRow(
          session,
          Split(
            rideId: ride.id!,
            payerId: m.riderId,
            payeeId: driverId,
            amount: split.perHead,
            status: SplitStatus.unpaid,
            upiLink: Rules.upiLink(
              vpa: (driver.upiVpa == null || driver.upiVpa!.isEmpty)
                  ? 'poolup@upi'
                  : driver.upiVpa!,
              name: driver.name,
              amount: split.perHead,
              date: day,
            ),
          ),
          transaction: tx,
        );
        final r = await _creditParticipant(
          session,
          riderId: m.riderId,
          day: day,
          distance: distance,
          moneySaved: riderSaved,
          co2: co2,
          basePoints: [
            (Rules.ridePoints, 'ride'),
            (Rules.onTimeCheckInPoints, 'checkin'),
          ],
          departMinutes: plan.departMinutes,
          transaction: tx,
        );
        summaries.add(
          RideSummary(
            riderId: m.riderId,
            ride: ride,
            myShare: split.perHead,
            pointsEarned: r.points,
            newStreak: r.streak,
            crewStreak: crew.streak,
            moneySaved: riderSaved,
            co2SavedKg: co2,
            newBadges: r.badges,
            split: s,
          ),
        );
      }
      return summaries;
    });
  }

  /// Stats, streak, reliability, points and badges for one participant.
  static Future<({int points, int streak, List<Badge> badges})>
  _creditParticipant(
    Session session, {
    required int riderId,
    required DateTime day,
    required double distance,
    required double moneySaved,
    required double co2,
    required List<(int, String)> basePoints,
    required int departMinutes,
    required Transaction transaction,
  }) async {
    final tx = transaction;
    final rider = await Rider.db.findById(session, riderId, transaction: tx);
    if (rider == null) throw notFound('Rider $riderId not found');

    final st = Rules.nextStreak(
      current: rider.currentStreak,
      freezes: rider.streakFreezes,
      lastRide: rider.lastRideDate,
      today: day,
    );
    final rides = rider.ridesCompleted + 1;
    final updated = await Rider.db.updateRow(
      session,
      rider.copyWith(
        currentStreak: st.streak,
        bestStreak: math.max(rider.bestStreak, st.streak),
        streakFreezes: st.freezes,
        lastRideDate: day,
        moneySaved: round2(rider.moneySaved + moneySaved),
        co2SavedKg: round2(rider.co2SavedKg + co2),
        kmPooled: round2(rider.kmPooled + distance),
        ridesCompleted: rides,
        reliability: Rules.clampReliability(
          rider.reliability + Rules.reliabilityComplete,
        ),
      ),
      transaction: tx,
    );

    var points = 0;
    for (final (delta, reason) in basePoints) {
      if (delta == 0) continue;
      await RewardsEngine.award(
        session,
        riderId,
        delta,
        reason,
        transaction: tx,
      );
      points += delta;
    }
    if (st.streak != rider.currentStreak) {
      final bonus = Rules.milestoneBonus(st.streak);
      if (bonus > 0) {
        await RewardsEngine.award(
          session,
          riderId,
          bonus,
          'streakBonus',
          transaction: tx,
        );
        points += bonus;
      }
    }

    final badges = <Badge>[];
    Future<void> grant(String code) async {
      final b = await RewardsEngine.grantBadge(
        session,
        riderId,
        code,
        transaction: tx,
      );
      if (b != null) badges.add(b);
    }

    if (rides == 1) await grant('FIRST_POOL');
    if (st.streak >= 7) await grant('STREAK_7');
    if (st.streak >= 30) await grant('STREAK_30');
    if (updated.co2SavedKg >= 100) await grant('CO2_100');
    if (departMinutes < 480 && rides >= 5) {
      final early = await _earlyRides(session, riderId, transaction: tx);
      if (early >= 5) await grant('EARLY_BIRD');
    }
    return (points: points, streak: st.streak, badges: badges);
  }

  static Future<int> _earlyRides(
    Session session,
    int riderId, {
    Transaction? transaction,
  }) async {
    final rides = await participatedRides(
      session,
      riderId,
      status: RideStatus.completed,
      transaction: transaction,
    );
    if (rides.isEmpty) return 0;
    final crewIds = rides.map((r) => r.crewId).toSet();
    final crews = await Crew.db.find(
      session,
      where: (t) => t.id.inSet(crewIds),
      transaction: transaction,
    );
    final planIds = crews.map((c) => c.planId).toSet();
    final plans = await CommutePlan.db.find(
      session,
      where: (t) => t.id.inSet(planIds),
      transaction: transaction,
    );
    final departByPlan = {for (final p in plans) p.id!: p.departMinutes};
    final departByCrew = {
      for (final c in crews) c.id!: departByPlan[c.planId] ?? 24 * 60,
    };
    return rides.where((r) => (departByCrew[r.crewId] ?? 24 * 60) < 480).length;
  }

  // ---------------------------------------------------------------------
  // Cancellations and backups
  // ---------------------------------------------------------------------

  /// A seeking plan for [riderId] on the crew's route. Never saved.
  static CommutePlan tempSeekingPlan(CommutePlan crewPlan, int riderId) =>
      crewPlan.copyWith(
        id: null,
        riderId: riderId,
        role: PlanRole.seeking,
        seats: 1,
        active: true,
      );

  static Future<List<MatchResult>> backupsFor(
    Session session, {
    required int riderId,
    required Crew crew,
    required CommutePlan crewPlan,
  }) async {
    final seeking = await CommutePlan.db.findFirstRow(
      session,
      where: (t) =>
          t.riderId.equals(riderId) &
          t.role.equals(PlanRole.seeking) &
          t.active.equals(true),
      orderBy: (t) => t.id.desc(),
    );
    final plan = seeking ?? tempSeekingPlan(crewPlan, riderId);
    return Matching.findMatches(
      session,
      plan,
      limit: 3,
      excludeRiderIds: {crew.driverId},
    );
  }

  /// "I'm in for tomorrow" (or not), from the app or the voice agent.
  static Future<RideMember> confirmTomorrow(
    Session session,
    int riderId,
    bool coming,
    String via,
  ) async {
    final crew = await activeCrewFor(session, riderId);
    if (crew == null) throw notAllowed('You are not in a crew');
    final tomorrow = Rules.todayIst().add(const Duration(days: 1));

    return session.db.transaction((tx) async {
      final ride = await ensureRide(
        session,
        crew,
        tomorrow,
        transaction: tx,
      );

      if (crew.driverId == riderId) {
        // The driver has no member row: "not coming" cancels the ride.
        if (!coming && ride.status != RideStatus.cancelled) {
          await Ride.db.updateRow(
            session,
            ride.copyWith(status: RideStatus.cancelled),
            transaction: tx,
          );
          await adjustReliability(
            session,
            riderId,
            Rules.reliabilityEarlyCancel,
            transaction: tx,
          );
        }
        return RideMember(
          rideId: ride.id!,
          riderId: riderId,
          status: coming ? MemberStatus.confirmed : MemberStatus.cancelled,
          confirmedVia: via,
        );
      }

      var member = await memberRow(
        session,
        ride.id!,
        riderId,
        transaction: tx,
      );
      member ??= await RideMember.db.insertRow(
        session,
        RideMember(
          rideId: ride.id!,
          riderId: riderId,
          status: MemberStatus.pending,
        ),
        transaction: tx,
      );
      if (member.status == MemberStatus.checkedIn ||
          member.status == MemberStatus.noShow) {
        return member;
      }
      final wasCancelled = member.status == MemberStatus.cancelled;
      member = await RideMember.db.updateRow(
        session,
        member.copyWith(
          status: coming ? MemberStatus.confirmed : MemberStatus.cancelled,
          confirmedVia: via,
        ),
        transaction: tx,
      );
      if (!coming && !wasCancelled) {
        await adjustReliability(
          session,
          riderId,
          Rules.reliabilityEarlyCancel,
          transaction: tx,
        );
      }
      return member;
    });
  }
}
