/// SOS alerts to a rider's emergency contacts: SMS and WhatsApp to every
/// contact, and an automated voice call to the first one.
library;

import 'dart:async';

import '../../generated/protocol.dart';
import 'twilio_client.dart';
import 'twiml.dart';

class SosAlert {
  /// Public web host (share links live here, not on the API host).
  static const publicBase = 'https://poolup.serverpod.space';

  /// How long the SOS request waits for alerts before answering. Sends
  /// still running after this finish in the background.
  static const waitBudget = Duration(seconds: 7);

  /// A trip safety position younger than this beats the SOS position
  /// (the driver app pings every few seconds while moving).
  static const freshPosition = Duration(minutes: 3);

  static String mapsLink(double lat, double lng) =>
      'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';

  static String shareLink(String token) => '$publicBase/share?token=$token';

  /// Best known position: the trip's last ping when recent, else the
  /// position sent with the SOS.
  static (double, double) bestPosition(
    double lat,
    double lng,
    TripSafety? safety, {
    DateTime? now,
  }) {
    final at = safety?.lastAt;
    final sLat = safety?.lastLat, sLng = safety?.lastLng;
    final t = now ?? DateTime.now().toUtc();
    if (at != null &&
        sLat != null &&
        sLng != null &&
        t.difference(at).abs() <= freshPosition) {
      return (sLat, sLng);
    }
    return (lat, lng);
  }

  /// SMS / WhatsApp text for one contact.
  static String message({
    required String riderName,
    required String riderPhone,
    required double lat,
    required double lng,
    String? shareToken,
    String? rideDetails,
  }) {
    final b = StringBuffer()
      ..write('PoolUp SOS: $riderName reported an emergency and may need ')
      ..write('help. ')
      ..write('Location: ${mapsLink(lat, lng)} ');
    if (rideDetails != null && rideDetails.isNotEmpty) {
      b.write('Ride: $rideDetails. ');
    }
    if (shareToken != null && shareToken.isNotEmpty) {
      b.write('Live trip: ${shareLink(shareToken)} ');
    }
    b
      ..write(
        'Call $riderName now on ${Phones.e164(riderPhone) ?? riderPhone}. ',
      )
      ..write('Emergency: 112, Women helpline: 1091.');
    return b.toString();
  }

  /// What the alert call says (said twice).
  static String callScript({
    required String riderName,
    required String riderPhone,
  }) =>
      'This is an emergency alert from PoolUp. $riderName pressed the S O S '
      'button during a car pool trip and may need help. We have sent you '
      'their location by SMS and WhatsApp. Please call $riderName now on '
      '${Phones.spoken(riderPhone)}. If you cannot reach them, call 112.';

  static String callTwiml({
    required String riderName,
    required String riderPhone,
  }) {
    final s = callScript(riderName: riderName, riderPhone: riderPhone);
    return (Twiml()
          ..pause(1)
          ..say(s)
          ..pause(1)
          ..say('I repeat. $s')
          ..pause(1)
          ..say('Goodbye.'))
        .build();
  }

  /// Sends all alerts. Returns one line per contact that got at least one
  /// alert, e.g. "Asha: SMS, WhatsApp, call". Never throws.
  static Future<List<String>> send(
    TwilioClient client, {
    required Rider rider,
    required List<EmergencyContact> contacts,
    required double lat,
    required double lng,
    String? shareToken,
    String? rideDetails,
  }) async {
    if (contacts.isEmpty || !client.config.hasAccount) return const [];
    final text = message(
      rideDetails: rideDetails,
      riderName: rider.name,
      riderPhone: rider.phone,
      lat: lat,
      lng: lng,
      shareToken: shareToken,
    );
    final jobs = <Future<(int, String, bool)>>[];
    for (var i = 0; i < contacts.length; i++) {
      final c = contacts[i];
      jobs.add(_job(i, 'SMS', client.sendSms(c.phone, text)));
      jobs.add(_job(i, 'WhatsApp', client.sendWhatsApp(c.phone, text)));
      if (i == 0) {
        jobs.add(
          _job(
            i,
            'call',
            client.call(
              c.phone,
              callTwiml(riderName: rider.name, riderPhone: rider.phone),
            ),
          ),
        );
      }
    }
    final results = await Future.wait(jobs);
    return summarize(contacts, results);
  }

  static Future<(int, String, bool)> _job(
    int i,
    String what,
    Future<bool> f,
  ) async {
    try {
      return (i, what, await f);
    } catch (_) {
      return (i, what, false);
    }
  }

  /// "Name: SMS, WhatsApp, call" for each contact with a success.
  static List<String> summarize(
    List<EmergencyContact> contacts,
    List<(int, String, bool)> results,
  ) {
    final out = <String>[];
    for (var i = 0; i < contacts.length; i++) {
      final ok = [
        for (final r in results)
          if (r.$1 == i && r.$3) r.$2,
      ];
      if (ok.isNotEmpty) out.add('${contacts[i].name}: ${ok.join(', ')}');
    }
    return out;
  }
}
