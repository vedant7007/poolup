import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../core/quests.dart';
import '../core/geo.dart';
import '../core/leaderboards.dart';
import '../core/rewards_engine.dart';
import '../generated/protocol.dart';
import '../core/city_impact.dart';
import '../core/errors.dart';

/// PoolPoints, badges, quests, leaderboards, rewards and impact
/// (PRD 6.8 and 6.9).
class GameEndpoint extends Endpoint {
  static final _rng = Random.secure();
  static const _codeChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  /// Points ledger, newest first, at most 100 rows.
  Future<List<PointsEntry>> points(Session session, int riderId) {
    return PointsEntry.db.find(
      session,
      where: (t) => t.riderId.equals(riderId),
      orderBy: (t) => t.id.desc(),
      limit: 100,
    );
  }

  Future<List<RiderBadge>> badges(Session session, int riderId) {
    return RiderBadge.db.find(
      session,
      where: (t) => t.riderId.equals(riderId),
      orderBy: (t) => t.earnedAt.desc(),
    );
  }

  Future<List<Badge>> allBadges(Session session) {
    return Badge.db.find(session, orderBy: (t) => t.id);
  }

  Future<List<QuestProgress>> quests(Session session, int riderId) {
    return Quests.progressFor(session, riderId);
  }

  /// scope: orgs | myOrg | crews | city. Unknown scopes throw.
  Future<List<LeaderboardEntry>> leaderboard(
    Session session,
    String scope,
    int riderId,
  ) {
    return Leaderboards.build(session, scope, riderId);
  }

  Future<List<Reward>> rewards(Session session) {
    return Reward.db.find(session, orderBy: (t) => t.cost);
  }

  Future<Redemption> redeem(Session session, int riderId, int rewardId) {
    return session.db.transaction((tx) async {
      final reward = await Reward.db.findById(
        session,
        rewardId,
        transaction: tx,
      );
      if (reward == null) throw notFound('Reward $rewardId not found');
      if (reward.stock <= 0) {
        throw notAllowed('${reward.title} is out of stock');
      }
      final rider = await Rider.db.findById(session, riderId, transaction: tx);
      if (rider == null) throw notFound('Rider $riderId not found');
      if (rider.points < reward.cost) {
        throw notAllowed(
          'Not enough PoolPoints: need ${reward.cost}, have ${rider.points}',
        );
      }
      await RewardsEngine.award(
        session,
        riderId,
        -reward.cost,
        'redeem',
        transaction: tx,
      );
      await Reward.db.updateRow(
        session,
        reward.copyWith(stock: reward.stock - 1),
        transaction: tx,
      );
      return Redemption.db.insertRow(
        session,
        Redemption(
          riderId: riderId,
          rewardId: rewardId,
          code: voucherCode(),
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
    });
  }

  Future<ImpactStats> impact(Session session, int riderId) async {
    final r = await Rider.db.findById(session, riderId);
    if (r == null) throw notFound('Rider $riderId not found');
    return ImpactStats(
      rides: r.ridesCompleted,
      moneySaved: r.moneySaved,
      co2SavedKg: r.co2SavedKg,
      kmPooled: r.kmPooled,
    );
  }

  Future<ImpactStats> orgImpact(Session session, int orgId) async {
    final riders = await Rider.db.find(
      session,
      where: (t) => t.orgId.equals(orgId),
    );
    return ImpactStats(
      rides: riders.fold(0, (a, r) => a + r.ridesCompleted),
      moneySaved: round2(riders.fold(0.0, (a, r) => a + r.moneySaved)),
      co2SavedKg: round2(riders.fold(0.0, (a, r) => a + r.co2SavedKg)),
      kmPooled: round2(riders.fold(0.0, (a, r) => a + r.kmPooled)),
    );
  }

  Future<int> referralStats(Session session, int riderId) {
    return Rider.db.count(
      session,
      where: (t) => t.referredById.equals(riderId),
    );
  }

  /// 'PU-' plus 6 random uppercase letters or digits.
  static String voucherCode() =>
      'PU-${List.generate(6, (_) => _codeChars[_rng.nextInt(_codeChars.length)]).join()}';

  /// City-wide impact: ₹ saved, CO₂ cut, car trips avoided, cars off the
  /// road per day, tree equivalent. Public, no rider needed.
  Future<CityImpact> cityImpact(Session session) =>
      CityImpacts.compute(session);
}
