/// Public transport fallback for the demo corridor (Medchal, Kompally,
/// Jeedimetla, Kukatpally, Miyapur, Ameerpet, HITEC City). A small static
/// table: fares and times are approximate and labelled so in the app.
library;

import '../generated/protocol.dart';
import 'geo.dart';

class _Stop {
  final String name;
  final String line;
  final double lat;
  final double lng;
  const _Stop(this.name, this.line, this.lat, this.lng);
}

class Transit {
  static const metro = [
    _Stop('Miyapur', 'Red Line', 17.4968, 78.3714),
    _Stop('JNTU College', 'Red Line', 17.4930, 78.3916),
    _Stop('KPHB Colony', 'Red Line', 17.4844, 78.3928),
    _Stop('Kukatpally', 'Red Line', 17.4848, 78.4108),
    _Stop('Balanagar', 'Red Line', 17.4773, 78.4248),
    _Stop('Ameerpet', 'Red and Blue Line', 17.4375, 78.4483),
    _Stop('Madhapur', 'Blue Line', 17.4482, 78.3915),
    _Stop('HITEC City', 'Blue Line', 17.4474, 78.3762),
    _Stop('Raidurg', 'Blue Line', 17.4430, 78.3770),
    _Stop('Parade Ground', 'Blue and Green Line', 17.4447, 78.4990),
  ];

  static const mmts = [
    _Stop('Medchal', 'MMTS', 17.6290, 78.4810),
    _Stop('Bolarum', 'MMTS', 17.5340, 78.5070),
    _Stop('Secunderabad', 'MMTS', 17.4337, 78.5016),
    _Stop('Begumpet', 'MMTS', 17.4375, 78.4672),
    _Stop('Borabanda', 'MMTS', 17.4550, 78.4130),
    _Stop('Hitech City', 'MMTS', 17.4545, 78.3790),
    _Stop('Hafeezpet', 'MMTS', 17.4790, 78.3620),
  ];

  /// Bus fare: TSRTC city ordinary, roughly.
  static double busFare(double km) =>
      (10 + km * 1.2).clamp(10, 60).roundToDouble();

  /// Metro fare between two stations, roughly by distance.
  static double metroFare(double km) =>
      (12 + km * 2.4).clamp(12, 75).roundToDouble();

  static double mmtsFare(double km) => km < 10 ? 5 : (km < 25 ? 10 : 15);

  static _Stop _nearest(List<_Stop> stops, double lat, double lng) {
    var best = stops.first;
    var bestKm = double.infinity;
    for (final s in stops) {
      final d = haversineKm(lat, lng, s.lat, s.lng);
      if (d < bestKm) {
        bestKm = d;
        best = s;
      }
    }
    return best;
  }

  /// Options from A to B, cheapest sensible first. Always has a bus.
  static List<TransitOption> options(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) {
    final out = <TransitOption>[];
    final km = roadKm(fromLat, fromLng, toLat, toLng);

    for (final (stops, mode, fare, kmh) in [
      (metro, 'metro', metroFare, 33.0),
      (mmts, 'mmts', mmtsFare, 30.0),
    ]) {
      final a = _nearest(stops, fromLat, fromLng);
      final b = _nearest(stops, toLat, toLng);
      final walkA = haversineKm(fromLat, fromLng, a.lat, a.lng);
      final walkB = haversineKm(toLat, toLng, b.lat, b.lng);
      if (a.name == b.name || walkA > 6 || walkB > 6) continue;
      final ride = roadKm(a.lat, a.lng, b.lat, b.lng);
      final label = mode == 'metro' ? 'Hyderabad Metro' : 'MMTS train';
      out.add(
        TransitOption(
          mode: mode,
          title: '$label: ${a.name} to ${b.name}',
          detail:
              '${walkA.toStringAsFixed(1)} km to ${a.name} (${a.line}), '
              'then ${walkB.toStringAsFixed(1)} km from ${b.name}. '
              'Approximate.',
          approxFare: fare(ride),
          approxMinutes: (ride / kmh * 60 + (walkA + walkB) * 8 + 8).round(),
          walkKm: round2(walkA + walkB),
        ),
      );
    }

    out.add(
      TransitOption(
        mode: 'bus',
        title: 'TSRTC city bus',
        detail:
            'Board at the nearest stop on the main road. Route numbers vary, '
            'check at the stop. Approximate.',
        approxFare: busFare(km),
        approxMinutes: (km / 18 * 60 + 10).round(),
        walkKm: 0.5,
      ),
    );
    out.sort((a, b) => a.approxMinutes.compareTo(b.approxMinutes));
    return out;
  }
}
