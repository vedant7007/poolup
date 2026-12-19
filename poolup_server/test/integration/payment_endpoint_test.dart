import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'game_fixtures.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given PaymentEndpoint', (sb, endpoints) {
    late Rider driver;
    late Rider rider;
    late Rider stranger;
    late Ride ride;
    late Split split;

    setUp(() async {
      final s = sb.build();
      driver = await Fx.rider(s, name: 'Ravi', upiVpa: 'ravi@okaxis');
      rider = await Fx.rider(s);
      stranger = await Fx.rider(s);
      final crew = await Fx.crew(s, driver.id!, [rider.id!]);
      ride = await Fx.ride(s, crew.id!, tollCost: 40);
      split = await Fx.split(s, ride.id!, rider.id!, driver.id!);
    });

    test('mySplits lists splits as payer and payee', () async {
      expect(await endpoints.payment.mySplits(sb, rider.id!), hasLength(1));
      expect(await endpoints.payment.mySplits(sb, driver.id!), hasLength(1));
      expect(await endpoints.payment.mySplits(sb, stranger.id!), isEmpty);
    });

    test('markPaid then confirmReceived settles the split', () async {
      final paid = await endpoints.payment.markPaid(sb, split.id!, rider.id!);
      expect(paid.status, SplitStatus.paidClaimed);
      expect(paid.paidAt, isNotNull);
      final done = await endpoints.payment.confirmReceived(
        sb,
        split.id!,
        driver.id!,
      );
      expect(done.status, SplitStatus.settled);
    });

    test('confirmReceived also settles straight from unpaid', () async {
      final done = await endpoints.payment.confirmReceived(
        sb,
        split.id!,
        driver.id!,
      );
      expect(done.status, SplitStatus.settled);
    });

    test('only the payer can markPaid, only the payee can confirm', () async {
      await expectLater(
        endpoints.payment.markPaid(sb, split.id!, driver.id!),
        throwsA(anything),
      );
      await expectLater(
        endpoints.payment.confirmReceived(sb, split.id!, rider.id!),
        throwsA(anything),
      );
    });

    test('accepted didNotRide dispute sets amount 0 and settles', () async {
      final d = await endpoints.payment.raiseDispute(
        sb,
        split.id!,
        rider.id!,
        'didNotRide',
        'I was sick',
      );
      expect(d.status, DisputeStatus.open);
      await expectLater(
        endpoints.payment.raiseDispute(sb, split.id!, rider.id!, 'other', null),
        throwsA(anything),
      );
      final r = await endpoints.payment.respondDispute(sb, d.id!, true, 'ok');
      expect(r.status, DisputeStatus.accepted);
      final s = await Split.db.findById(sb.build(), split.id!);
      expect(s!.amount, 0);
      expect(s.status, SplitStatus.settled);
    });

    test('accepted tollNotTaken removes the toll share', () async {
      final d = await endpoints.payment.raiseDispute(
        sb,
        split.id!,
        rider.id!,
        'tollNotTaken',
        null,
      );
      await endpoints.payment.respondDispute(sb, d.id!, true, null);
      final s = await Split.db.findById(sb.build(), split.id!);
      // 60 - 40 / (1 rider + driver) = 40
      expect(s!.amount, 40);
      expect(s.status, SplitStatus.unpaid);
      expect(s.upiLink, contains('ravi%40okaxis'));
      expect(s.upiLink, contains('am=40.00'));
    });

    test('rejected dispute returns split to unpaid', () async {
      final d = await endpoints.payment.raiseDispute(
        sb,
        split.id!,
        driver.id!,
        'other',
        null,
      );
      final r = await endpoints.payment.respondDispute(sb, d.id!, false, 'no');
      expect(r.status, DisputeStatus.rejected);
      final s = await Split.db.findById(sb.build(), split.id!);
      expect(s!.status, SplitStatus.unpaid);
      expect(await endpoints.payment.myDisputes(sb, rider.id!), hasLength(1));
      expect(await endpoints.payment.myDisputes(sb, stranger.id!), isEmpty);
    });

    test('strangers and bad reasons cannot dispute', () async {
      await expectLater(
        endpoints.payment.raiseDispute(
          sb,
          split.id!,
          stranger.id!,
          'other',
          null,
        ),
        throwsA(anything),
      );
      await expectLater(
        endpoints.payment.raiseDispute(sb, split.id!, rider.id!, 'meh', null),
        throwsA(anything),
      );
    });
  });
}
