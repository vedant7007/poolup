/// Live pool ("missed my bus") rules. Pure functions, unit tested in
/// test/unit/live_pool_test.dart. The endpoint only loads rows and calls
/// these.
library;

import 'dart:math' as math;

import '../generated/protocol.dart';
import 'geo.dart';
import 'rules.dart';

class LivePool {
  /// A live request stays open this long.
  static const validFor = Duration(minutes: 20);

  /// Drivers whose plan departs within this many minutes see the request.
  static const departWindowMin = 30;

  /// A plan that departed up to this many minutes ago still counts
  /// (the driver is on the road).
  static const departedGraceMin = 10;

  /// "Driving now" lasts this long once switched on.
  static const drivingNowFor = Duration(minutes: 60);

  /// Average city speed used for the ETA estimate.
  static const cityKmh = 22.0;

  static const searching = 'searching';
  static const accepted = 'accepted';
  static const expired = 'expired';
  static const cancelled = 'cancelled';
  static const completed = 'completed';

  /// IST wall clock for a UTC instant.
  static DateTime ist(DateTime utc) =>
      utc.toUtc().add(const Duration(hours: 5, minutes: 30));

  /// Night rule: from 9 PM to 5 AM IST, rides are verified-only.
  static bool isNight(DateTime nowUtc) {
    final h = ist(nowUtc).hour;
    return h >= 21 || h < 5;
  }

  /// Status after applying the 20 minute expiry.
  static String effectiveStatus(LiveRequest r, DateTime nowUtc) =>
      r.status == searching && !nowUtc.isBefore(r.expiresAt)
      ? expired
      : r.status;

  static int secondsLeft(LiveRequest r, DateTime nowUtc) {
    if (effectiveStatus(r, nowUtc) != searching) return 0;
    return r.expiresAt.difference(nowUtc).inSeconds.clamp(0, 99999);
  }

  /// Distance in km from point P to segment AB (local flat projection,
  /// fine for city distances) and where along AB the closest point is
  /// (0 = at A, 1 = at B).
  static ({double km, double t}) pointToSegment(
    double pLat,
    double pLng,
    double aLat,
    double aLng,
    double bLat,
    double bLng,
  ) {
    final lat0 = (aLat + bLat) / 2 * math.pi / 180;
    double x(double lng) => lng * 111.32 * math.cos(lat0);
    double y(double lat) => lat * 110.57;
    final ax = x(aLng), ay = y(aLat), bx = x(bLng), by = y(bLat);
    final px = x(pLng), py = y(pLat);
    final dx = bx - ax, dy = by - ay;
    final len2 = dx * dx + dy * dy;
    var t = len2 == 0 ? 0.0 : ((px - ax) * dx + (py - ay) * dy) / len2;
    t = t.clamp(0.0, 1.0);
    final cx = ax + t * dx, cy = ay + t * dy;
    final km = math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
    return (km: km, t: t);
  }

  /// Does the driver's route pass within 3 km of both the rider's start
  /// and destination, in the right order? The route is tried in both
  /// directions, so an evening drive home also counts. Returns the pickup
  /// detour in km, or null when the route does not fit.
  static double? routeFit(CommutePlan plan, LiveRequest req) {
    double? best;
    for (final reverse in [false, true]) {
      final aLat = reverse ? plan.dropLat : plan.pickupLat;
      final aLng = reverse ? plan.dropLng : plan.pickupLng;
      final bLat = reverse ? plan.pickupLat : plan.dropLat;
      final bLng = reverse ? plan.pickupLng : plan.dropLng;
      final from = pointToSegment(
        req.fromLat,
        req.fromLng,
        aLat,
        aLng,
        bLat,
        bLng,
      );
      final to = pointToSegment(req.toLat, req.toLng, aLat, aLng, bLat, bLng);
      if (from.km > Rules.maxMatchKm || to.km > Rules.maxMatchKm) continue;
      if (from.t > to.t) continue;
      if (best == null || from.km < best) best = from.km;
    }
    return best == null ? null : round2(best);
  }

  /// Is the plan departing within the next 30 minutes (or left up to 10
  /// minutes ago) on today's IST date?
  static bool departsSoon(CommutePlan plan, DateTime nowUtc) {
    final now = ist(nowUtc);
    if (plan.type == PlanType.oneTime) {
      final d = plan.oneTimeDate;
      if (d == null ||
          d.year != now.year ||
          d.month != now.month ||
          d.day != now.day) {
        return false;
      }
    } else if (!plan.days.contains(now.weekday)) {
      return false;
    }
    final nowMin = now.hour * 60 + now.minute;
    final diff = plan.departMinutes - nowMin;
    return diff <= departWindowMin && diff >= -departedGraceMin;
  }

  static bool drivingNow(DriverProfile? p, DateTime nowUtc) =>
      p?.drivingNowUntil != null && nowUtc.isBefore(p!.drivingNowUntil!);

  /// Same women-only and verified-only rules as matching, plus the night
  /// rule (verified-only after 9 PM).
  static bool safetyAllows(Rider rider, Rider driver, DateTime nowUtc) {
    if (rider.id == driver.id) return false;
    final verifiedOnly =
        rider.verifiedOnly || driver.verifiedOnly || isNight(nowUtc);
    if (verifiedOnly && !(rider.orgVerified && driver.orgVerified)) {
      return false;
    }
    if ((rider.womenOnly || driver.womenOnly) &&
        !(rider.gender == 'female' && driver.gender == 'female')) {
      return false;
    }
    return true;
  }

  /// Can this driver (with this offering plan) take the request now?
  /// Returns the pickup detour in km, or null.
  static double? eligible({
    required LiveRequest req,
    required Rider rider,
    required CommutePlan plan,
    required Rider driver,
    required DriverProfile? profile,
    required DateTime nowUtc,
  }) {
    if (plan.role != PlanRole.offering || !plan.active) return null;
    if (effectiveStatus(req, nowUtc) != searching) return null;
    if (!safetyAllows(rider, driver, nowUtc)) return null;
    if (!(drivingNow(profile, nowUtc) || departsSoon(plan, nowUtc))) {
      return null;
    }
    return routeFit(plan, req);
  }

  /// Rough minutes for the driver to reach the rider.
  static int etaMinutes(double pickupKm) =>
      math.max(3, (pickupKm * 1.3 / cityKmh * 60).round() + 2);

  /// Fuel share for the rider: same cost-split formula as crews.
  static double estShare(LiveRequest req, Rider driver, VehicleType vehicle) {
    final km = roadKm(req.fromLat, req.fromLng, req.toLat, req.toLng);
    return Rules.split(
      distanceKm: km,
      detourKm: 0,
      mileageKmpl: Rules.mileageFor(vehicle.name, driver.mileageKmpl),
      tollCost: 0,
      riders: 1,
    ).perHead;
  }
}
