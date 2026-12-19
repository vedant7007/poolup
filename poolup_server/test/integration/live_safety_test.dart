import 'package:poolup_server/src/core/seed.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the seeded demo', (sb, endpoints) {
    test('seed is idempotent and loads safety data', () async {
      final s = sb.build();
      await Seed.run(s);
      await Seed.run(s);
      final ravi = (await Rider.db.findFirstRow(
        s,
        where: (t) => t.phone.equals(Seed.heroPhone),
      ))!;
      final contacts = await endpoints.safety.contacts(sb, ravi.id!);
      expect(contacts.length, 2);
      expect(await LiveRequest.db.count(s), 1);
      expect(await DriverProfile.db.count(s), greaterThan(3));
      final sai = (await Rider.db.findFirstRow(
        s,
        where: (t) => t.phone.equals(Seed.driverPhone),
      ))!;
      final card = await endpoints.safety.driverCard(sb, sai.id!);
      expect(card.plateNumber, isNotNull);
      expect(card.rating, greaterThan(0));
    });

    test('contacts max 3, SOS returns helplines, share ends', () async {
      final s = sb.build();
      await Seed.run(s);
      final ravi = (await Rider.db.findFirstRow(
        s,
        where: (t) => t.phone.equals(Seed.heroPhone),
      ))!;
      await endpoints.safety.addContact(
        sb,
        ravi.id!,
        'Friend',
        '9876543210',
        null,
      );
      await expectLater(
        endpoints.safety.addContact(sb, ravi.id!, 'X', '9876543211', null),
        throwsA(isA<PoolUpException>()),
      );
      final view = await endpoints.live.requestNow(
        sb,
        ravi.id!,
        'Kompally',
        17.5406,
        78.4867,
        'CMRTC',
        17.5946,
        78.4875,
      );
      expect(view.request.status, 'searching');
      expect(view.transit, isNotEmpty);
      final key = 'live:${view.request.id}';
      final sos = await endpoints.safety.sos(sb, ravi.id!, key, 17.55, 78.48);
      expect(sos.helplines.map((h) => h.number), ['112', '100']);
      expect(sos.contacts.length, 3);
      expect(sos.shareToken.length, 16);
      final cancelled = await endpoints.live.cancel(
        sb,
        ravi.id!,
        view.request.id!,
      );
      expect(cancelled.request.status, 'cancelled');
      final share = await TripShare.db.findFirstRow(
        s,
        where: (t) => t.token.equals(sos.shareToken),
      );
      expect(share!.active, isFalse);
    });
  });
}
