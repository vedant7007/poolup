/// Validation and normalisation of a commute plan before it is saved.
library;

import '../generated/protocol.dart';
import 'geo.dart';
import 'errors.dart';

class PlanRules {
  static const allowedFlex = [15, 30, 45];

  /// Returns a cleaned copy of [plan] (seats, days, flex, distance) or
  /// throws [ArgumentError] when the plan cannot be saved.
  static CommutePlan normalize(CommutePlan plan) {
    if (plan.pickupLabel.trim().isEmpty || plan.dropLabel.trim().isEmpty) {
      throw invalid('Pickup and drop are required');
    }
    for (final v in [plan.pickupLat, plan.dropLat]) {
      if (v < -90 || v > 90) throw invalid('Invalid latitude');
    }
    for (final v in [plan.pickupLng, plan.dropLng]) {
      if (v < -180 || v > 180) throw invalid('Invalid longitude');
    }
    if (plan.departMinutes < 0 || plan.departMinutes >= 24 * 60) {
      throw invalid('departMinutes must be 0..1439');
    }

    var days = plan.days.toSet().toList()..sort();
    if (days.any((d) => d < 1 || d > 7)) {
      throw invalid('days must be 1 (Mon) .. 7 (Sun)');
    }
    DateTime? oneTimeDate = plan.oneTimeDate;
    if (plan.type == PlanType.daily) {
      if (days.isEmpty) throw invalid('Pick at least one day');
      oneTimeDate = null;
    } else {
      if (oneTimeDate == null) {
        throw invalid('oneTimeDate is required for a one-time plan');
      }
      if (days.isEmpty) days = [oneTimeDate.weekday];
    }

    var vehicle = plan.vehicle;
    int seats;
    if (plan.role == PlanRole.offering) {
      if (vehicle == VehicleType.none) {
        throw invalid('Offering a ride needs a bike or a car');
      }
      seats = vehicle == VehicleType.bike ? 1 : plan.seats.clamp(1, 4);
    } else {
      seats = 1;
    }

    final flex = allowedFlex.contains(plan.flexMinutes)
        ? plan.flexMinutes
        : plan.flexMinutes.clamp(15, 45);

    final distance = roadKm(
      plan.pickupLat,
      plan.pickupLng,
      plan.dropLat,
      plan.dropLng,
    );
    if (distance < 0.5) {
      throw invalid('Pickup and drop are too close');
    }

    return plan.copyWith(
      pickupLabel: plan.pickupLabel.trim(),
      dropLabel: plan.dropLabel.trim(),
      vehicle: vehicle,
      seats: seats,
      days: days,
      oneTimeDate: oneTimeDate,
      flexMinutes: flex,
      distanceKm: distance,
      active: true,
    );
  }
}
