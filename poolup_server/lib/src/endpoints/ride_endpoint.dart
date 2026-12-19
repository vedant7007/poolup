import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../core/geo.dart';
import '../core/quests.dart';
import '../core/ride_engine.dart';
import '../core/rules.dart';
import '../generated/protocol.dart';

/// Daily rides, check-in, completion and the home dashboard.
/// See docs/API_CONTRACT.md, RideEndpoint.
class RideEndpoint extends Endpoint {
  /// Home screen in one call.
  Future<Dashboard> dashboard(Session session, int riderId) async {
    final rider = await Rider.db.findById(session, riderId);
    if (rider == null) throw Exception('Rider not found');
    final crew = await RideEngine.activeCrewFor(session, riderId);
    final today = Rules.todayIst();

    Ride? todayRide;
    MemberStatus? myStatus;
    if (crew != null) {
      todayRide = await Ride.db.findFirstRow(
        session,
        where: (t) => t.crewId.equals(crew.id!) & t.date.equals(today),
      );
      if (todayRide != null && crew.driverId != riderId) {
        myStatus = (await RideEngine.memberRow(
          session,
          todayRide.id!,
          riderId,
        ))?.status;
      }
    }

    final nudges = await _nudges(session, rider, crew, today);
    final quests = await Quests.progressFor(session, riderId);

    return Dashboard(
      rider: rider,
      tier: Rules.tier(rider.lifetimePoints),
      nextTierAt: Rules.nextTierAt(rider.lifetimePoints),
      crew: crew,
      todayRide: todayRide,
      myMemberStatus: myStatus,
      nudges: nudges,
      weekQuests: quests,
    );
  }

  Future<List<Nudge>> _nudges(
    Session session,
    Rider rider,
    Crew? crew,
    DateTime today,
  ) async {
    final riderId = rider.id!;
    final nudges = <Nudge>[];

    if (crew == null) {
      nudges.add(
        Nudge(
          type: 'match',
          title: 'Find your crew',
          body:
              'Plan your commute and we will match you with people '
              'on your route.',
          action: '/plan/new',
        ),
      );
    } else {
      final next = rider.currentStreak + 1;
      if (rider.currentStreak > 0 &&
          (next == 7 || Rules.milestoneBonus(next) > 0)) {
        nudges.add(
          Nudge(
            type: 'streak',
            title: '1 ride to a $next-day streak 🔥',
            body: 'Ride with your crew next working day to hit $next days.',
            action: '/crew/${crew.id}',
          ),
        );
      }
      if (crew.driverId != riderId) {
        final tomorrow = today.add(const Duration(days: 1));
        final ride = await Ride.db.findFirstRow(
          session,
          where: (t) => t.crewId.equals(crew.id!) & t.date.equals(tomorrow),
        );
        final status = ride == null
            ? null
            : (await RideEngine.memberRow(session, ride.id!, riderId))?.status;
        if (status != MemberStatus.confirmed &&
            status != MemberStatus.checkedIn &&
            status != MemberStatus.cancelled) {
          nudges.add(
            Nudge(
              type: 'confirm',
              title: "Confirm tomorrow's ride",
              body: 'Let ${crew.name} know you are coming.',
              action: '/crew/${crew.id}',
            ),
          );
        }
      }
    }

    final saved = await _savedThisMonth(session, riderId, today);
    if (saved >= 1) {
      nudges.add(
        Nudge(
          type: 'savings',
          title: 'You saved ₹${saved.round()} this month',
          body: 'Pooling beats driving alone. Keep it going!',
          action: '/profile',
        ),
      );
    }

    final unpaid = await Split.db.find(
      session,
      where: (t) =>
          t.payerId.equals(riderId) & t.status.equals(SplitStatus.unpaid),
    );
    if (unpaid.isNotEmpty) {
      final owe = round2(unpaid.fold(0.0, (s, x) => s + x.amount));
      nudges.add(
        Nudge(
          type: 'quest',
          title: 'Settle ₹${owe.toStringAsFixed(owe % 1 == 0 ? 0 : 2)} you owe',
          body: 'Pay your driver by UPI to keep splits clean.',
          action: '/payments',
        ),
      );
    }
    return nudges;
  }

