import 'package:serverpod/serverpod.dart';

import '../core/matching.dart';
import '../core/plan_rules.dart';
import '../generated/protocol.dart';
import '../core/errors.dart';

/// Commute plans (offer or seek a seat) and matching.
class PlanEndpoint extends Endpoint {
  /// Inserts a new plan, or updates it when [plan.id] is set and owned by
  /// the same rider. The server computes distanceKm.
  Future<CommutePlan> savePlan(Session session, CommutePlan plan) async {
    final rider = await Rider.db.findById(session, plan.riderId);
    if (rider == null) throw notFound('Rider not found');
    final clean = PlanRules.normalize(plan);
    if (plan.id == null) {
      return CommutePlan.db.insertRow(session, clean);
    }
    final existing = await CommutePlan.db.findById(session, plan.id!);
    if (existing == null) throw notFound('Plan not found');
    if (existing.riderId != plan.riderId) {
      throw notAllowed('You can only edit your own plans');
    }
    return CommutePlan.db.updateRow(session, clean);
  }

  /// The rider's active plans.
  Future<List<CommutePlan>> myPlans(Session session, int riderId) =>
      CommutePlan.db.find(
        session,
        where: (t) => t.riderId.equals(riderId) & t.active.equals(true),
        orderBy: (t) => t.id,
      );

  /// Soft delete: the plan stops matching but history keeps it.
  Future<bool> deletePlan(Session session, int planId) async {
    final plan = await CommutePlan.db.findById(session, planId);
    if (plan == null) return false;
    await CommutePlan.db.updateRow(session, plan.copyWith(active: false));
    return true;
  }

  /// Best matches first, at most 20.
  Future<List<MatchResult>> findMatches(Session session, int planId) async {
    final plan = await CommutePlan.db.findById(session, planId);
    if (plan == null || !plan.active) {
      throw notFound('Plan not found');
    }
    return Matching.findMatches(session, plan);
  }
}
