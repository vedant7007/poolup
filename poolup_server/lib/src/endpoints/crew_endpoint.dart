import 'package:serverpod/serverpod.dart';

import '../core/identity.dart';
import '../core/rewards_engine.dart';
import '../core/rules.dart';
import '../generated/protocol.dart';
import '../core/errors.dart';

/// A crew is one driver's offering plan plus the riders who joined it.
class CrewEndpoint extends Endpoint {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const rejected = 'rejected';

  /// Creates the crew for the driver's offering plan, or returns the
  /// active crew that already exists for that plan.
  Future<Crew> createCrew(
    Session session,
    int driverId,
    int planId,
    String? name,
  ) async {
    final plan = await CommutePlan.db.findById(session, planId);
    if (plan == null || !plan.active) throw notFound('Plan not found');
    if (plan.riderId != driverId) {
      throw notAllowed('Only the plan owner can start a crew');
    }
    if (plan.role != PlanRole.offering) {
      throw notAllowed('Only an offering plan can start a crew');
    }
    final existing = await Crew.db.findFirstRow(
      session,
      where: (t) => t.planId.equals(planId) & t.active.equals(true),
    );
    if (existing != null) return existing;

    final trimmed = name?.trim() ?? '';
    return Crew.db.insertRow(
      session,
      Crew(
        name: trimmed.isNotEmpty
            ? trimmed
            : Identity.crewName(
                plan.pickupLabel,
                plan.dropLabel,
                plan.departMinutes,
              ),
        driverId: driverId,
        planId: planId,
        memberIds: [],
        streak: 0,
        bestStreak: 0,
        active: true,
      ),
    );
  }

  Future<JoinRequest> requestJoin(
    Session session,
    int crewId,
    int riderId,
    int planId,
  ) async {
    final crew = await _activeCrew(session, crewId);
    if (crew.driverId == riderId) throw notAllowed('You drive this crew');
    if (crew.memberIds.contains(riderId)) {
      throw notAllowed('You are already in this crew');
    }
    final rider = await Rider.db.findById(session, riderId);
    if (rider == null) throw notFound('Rider not found');
    final plan = await CommutePlan.db.findById(session, planId);
    if (plan == null || plan.riderId != riderId) {
      throw notFound('Plan not found');
    }
    final dup = await JoinRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.crewId.equals(crewId) &
          t.riderId.equals(riderId) &
          t.status.equals(pending),
    );
    if (dup != null) throw notAllowed('You already asked to join this crew');
    if (crew.memberIds.length >= await _seats(session, crew)) {
      throw notAllowed('This crew is full');
    }
    return JoinRequest.db.insertRow(
      session,
      JoinRequest(
        crewId: crewId,
        riderId: riderId,
        planId: planId,
        status: pending,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Pending requests for every active crew the rider drives.
  Future<List<JoinRequest>> pendingRequests(
    Session session,
    int driverId,
  ) async {
    final crews = await Crew.db.find(
      session,
      where: (t) => t.driverId.equals(driverId) & t.active.equals(true),
    );
    if (crews.isEmpty) return [];
    final ids = crews.map((c) => c.id!).toSet();
    return JoinRequest.db.find(
      session,
      where: (t) => t.crewId.inSet(ids) & t.status.equals(pending),
      orderBy: (t) => t.createdAt,
    );
  }

  Future<JoinRequest> respond(
    Session session,
    int requestId,
    bool accept,
  ) async {
    return session.db.transaction((tx) async {
      final req = await JoinRequest.db.findById(
        session,
        requestId,
        transaction: tx,
      );
      if (req == null) throw notFound('Request not found');
      if (req.status != pending) throw notAllowed('Request already answered');
      if (!accept) {
        return JoinRequest.db.updateRow(
          session,
          req.copyWith(status: rejected),
          transaction: tx,
        );
      }
      final crew = await Crew.db.findById(
        session,
        req.crewId,
        transaction: tx,
      );
      if (crew == null || !crew.active) throw notAllowed('Crew is closed');
      if (!crew.memberIds.contains(req.riderId)) {
        final seats = await _seats(session, crew, tx);
        if (crew.memberIds.length >= seats) {
          throw notAllowed('This crew is full');
        }
        final wasEmpty = crew.memberIds.isEmpty;
        await Crew.db.updateRow(
          session,
          crew.copyWith(memberIds: [...crew.memberIds, req.riderId]),
          transaction: tx,
        );
        if (wasEmpty) {
          await RewardsEngine.grantBadge(
            session,
            crew.driverId,
            'CREW_CAPTAIN',
            transaction: tx,
          );
        }
      }
      return JoinRequest.db.updateRow(
        session,
        req.copyWith(status: accepted),
        transaction: tx,
      );
    });
  }

  /// The rider's active crew, as driver first, else as member.
  Future<Crew?> myCrew(Session session, int riderId) async {
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
      orderBy: (t) => t.id,
    );
    for (final c in crews) {
      if (c.driverId == riderId) return c;
    }
    for (final c in crews) {
      if (c.memberIds.contains(riderId)) return c;
    }
    return null;
  }

  /// Driver first, then members, with phones masked.
  Future<List<Rider>> crewMembers(Session session, int crewId) async {
    final crew = await Crew.db.findById(session, crewId);
    if (crew == null) throw notFound('Crew not found');
    final ids = [crew.driverId, ...crew.memberIds];
    final riders = {
      for (final r in await Rider.db.find(
        session,
        where: (t) => t.id.inSet(ids.toSet()),
      ))
        r.id!: r,
    };
    return [
      for (final id in ids)
        if (riders[id] != null)
          riders[id]!.copyWith(phone: Rules.maskPhone(riders[id]!.phone)),
    ];
  }

  /// A member leaves; if the driver leaves, the crew closes.
  Future<bool> leaveCrew(Session session, int crewId, int riderId) async {
    final crew = await Crew.db.findById(session, crewId);
    if (crew == null || !crew.active) return false;
    if (crew.driverId == riderId) {
      await Crew.db.updateRow(session, crew.copyWith(active: false));
      return true;
    }
    if (!crew.memberIds.contains(riderId)) return false;
    await Crew.db.updateRow(
      session,
      crew.copyWith(
        memberIds: crew.memberIds.where((id) => id != riderId).toList(),
      ),
    );
    return true;
  }

  Future<Crew> getCrew(Session session, int crewId) async {
    final crew = await Crew.db.findById(session, crewId);
    if (crew == null) throw notFound('Crew not found');
    return crew;
  }

  static Future<Crew> _activeCrew(Session session, int crewId) async {
    final crew = await Crew.db.findById(session, crewId);
    if (crew == null || !crew.active) throw notFound('Crew not found');
    return crew;
  }

  static Future<int> _seats(
    Session session,
    Crew crew, [
    Transaction? tx,
  ]) async {
    final plan = await CommutePlan.db.findById(
      session,
      crew.planId,
      transaction: tx,
    );
    return plan?.seats ?? 1;
  }
}
