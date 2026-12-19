import 'package:poolup_server/src/core/rules.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'game_fixtures.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given VoiceEndpoint', (sb, endpoints) {
    late Rider driver;
    late Rider rider;
    late Crew crew;

    setUp(() async {
      final s = sb.build();
      driver = await Fx.rider(s, phone: '+91 98480 11111');
      rider = await Fx.rider(s, phone: '+91 98480 22222');
      crew = await Fx.crew(s, driver.id!, [rider.id!]);
    });

    Future<Ride?> tomorrowRide() => Ride.db.findFirstRow(
      sb.build(),
      where: (t) =>
          t.crewId.equals(crew.id!) &
          t.date.equals(Rules.todayIst().add(const Duration(days: 1))),
    );

    Future<RideMember?> member(int rideId) => RideMember.db.findFirstRow(
      sb.build(),
      where: (t) => t.rideId.equals(rideId) & t.riderId.equals(rider.id!),
    );

    test('avunu confirms and nahi cancels tomorrow\'s seat', () async {
      expect(
        await endpoints.voice.confirm(sb, '919848022222', 'Avunu'),
        isTrue,
      );
      final ride = await tomorrowRide();
      expect(ride, isNotNull);
      expect(ride!.status, RideStatus.scheduled);
      expect(ride.pin, matches(RegExp(r'^\d{4}$')));
      expect(ride.distanceKm, 12.5);
      var m = await member(ride.id!);
      expect(m!.status, MemberStatus.confirmed);
      expect(m.confirmedVia, 'voice');

      expect(await endpoints.voice.confirm(sb, '9848022222', ' nahi '), isTrue);
      m = await member(ride.id!);
      expect(m!.status, MemberStatus.cancelled);
    });

    test('driver saying no cancels the ride', () async {
      expect(
        await endpoints.voice.confirm(sb, '+919848011111', 'ledu'),
        isTrue,
      );
      expect((await tomorrowRide())!.status, RideStatus.cancelled);
    });

    test('unknown answers and phones are not understood', () async {
      expect(await endpoints.voice.confirm(sb, '9848022222', 'hmm'), isFalse);
      expect(await endpoints.voice.confirm(sb, '9000000000', 'yes'), isFalse);
      expect(await tomorrowRide(), isNull);
    });

    test(
      'remindersForTomorrow lists driver and members with masked phones',
      () async {
        final list = await endpoints.voice.remindersForTomorrow(sb);
        expect(list.map((r) => r.id), containsAll([driver.id, rider.id]));
        expect(list.firstWhere((r) => r.id == rider.id).phone, '******2222');
      },
    );
  });
}
