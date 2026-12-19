import 'package:serverpod/serverpod.dart';

import '../core/payments.dart';
import '../core/rules.dart';
import '../generated/protocol.dart';
import '../core/errors.dart';

/// Splits, "I paid" / "received" confirmation and disputes (PRD 6.6).
class PaymentEndpoint extends Endpoint {
  /// Every split where the rider is the payer or the payee, newest first.
  Future<List<Split>> mySplits(Session session, int riderId) async {
    return Split.db.find(
      session,
      where: (t) => t.payerId.equals(riderId) | t.payeeId.equals(riderId),
      orderBy: (t) => t.id.desc(),
    );
  }

  /// The payer says they paid. unpaid → paidClaimed.
  Future<Split> markPaid(Session session, int splitId, int riderId) async {
    final split = await _split(session, splitId);
    if (split.payerId != riderId) {
      throw invalid('Only the payer can mark this split as paid');
    }
    if (split.status != SplitStatus.unpaid) {
      throw notAllowed('Split is ${split.status.name}, not unpaid');
    }
    return Split.db.updateRow(
      session,
      split.copyWith(
        status: SplitStatus.paidClaimed,
        paidAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// The driver confirms the money arrived. unpaid / paidClaimed → settled.
  Future<Split> confirmReceived(
    Session session,
    int splitId,
    int driverId,
  ) async {
    final split = await _split(session, splitId);
    if (split.payeeId != driverId) {
      throw invalid('Only the payee can confirm this split');
    }
    if (split.status == SplitStatus.settled) return split;
    if (split.status == SplitStatus.disputed) {
      throw notAllowed('Split is disputed; resolve the dispute first');
    }
    return Split.db.updateRow(
      session,
      split.copyWith(
        status: SplitStatus.settled,
        paidAt: split.paidAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  Future<Dispute> raiseDispute(
    Session session,
    int splitId,
    int riderId,
    String reason,
    String? note,
  ) async {
    if (!Payments.disputeReasons.contains(reason)) {
      throw invalid('Unknown dispute reason: $reason');
    }
    final split = await _split(session, splitId);
    if (split.payerId != riderId && split.payeeId != riderId) {
      throw invalid('Only the payer or payee can dispute this split');
    }
    final open = await Dispute.db.findFirstRow(
      session,
      where: (t) =>
          t.splitId.equals(splitId) & t.status.equals(DisputeStatus.open),
    );
    if (open != null) {
      throw notAllowed('This split already has an open dispute');
    }
    return session.db.transaction((tx) async {
      await Split.db.updateRow(
        session,
        split.copyWith(status: SplitStatus.disputed),
        transaction: tx,
      );
      return Dispute.db.insertRow(
        session,
        Dispute(
          splitId: splitId,
          raisedById: riderId,
          reason: reason,
          note: note,
          status: DisputeStatus.open,
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
    });
  }

  /// Accept recalculates the split (see [Payments.resolvedAmount]);
  /// reject puts the split back to unpaid.
  Future<Dispute> respondDispute(
    Session session,
    int disputeId,
    bool accept,
    String? resolution,
  ) async {
    final dispute = await Dispute.db.findById(session, disputeId);
    if (dispute == null) throw notFound('Dispute $disputeId not found');
    if (dispute.status != DisputeStatus.open) {
      throw notAllowed('Dispute is already ${dispute.status.name}');
    }
    final split = await _split(session, dispute.splitId);

    return session.db.transaction((tx) async {
      if (!accept) {
        await Split.db.updateRow(
          session,
          split.copyWith(status: SplitStatus.unpaid),
          transaction: tx,
        );
        return Dispute.db.updateRow(
          session,
          dispute.copyWith(
            status: DisputeStatus.rejected,
            resolution: resolution,
          ),
          transaction: tx,
        );
      }

      final ride = await Ride.db.findById(
        session,
        split.rideId,
        transaction: tx,
      );
      final riders = await Split.db.count(
        session,
        where: (t) => t.rideId.equals(split.rideId),
        transaction: tx,
      );
      final amount = Payments.resolvedAmount(
        reason: dispute.reason,
        amount: split.amount,
        tollCost: ride?.tollCost ?? 0,
        riders: riders,
      );
      var updated = split.copyWith(amount: amount);
      if (amount <= 0) {
        updated = updated.copyWith(amount: 0, status: SplitStatus.settled);
      } else {
        final payee = await Rider.db.findById(
          session,
          split.payeeId,
          transaction: tx,
        );
        updated = updated.copyWith(
          status: SplitStatus.unpaid,
          upiLink: Rules.upiLink(
            vpa: payee?.upiVpa ?? 'poolup@upi',
            name: payee?.name ?? 'PoolUp driver',
            amount: amount,
            date: ride?.date ?? Rules.todayIst(),
          ),
        );
      }
      await Split.db.updateRow(session, updated, transaction: tx);
      return Dispute.db.updateRow(
        session,
        dispute.copyWith(
          status: DisputeStatus.accepted,
          resolution: resolution,
        ),
        transaction: tx,
      );
    });
  }

  /// Disputes I raised, plus disputes on splits where I am payer or payee.
  Future<List<Dispute>> myDisputes(Session session, int riderId) async {
    final splits = await Split.db.find(
      session,
      where: (t) => t.payerId.equals(riderId) | t.payeeId.equals(riderId),
    );
    final splitIds = splits.map((s) => s.id!).toSet();
    return Dispute.db.find(
      session,
      where: (t) =>
          t.raisedById.equals(riderId) |
          t.splitId.inSet(splitIds.isEmpty ? {-1} : splitIds),
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  Future<Split> getSplit(Session session, int splitId) =>
      _split(session, splitId);

  Future<Split> _split(Session session, int splitId) async {
    final split = await Split.db.findById(session, splitId);
    if (split == null) throw notFound('Split $splitId not found');
    return split;
  }
}