  Future<double> _savedThisMonth(
    Session session,
    int riderId,
    DateTime today,
  ) async {
    final rides = await RideEngine.participatedRides(
      session,
      riderId,
      status: RideStatus.completed,
      from: DateTime.utc(today.year, today.month, 1),
    );
    if (rides.isEmpty) return 0;
    final crews = {
      for (final c in await Crew.db.find(
        session,
        where: (t) => t.id.inSet(rides.map((r) => r.crewId).toSet()),
      ))
        c.id!: c,
    };
    var total = 0.0;
    for (final r in rides) {
      if (crews[r.crewId]?.driverId == riderId) {
        final n = await RideMember.db.count(
          session,
          where: (t) =>
              t.rideId.equals(r.id!) & t.status.equals(MemberStatus.checkedIn),
        );
        total += r.perHead * n;
      } else {
        total += math.max(0.0, Rules.soloCost(r.distanceKm) - r.perHead);
      }
    }
    return round2(total);
  }

  /// Finds or creates today's ride for the crew, with a new PIN.
  Future<Ride> todayRide(Session session, int crewId) async {
    final crew = await Crew.db.findById(session, crewId);
    if (crew == null) throw Exception('Crew not found');
    return session.db.transaction(
      (tx) => RideEngine.ensureRide(
        session,
        crew,
        Rules.todayIst(),
        transaction: tx,
      ),
    );
  }

