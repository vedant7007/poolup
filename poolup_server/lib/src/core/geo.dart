import 'dart:math' as math;

/// Straight-line distance between two points in km (haversine).
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// Approximate road distance: straight line times a 1.3 road factor.
double roadKm(double lat1, double lng1, double lat2, double lng2) =>
    round2(haversineKm(lat1, lng1, lat2, lng2) * 1.3);

double round2(double v) => (v * 100).roundToDouble() / 100;

double _rad(double d) => d * math.pi / 180;
