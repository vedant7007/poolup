import 'package:serverpod/serverpod.dart';

import '../core/errors.dart';
import '../core/matching.dart';
import '../core/plan_rules.dart';
import '../core/schedule_rules.dart';
import '../generated/protocol.dart';

/// Scheduled pooling: one-time future trips ("Sat 6 PM, Kompally to the
/// airport") as a rider seeking a seat or a driver offering seats.
class ScheduleEndpoint extends Endpoint {
  /// Saves a one-time trip. The server forces the plan type and checks
  /// the date is today (IST) or up to 30 days ahead.
  Future<CommutePlan> saveTrip(Session session, CommutePlan plan) async {
    final rider = await Rider.db.findById(session, plan.riderId);
    if (rider == null) throw notFound('Rider not found');
    final problem = ScheduleRules.dateProblem(
      plan.oneTimeDate,
      DateTime.now().toUtc(),
    );
    if (problem != null) throw invalid(problem);
    final date = ScheduleRules.dateOf(plan.oneTimeDate!);
    final clean = PlanRules.normalize(
      plan.copyWith(type: PlanType.oneTime, oneTimeDate: date, days: []),
    );
    if (plan.id == null) return CommutePlan.db.insertRow(session, clean);
    final existing = await CommutePlan.db.findById(session, plan.id!);
    if (existing == null) throw notFound('Trip not found');
    if (existing.riderId != plan.riderId) {
      throw notAllowed('You can only edit your own trips');
    }
    return CommutePlan.db.updateRow(session, clean);
  }

  /// The rider's upcoming trips, soonest first, with their seat requests.
  Future<List<ScheduledTrip>> upcoming(Session session, int riderId) async {
    final now = DateTime.now().toUtc();
    final plans =
        (await CommutePlan.db.find(
            session,
            where: (t) =>
                t.riderId.equals(riderId) &
                t.active.equals(true) &
                t.type.equals(PlanType.oneTime),
          )).where((p) => ScheduleRules.isUpcoming(p, now)).toList()
          ..sort((a, b) {
            final d = a.oneTimeDate!.compareTo(b.oneTimeDate!);
            return d != 0 ? d : a.departMinutes.compareTo(b.departMinutes);
          });
    if (plans.isEmpty) return [];
    final ids = plans.map((p) => p.id!).toSet();
    final requests = await TripRequest.db.find(
      session,
      where: (t) =>
          (t.ownerPlanId.inSet(ids) | t.requesterPlanId.inSet(ids)) &
          t.status.notEquals(ScheduleRules.cancelled),
      orderBy: (t) => t.createdAt,
    );
    final named = await _withNames(session, requests);
    return [
      for (final p in plans)
        ScheduledTrip(
          plan: p,
          requests: named
              .where((r) => r.ownerPlanId == p.id || r.requesterPlanId == p.id)
              .toList(),
          seatsTaken: await _acceptedOn(session, p),
        ),
    ];
  }

  /// Matching trips on the same date: 3 km pickup and drop, overlapping
  /// time windows, safety filters, and only drivers with a free seat.
  Future<List<MatchResult>> matches(Session session, int planId) async {
    final plan = await CommutePlan.db.findById(session, planId);
    if (plan == null || !plan.active || plan.type != PlanType.oneTime) {
      throw notFound('Trip not found');
    }
    final found = await Matching.findMatches(session, plan);
    final out = <MatchResult>[];
    for (final m in found) {
      if (!ScheduleRules.canPair(plan, m.plan)) continue;
      final offering = ScheduleRules.offeringOf(plan, m.plan);
      final taken = await _acceptedOn(session, offering);
      if (ScheduleRules.seatsLeft(offering, taken) == 0) continue;
      out.add(m);
    }
    return out;
  }

