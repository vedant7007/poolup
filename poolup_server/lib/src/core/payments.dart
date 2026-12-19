import 'geo.dart';

/// Pure dispute maths for the payment flow, kept out of the endpoint so it
/// can be unit tested.
class Payments {
  static const disputeReasons = {
    'wrongDistance',
    'tollNotTaken',
    'didNotRide',
    'other',
  };

  /// Heuristic for an accepted `wrongDistance` dispute: the rider's share
  /// is cut by 20 %. The driver can still edit the ride if the real
  /// distance is known; this keeps the demo flow one tap.
  static const wrongDistanceFactor = 0.8;

  /// The new split amount after a dispute with [reason] is accepted.
  /// [riders] is the number of splits on the ride (driver excluded).
  static double resolvedAmount({
    required String reason,
    required double amount,
    required double tollCost,
    required int riders,
  }) {
    switch (reason) {
      case 'didNotRide':
        return 0;
      case 'tollNotTaken':
        final tollShare = tollCost / (riders + 1);
        final v = amount - tollShare;
        return round2(v < 0 ? 0 : v);
      case 'wrongDistance':
        return round2(amount * wrongDistanceFactor);
      default:
        return round2(amount);
    }
  }
}
