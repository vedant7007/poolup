/// Safety rules: speed monitoring, helplines, driver score, share tokens.
/// Pure functions, unit tested in test/unit/safety_test.dart.
library;

import 'dart:math' as math;

import '../generated/protocol.dart';
import 'geo.dart';
import 'rules.dart';

class Safety {
  /// City road limit used for the overspeed alert.
  static const cityLimitKmh = 80.0;

  /// Overspeed must last this long before it counts (filters GPS spikes).
  static const overspeedGrace = Duration(seconds: 10);

  /// Each overspeed event lowers the driver's safety score by this much.
  static const overspeedPenalty = 5;

  static const startScore = 90;
  static const maxContacts = 3;

  static Helpline get nationalEmergency => Helpline(
    label: 'National emergency',
    number: '112',
  );
  static Helpline get police => Helpline(label: 'Police', number: '100');
  static Helpline get women =>
      Helpline(label: 'Women helpline', number: '1091');

  static String tripKeyForRide(int rideId) => 'ride:$rideId';
  static String tripKeyForLive(int liveId) => 'live:$liveId';

  /// (type, id) from "ride:12" / "live:5", or null.
  static (String, int)? parseTripKey(String key) {
    final parts = key.split(':');
    if (parts.length != 2) return null;
    final id = int.tryParse(parts[1]);
    if (id == null || (parts[0] != 'ride' && parts[0] != 'live')) return null;
    return (parts[0], id);
  }

  static List<Helpline> helplinesFor(String? gender) => [
    nationalEmergency,
    police,
    if (gender == 'female') women,
  ];

  /// Applies one position + speed ping. Returns the new state and whether
  /// a new overspeed event started (more than 10 s over 80 km/h).
  static ({TripSafety state, bool newEvent}) applyPing(
    TripSafety s, {
    required double lat,
    required double lng,
    required double speedKmh,
    required DateTime at,
  }) {
    final speed = speedKmh.isNaN || speedKmh < 0 ? 0.0 : speedKmh;
    var since = s.overspeedSince;
    var active = s.overspeedActive;
    var events = s.overspeedEvents;
    var newEvent = false;
    if (speed > cityLimitKmh) {
      since ??= at;
      if (!active && at.difference(since) >= overspeedGrace) {
        active = true;
        events += 1;
        newEvent = true;
      }
    } else {
      since = null;
      active = false;
    }
    return (
      state: s.copyWith(
        lastLat: lat,
        lastLng: lng,
        lastSpeedKmh: round2(speed),
        lastAt: at,
        maxSpeedKmh: round2(math.max(s.maxSpeedKmh, speed)),
        overspeedSince: since,
        overspeedActive: active,
        overspeedEvents: events,
      ),
      newEvent: newEvent,
    );
  }

  /// "Safe drive" while no overspeed event happened on the trip.
  static bool safeDrive(TripSafety? s) =>
      s == null || (s.overspeedEvents == 0 && !s.overspeedActive);

  static int penalise(int score) => (score - overspeedPenalty).clamp(0, 100);

  /// Digits only, 10 digit Indian mobile (an optional 91 / 0 prefix is
  /// dropped). Null when invalid.
  static String? cleanPhone(String raw) {
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
    if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
    return RegExp(r'^[6-9]\d{9}$').hasMatch(d) ? d : null;
  }

  static final _random = math.Random.secure();
  static const _alphabet = 'abcdefghijkmnpqrstuvwxyz23456789';

  /// Unguessable share token (16 chars, about 80 bits).
  static String newToken() => List.generate(
    16,
    (_) => _alphabet[_random.nextInt(_alphabet.length)],
  ).join();

  static double rating(DriverProfile? p) =>
      p == null || p.ratingCount == 0 ? 0 : round2(p.ratingSum / p.ratingCount);

  /// Plate format check, e.g. "TS 08 EK 4521". Spaces are normalised.
  static String? cleanPlate(String? raw) {
    if (raw == null) return null;
    final s = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final m = RegExp(
      r'^([A-Z]{2})(\d{1,2})([A-Z]{0,3})(\d{1,4})$',
    ).firstMatch(s);
    if (m == null) return null;
    return [
      m[1],
      m[2]!.padLeft(2, '0'),
      if (m[3]!.isNotEmpty) m[3],
      m[4]!.padLeft(4, '0'),
    ].join(' ');
  }

  /// Invite progress goal shown on the invite screen.
  static const inviteGoal = 5;

  /// PoolPoints each person gets when an invited friend finishes a ride.
  static const invitePoints = Rules.referralPoints;

  static String inviteText(String name, String code) =>
      '${name.split(' ').first} invited you to PoolUp, daily car pooling in '
      'Hyderabad. Share the fuel cost with verified colleagues. Use code '
      '$code when you sign up and we both get $invitePoints PoolPoints.';
}
