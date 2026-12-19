import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'game_fixtures.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given GameEndpoint', (sb, endpoints) {
    test('orgs leaderboard ranks by rides and marks my org', () async {
      final s = sb.build();
      final a = await Fx.org(s, 'cmr');
      final b = await Fx.org(s, 'vnr');
      final me = await Fx.rider(s, orgId: a.id, ridesCompleted: 3, co2: 4);
      await Fx.rider(s, orgId: a.id, ridesCompleted: 2, co2: 1);
      await Fx.rider(s, orgId: b.id, ridesCompleted: 10, co2: 7.5);

      final board = await endpoints.game.leaderboard(sb, 'orgs', me.id!);
      expect(board.map((e) => e.id), [b.id, a.id]);
      expect(board.map((e) => e.rank), [1, 2]);
      expect(board[0].value, 10);
      expect(board[1].value, 5);
      expect(board[1].isMe, isTrue);
      expect(board[0].isMe, isFalse);
      expect(board[1].subtitle, '2 riders · 5 kg CO₂');
    });

    test('city leaderboard appends me with real rank outside top 50', () async {
      final s = sb.build();
      for (var i = 0; i < 52; i++) {
        await Fx.rider(s, lifetimePoints: 1000 + i);
      }
      final me = await Fx.rider(s, lifetimePoints: 1);
      final board = await endpoints.game.leaderboard(sb, 'city', me.id!);
      expect(board, hasLength(51));
      expect(board.last.isMe, isTrue);
      expect(board.last.rank, 53);
      expect(board.first.value, 1051);
    });

    test('unknown leaderboard scope throws', () async {
      final me = await Fx.rider(sb.build());
      await expectLater(
        endpoints.game.leaderboard(sb, 'galaxy', me.id!),
        throwsA(anything),
      );
    });

    test('redeem deducts points and stock, rejects when short', () async {
      final s = sb.build();
      final me = await Fx.rider(s, points: 150, lifetimePoints: 150);
      final reward = await Reward.db.insertRow(
        s,
        Reward(
          title: '₹100 fuel',
          partner: 'HP',
          cost: 100,
          icon: '⛽',
          stock: 5,
        ),
      );
      final red = await endpoints.game.redeem(sb, me.id!, reward.id!);
      expect(red.code, matches(RegExp(r'^PU-[A-Z0-9]{6}$')));
      final after = await Rider.db.findById(s, me.id!);
      expect(after!.points, 50);
      expect(after.lifetimePoints, 150);
      expect((await Reward.db.findById(s, reward.id!))!.stock, 4);
      final ledger = await endpoints.game.points(sb, me.id!);
      expect(ledger.first.delta, -100);
      expect(ledger.first.reason, 'redeem');

      await expectLater(
        endpoints.game.redeem(sb, me.id!, reward.id!),
        throwsA(anything),
      );
      expect((await Reward.db.findById(s, reward.id!))!.stock, 4);
    });

    test('quests show weekly progress', () async {
      final s = sb.build();
      for (final q in [
        Quest(
          code: 'POOL_4_DAYS',
          title: 'Pool 4',
          target: 4,
          rewardPoints: 50,
        ),
        Quest(
          code: 'BRING_RIDER',
          title: 'Bring',
          target: 1,
          rewardPoints: 100,
        ),
        Quest(code: 'SETTLE_ALL', title: 'Settle', target: 1, rewardPoints: 30),
      ]) {
        await Quest.db.insertRow(s, q);
      }
      final driver = await Fx.rider(s);
      final me = await Fx.rider(s);
      await Fx.rider(s, referredById: me.id);
      final crew = await Fx.crew(s, driver.id!, [me.id!]);
      final ride = await Fx.ride(s, crew.id!);
      await RideMember.db.insertRow(
        s,
        RideMember(
          rideId: ride.id!,
          riderId: me.id!,
          status: MemberStatus.checkedIn,
        ),
      );
      await Fx.split(
        s,
        ride.id!,
        me.id!,
        driver.id!,
        status: SplitStatus.settled,
      );

      Map<String, QuestProgress> byCode(List<QuestProgress> l) => {
        for (final q in l) q.quest.code: q,
      };
      final mine = byCode(await endpoints.game.quests(sb, me.id!));
      expect(mine['POOL_4_DAYS']!.progress, 1);
      expect(mine['POOL_4_DAYS']!.completed, isFalse);
      expect(mine['BRING_RIDER']!.progress, 1);
      expect(mine['BRING_RIDER']!.completed, isTrue);
      expect(mine['SETTLE_ALL']!.completed, isTrue);

      final drv = byCode(await endpoints.game.quests(sb, driver.id!));
      expect(drv['POOL_4_DAYS']!.progress, 1);
      expect(drv['SETTLE_ALL']!.progress, 0);
    });

    test('impact, orgImpact and referralStats', () async {
      final s = sb.build();
      final o = await Fx.org(s, 'cmr');
      final me = await Fx.rider(s, orgId: o.id, ridesCompleted: 4, co2: 2.5);
      await Fx.rider(
        s,
        orgId: o.id,
        ridesCompleted: 1,
        co2: 1,
        referredById: me.id,
      );
      expect((await endpoints.game.impact(sb, me.id!)).rides, 4);
      final oi = await endpoints.game.orgImpact(sb, o.id!);
      expect(oi.rides, 5);
      expect(oi.co2SavedKg, 3.5);
      expect(await endpoints.game.referralStats(sb, me.id!), 1);
    });
  });
}