  /// "I'm in for tomorrow" (or not), from the app or the voice agent.
  Future<RideMember> confirmTomorrow(
    Session session,
    int riderId,
    bool coming,
    String via,
  ) async {
    final crew = await RideEngine.activeCrewFor(session, riderId);
    if (crew == null) throw Exception('You are not in a crew');
    final tomorrow = Rules.todayIst().add(const Duration(days: 1));

    return session.db.transaction((tx) async {
      final ride = await RideEngine.ensureRide(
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
          await RideEngine.adjustReliability(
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

      var member = await RideEngine.memberRow(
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
        await RideEngine.adjustReliability(
          session,
          riderId,
          Rules.reliabilityEarlyCancel,
          transaction: tx,
        );
      }
      return member;
    });
  }

  /// Driver starts the ride.
  Future<Ride> startRide(Session session, int rideId, int driverId) async {
    final ride = await RideEngine.rideById(session, rideId);
    final crew = await RideEngine.crewOf(session, ride);
    if (crew.driverId != driverId) {
      throw Exception('Only the driver can start the ride');
    }
    if (ride.status != RideStatus.scheduled &&
        ride.status != RideStatus.inProgress) {
      throw Exception('Ride is ${ride.status.name}');
    }
    return Ride.db.updateRow(
      session,
      ride.copyWith(status: RideStatus.inProgress),
    );
  }

  /// Rider checks in with the driver's 4-digit PIN.
  Future<RideMember> checkIn(
    Session session,
    int rideId,
    int riderId,
    String pin,
  ) async {
    final ride = await RideEngine.rideById(session, rideId);
    if (ride.status == RideStatus.completed ||
        ride.status == RideStatus.cancelled) {
      throw Exception('Ride is ${ride.status.name}');
    }
    final member = await RideEngine.memberRow(session, rideId, riderId);
    if (member == null) throw Exception('You are not on this ride');
    if (pin.trim() != ride.pin) throw Exception('Wrong PIN');
    if (member.status == MemberStatus.checkedIn) return member;
    return RideMember.db.updateRow(
      session,
      member.copyWith(
        status: MemberStatus.checkedIn,
        checkedInAt: DateTime.now().toUtc(),
        confirmedVia: member.confirmedVia ?? 'app',
      ),
    );
  }

  /// Driver completes the ride: split, points, streaks, badges, impact.
  Future<List<RideSummary>> completeRide(
    Session session,
    int rideId,
    int driverId,
    double tollCost,
    double detourKm,
  ) => RideEngine.complete(
    session,
    rideId: rideId,
    driverId: driverId,
    tollCost: tollCost,
    detourKm: detourKm,
  );

  /// Cancel (rider or driver). Applies the penalty and returns backups.
  Future<List<MatchResult>> cancel(
    Session session,
    int rideId,
    int riderId,
  ) async {
    final ride = await RideEngine.rideById(session, rideId);
    if (ride.status == RideStatus.completed) {
      throw Exception('Ride already completed');
    }
    final crew = await RideEngine.crewOf(session, ride);
    final plan = await RideEngine.planOf(session, crew);
    final penalty = RideEngine.cancelPenalty(ride.date, plan.departMinutes);

    if (crew.driverId == riderId) {
      if (ride.status != RideStatus.cancelled) {
        await session.db.transaction((tx) async {
          await Ride.db.updateRow(
            session,
            ride.copyWith(status: RideStatus.cancelled),
            transaction: tx,
          );
          await RideEngine.adjustReliability(
            session,
            riderId,
            penalty,
            transaction: tx,
          );
          await RideEngine.resetCrewStreak(session, crew.id!, transaction: tx);
        });
      }
      return RideEngine.backupsFor(
        session,
        riderId: riderId,
        crew: crew,
        crewPlan: plan,
      );
    }

    final member = await RideEngine.memberRow(session, rideId, riderId);
    if (member == null) throw Exception('You are not on this ride');
    if (member.status == MemberStatus.checkedIn) {
      throw Exception('You already checked in');
    }
    if (member.status != MemberStatus.cancelled) {
      await session.db.transaction((tx) async {
        await RideMember.db.updateRow(
          session,
          member.copyWith(status: MemberStatus.cancelled),
          transaction: tx,
        );
        await RideEngine.adjustReliability(
          session,
          riderId,
          penalty,
          transaction: tx,
        );
        await RideEngine.resetCrewStreak(session, crew.id!, transaction: tx);
      });
    }
    return RideEngine.backupsFor(
      session,
      riderId: riderId,
      crew: crew,
      crewPlan: plan,
    );
  }

  /// Driver marks a member as a no-show.
  Future<RideMember> markNoShow(
    Session session,
    int rideId,
    int riderId,
    int driverId,
  ) async {
    final ride = await RideEngine.rideById(session, rideId);
    final crew = await RideEngine.crewOf(session, ride);
    if (crew.driverId != driverId) {
      throw Exception('Only the driver can mark a no-show');
    }
    final member = await RideEngine.memberRow(session, rideId, riderId);
    if (member == null) throw Exception('Rider is not on this ride');
    if (member.status == MemberStatus.noShow) return member;
    return session.db.transaction((tx) async {
      final updated = await RideMember.db.updateRow(
        session,
        member.copyWith(status: MemberStatus.noShow),
        transaction: tx,
      );
      await RideEngine.adjustReliability(
        session,
        riderId,
        Rules.reliabilityNoShow,
        transaction: tx,
      );
      await RideEngine.resetCrewStreak(session, crew.id!, transaction: tx);
      return updated;
    });
  }

  /// Rides of every crew the rider drives or belongs to, newest first.
  Future<List<Ride>> history(Session session, int riderId) async {
    final crews = await RideEngine.crewsOf(session, riderId);
    final crewIds = crews.map((c) => c.id!).toSet();
    final memberRows = await RideMember.db.find(
      session,
      where: (t) => t.riderId.equals(riderId),
    );
    final rideIds = memberRows.map((m) => m.rideId).toSet();
    if (crewIds.isEmpty && rideIds.isEmpty) return [];
    return Ride.db.find(
      session,
      where: (t) =>
          t.crewId.inSet(crewIds.isEmpty ? {-1} : crewIds) |
          t.id.inSet(rideIds.isEmpty ? {-1} : rideIds),
      orderBy: (t) => t.date.desc(),
      limit: 50,
    );
  }

  /// Members of a ride with their live status.
  Future<List<RideMember>> members(Session session, int rideId) =>
      RideMember.db.find(
        session,
        where: (t) => t.rideId.equals(rideId),
        orderBy: (t) => t.id,
      );
}