  /// Asks to pair [myPlanId] with [theirPlanId] (either role).
  Future<TripRequest> requestSeat(
    Session session,
    int riderId,
    int myPlanId,
    int theirPlanId,
  ) async {
    final mine = await CommutePlan.db.findById(session, myPlanId);
    final theirs = await CommutePlan.db.findById(session, theirPlanId);
    if (mine == null || mine.riderId != riderId || !mine.active) {
      throw notFound('Trip not found');
    }
    if (theirs == null || !theirs.active) {
      throw notFound('That trip is no longer available');
    }
    final now = DateTime.now().toUtc();
    if (!ScheduleRules.isUpcoming(mine, now) ||
        !ScheduleRules.isUpcoming(theirs, now) ||
        !ScheduleRules.canPair(mine, theirs)) {
      throw notAllowed('These trips are not on the same day');
    }
    final dup = await TripRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.requesterPlanId.equals(myPlanId) &
          t.ownerPlanId.equals(theirPlanId) &
          t.status.inSet({ScheduleRules.pending, ScheduleRules.accepted}),
    );
    if (dup != null) return (await _withNames(session, [dup])).first;
    final offering = ScheduleRules.offeringOf(mine, theirs);
    if (ScheduleRules.seatsLeft(
          offering,
          await _acceptedOn(session, offering),
        ) ==
        0) {
      throw notAllowed('No seats left on this trip');
    }
    final row = await TripRequest.db.insertRow(
      session,
      TripRequest(
        requesterId: riderId,
        requesterPlanId: myPlanId,
        ownerId: theirs.riderId,
        ownerPlanId: theirPlanId,
        status: ScheduleRules.pending,
        createdAt: now,
      ),
    );
    return (await _withNames(session, [row])).first;
  }

  /// The owner of the requested trip accepts or declines.
  Future<TripRequest> respond(
    Session session,
    int riderId,
    int requestId,
    bool accept,
  ) async {
    final req = await TripRequest.db.findById(session, requestId);
    if (req == null) throw notFound('Request not found');
    if (req.ownerId != riderId) {
      throw notAllowed('Only the trip owner can answer');
    }
    if (req.status != ScheduleRules.pending) {
      throw notAllowed('Request already answered');
    }
    if (accept) {
      final a = await CommutePlan.db.findById(session, req.ownerPlanId);
      final b = await CommutePlan.db.findById(session, req.requesterPlanId);
      if (a == null || b == null || !a.active || !b.active) {
        throw notAllowed('One of the trips was cancelled');
      }
      final offering = ScheduleRules.offeringOf(a, b);
      if (ScheduleRules.seatsLeft(
            offering,
            await _acceptedOn(session, offering),
          ) ==
          0) {
        throw notAllowed('No seats left on this trip');
      }
    }
    final row = await TripRequest.db.updateRow(
      session,
      req.copyWith(
        status: accept ? ScheduleRules.accepted : ScheduleRules.declined,
      ),
    );
    return (await _withNames(session, [row])).first;
  }

  /// Cancels the rider's trip and every open request on it.
  Future<bool> cancelTrip(Session session, int riderId, int planId) async {
    final plan = await CommutePlan.db.findById(session, planId);
    if (plan == null || plan.riderId != riderId) return false;
    await CommutePlan.db.updateRow(session, plan.copyWith(active: false));
    final open = await TripRequest.db.find(
      session,
      where: (t) =>
          (t.ownerPlanId.equals(planId) | t.requesterPlanId.equals(planId)) &
          t.status.inSet({ScheduleRules.pending, ScheduleRules.accepted}),
    );
    for (final r in open) {
      await TripRequest.db.updateRow(
        session,
        r.copyWith(status: ScheduleRules.cancelled),
      );
    }
    return true;
  }

  /// Accepted requests on [plan]. For an offering plan that is seats
  /// taken; a seeker's plan (1 seat) is full once one request is accepted.
  static Future<int> _acceptedOn(Session session, CommutePlan plan) =>
      TripRequest.db.count(
        session,
        where: (t) =>
            (t.ownerPlanId.equals(plan.id!) |
                t.requesterPlanId.equals(plan.id!)) &
            t.status.equals(ScheduleRules.accepted),
      );

  static Future<List<TripRequest>> _withNames(
    Session session,
    List<TripRequest> list,
  ) async {
    if (list.isEmpty) return list;
    final ids = {
      for (final r in list) ...[r.requesterId, r.ownerId],
    };
    final names = {
      for (final r in await Rider.db.find(
        session,
        where: (t) => t.id.inSet(ids),
      ))
        r.id!: r.name,
    };
    return [
      for (final r in list)
        r.copyWith(
          requesterName: names[r.requesterId],
          ownerName: names[r.ownerId],
        ),
    ];
  }
}
