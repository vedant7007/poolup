/// Loads the people and route of a trip (`ride:ID` crew ride or
/// `live:ID` live pool) and builds driver cards. Database helpers used
/// by the live and safety endpoints.
library;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';
import 'live_pool.dart';
import 'rules.dart';
import 'safety.dart';

class TripInfo {
  final String key;
  final int driverId;
  final Set<int> riderIds;
  final String fromLabel;
  final String toLabel;
  final bool ended;
  const TripInfo({
    required this.key,
    required this.driverId,
    required this.riderIds,
    required this.fromLabel,
    required this.toLabel,
    required this.ended,
  });

  bool involves(int id) => id == driverId || riderIds.contains(id);
}

class Trips {
  static Future<TripInfo> load(Session session, String tripKey) async {
    final parsed = Safety.parseTripKey(tripKey);
    if (parsed == null) throw invalid('Unknown trip');
    final (type, id) = parsed;
    if (type == 'ride') {
      final ride = await Ride.db.findById(session, id);
      if (ride == null) throw notFound('Ride not found');
      final crew = await Crew.db.findById(session, ride.crewId);
      if (crew == null) throw notFound('Crew not found');
      final plan = await CommutePlan.db.findById(session, crew.planId);
      return TripInfo(
        key: tripKey,
        driverId: crew.driverId,
        riderIds: crew.memberIds.toSet(),
        fromLabel: plan?.pickupLabel ?? crew.name,
        toLabel: plan?.dropLabel ?? '',
        ended:
            ride.status == RideStatus.completed ||
            ride.status == RideStatus.cancelled,
      );
    }
    final req = await LiveRequest.db.findById(session, id);
    if (req == null) throw notFound('Live request not found');
    final status = LivePool.effectiveStatus(req, DateTime.now().toUtc());
    return TripInfo(
      key: tripKey,
      driverId: req.driverId ?? -1,
      riderIds: {req.riderId},
      fromLabel: req.fromLabel,
      toLabel: req.toLabel,
      ended: status != LivePool.accepted,
    );
  }

  static Future<DriverProfile?> profileOf(Session session, int riderId) =>
      DriverProfile.db.findFirstRow(
        session,
        where: (t) => t.riderId.equals(riderId),
      );

  static Future<DriverCard> card(Session session, Rider r) async {
    final p = await profileOf(session, r.id!);
    final org = r.orgId == null
        ? null
        : await Org.db.findById(session, r.orgId!);
    return cardOf(r, p, org);
  }

  static DriverCard cardOf(Rider r, DriverProfile? p, Org? org) => DriverCard(
    riderId: r.id!,
    name: r.name,
    gender: r.gender,
    phoneMasked: Rules.maskPhone(r.phone),
    vehicle: r.vehicle,
    vehicleMake: p?.vehicleMake,
    vehicleModel: p?.vehicleModel,
    vehicleColour: p?.vehicleColour,
    plateNumber: p?.plateNumber,
    licenceVerified: p?.licenceVerified ?? false,
    phoneVerified: p?.phoneVerified ?? true,
    orgVerified: r.orgVerified,
    orgName: org?.name,
    rating: Safety.rating(p),
    ratingCount: p?.ratingCount ?? 0,
    totalRides: r.ridesCompleted,
    safetyScore: p?.safetyScore ?? Safety.startScore,
    reliability: r.reliability,
  );

  /// Ends the trip's share links and safety tracking.
  static Future<void> end(Session session, String tripKey) async {
    final shares = await TripShare.db.find(
      session,
      where: (t) => t.tripKey.equals(tripKey) & t.active.equals(true),
    );
    if (shares.isNotEmpty) {
      await TripShare.db.update(session, [
        for (final s in shares) s.copyWith(active: false),
      ]);
    }
    final s = await TripSafety.db.findFirstRow(
      session,
      where: (t) => t.tripKey.equals(tripKey),
    );
    if (s != null && !s.ended) {
      await TripSafety.db.updateRow(session, s.copyWith(ended: true));
    }
  }

  /// Active share token for the trip, created when missing.
  static Future<TripShare> ensureShare(
    Session session,
    String tripKey,
    int riderId,
  ) async {
    final existing = await TripShare.db.findFirstRow(
      session,
      where: (t) =>
          t.tripKey.equals(tripKey) &
          t.riderId.equals(riderId) &
          t.active.equals(true),
    );
    if (existing != null) return existing;
    return TripShare.db.insertRow(
      session,
      TripShare(
        token: Safety.newToken(),
        tripKey: tripKey,
        riderId: riderId,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }
}
