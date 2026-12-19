/// Every PoolUp business rule lives here, so endpoints stay thin and
/// the numbers match docs/API_CONTRACT.md section 3.
library;

import 'geo.dart';

class Rules {
  static const petrolPrice = 115.69; // ₹/litre, Hyderabad, Dec 2026
  static const defaultCarKmpl = 15.0;
  static const defaultBikeKmpl = 45.0;
  static const co2KgPerKm = 0.116; // ICCT India new-car average
  static const demoOtp = '1234';

  // Points
  static const ridePoints = 10;
  static const onTimeCheckInPoints = 5;
  static const driverPerRiderPoints = 3;
  static const referralPoints = 100;
  static const streakMilestones = {5: 25, 10: 50, 22: 100, 50: 250};

  // Reliability
  static const reliabilityStart = 80;
  static const reliabilityComplete = 2;
  static const reliabilityNoShow = -10;
  static const reliabilityLateCancel = -5;
  static const reliabilityEarlyCancel = -1;

  // Matching
  static const maxMatchKm = 3.0;

  static int clampReliability(int v) => v.clamp(0, 100);

  /// Tier from lifetime points.
  static String tier(int lifetimePoints) {
    if (lifetimePoints >= 4000) return 'Green Hero';
    if (lifetimePoints >= 1500) return 'Gold';
    if (lifetimePoints >= 500) return 'Silver';
    return 'Bronze';
  }

  /// Points needed for the next tier (0 when already at the top).
  static int nextTierAt(int lifetimePoints) {
    for (final t in [500, 1500, 4000]) {
      if (lifetimePoints < t) return t;
    }
    return 0;
  }

  static double mileageFor(String vehicle, double? kmpl) =>
      kmpl ?? (vehicle == 'bike' ? defaultBikeKmpl : defaultCarKmpl);

  /// Cost split: (distance + detour) / mileage * petrol + toll,
  /// divided by riders + driver. The driver absorbs their own share.
  static ({double fuel, double total, double perHead}) split({
    required double distanceKm,
    required double detourKm,
    required double mileageKmpl,
    required double tollCost,
    required int riders,
    double petrol = petrolPrice,
  }) {
    final fuel = (distanceKm + detourKm) / mileageKmpl * petrol;
    final total = fuel + tollCost;
    final perHead = riders <= 0 ? 0.0 : total / (riders + 1);
    return (fuel: round2(fuel), total: round2(total), perHead: round2(perHead));
  }

  /// What one rider would have spent driving alone (car baseline).
  static double soloCost(double distanceKm, {double petrol = petrolPrice}) =>
      round2(distanceKm / defaultCarKmpl * petrol);

  static double co2Saved(double distanceKm) => round2(distanceKm * co2KgPerKm);

  static String upiLink({
    required String vpa,
    required String name,
    required double amount,
    required DateTime date,
  }) {
    final d =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return 'upi://pay?pa=${Uri.encodeComponent(vpa)}'
        '&pn=${Uri.encodeComponent(name)}'
        '&am=${amount.toStringAsFixed(2)}&cu=INR'
        '&tn=${Uri.encodeComponent('PoolUp $d')}';
  }

  /// Returns the new personal streak and freezes after a ride on [today].
  /// Weekends do not break a streak.
  static ({int streak, int freezes, bool usedFreeze}) nextStreak({
    required int current,
    required int freezes,
    required DateTime? lastRide,
    required DateTime today,
  }) {
    final t = dateOnly(today);
    if (lastRide == null) {
      return (streak: 1, freezes: freezes, usedFreeze: false);
    }
    final l = dateOnly(lastRide);
    if (l == t) return (streak: current, freezes: freezes, usedFreeze: false);
    final prev = previousWorkingDay(t);
    if (l == prev) {
      final s = current + 1;
      final f = (s % 5 == 0 && freezes < 2) ? freezes + 1 : freezes;
      return (streak: s, freezes: f, usedFreeze: false);
    }
    // Missed exactly one working day: a freeze can save the streak.
    if (freezes > 0 && l == previousWorkingDay(prev)) {
      return (streak: current + 1, freezes: freezes - 1, usedFreeze: true);
    }
    return (streak: 1, freezes: freezes, usedFreeze: false);
  }

  static DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static DateTime previousWorkingDay(DateTime d) {
    var p = d.subtract(const Duration(days: 1));
    while (p.weekday == DateTime.saturday || p.weekday == DateTime.sunday) {
      p = p.subtract(const Duration(days: 1));
    }
    return dateOnly(p);
  }

  /// "Today" in IST, as a UTC date-only value, so rides are keyed by the
  /// Indian calendar day.
  static DateTime todayIst([DateTime? now]) {
    final n = (now ?? DateTime.now().toUtc()).add(
      const Duration(hours: 5, minutes: 30),
    );
    return DateTime.utc(n.year, n.month, n.day);
  }

  /// Milestone bonus for reaching [streak], or 0.
  static int milestoneBonus(int streak) => streakMilestones[streak] ?? 0;

  static String maskPhone(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    if (d.length < 4) return '******';
    return '******${d.substring(d.length - 4)}';
  }
}
