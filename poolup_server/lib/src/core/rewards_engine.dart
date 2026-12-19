import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';

/// Shared helpers for points and badges. Always call these instead of
/// editing Rider.points by hand, so the ledger stays correct.
class RewardsEngine {
  /// Adds [delta] points to the rider and writes a ledger row.
  /// Positive deltas also count toward lifetimePoints (tiers).
  static Future<Rider> award(
    Session session,
    int riderId,
    int delta,
    String reason, {
    Transaction? transaction,
  }) async {
    final rider = await Rider.db.findById(
      session,
      riderId,
      transaction: transaction,
    );
    if (rider == null) throw notFound('Rider $riderId not found');
    final updated = await Rider.db.updateRow(
      session,
      rider.copyWith(
        points: rider.points + delta,
        lifetimePoints: rider.lifetimePoints + (delta > 0 ? delta : 0),
      ),
      transaction: transaction,
    );
    await PointsEntry.db.insertRow(
      session,
      PointsEntry(
        riderId: riderId,
        delta: delta,
        reason: reason,
        createdAt: DateTime.now().toUtc(),
      ),
      transaction: transaction,
    );
    return updated;
  }

  /// Gives a badge once. Returns the Badge if it is new, otherwise null.
  static Future<Badge?> grantBadge(
    Session session,
    int riderId,
    String code, {
    Transaction? transaction,
  }) async {
    final existing = await RiderBadge.db.findFirstRow(
      session,
      where: (t) => t.riderId.equals(riderId) & t.badgeCode.equals(code),
      transaction: transaction,
    );
    if (existing != null) return null;
    final badge = await Badge.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code),
      transaction: transaction,
    );
    if (badge == null) return null;
    await RiderBadge.db.insertRow(
      session,
      RiderBadge(
        riderId: riderId,
        badgeCode: code,
        earnedAt: DateTime.now().toUtc(),
      ),
      transaction: transaction,
    );
    return badge;
  }
}
