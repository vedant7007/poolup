import 'package:serverpod/serverpod.dart';

import '../core/errors.dart';
import '../core/live_pool.dart';
import '../core/safety.dart';
import '../core/transit.dart';
import '../core/trips.dart';
import '../generated/protocol.dart';

/// Live pool: "I missed my bus, is anyone driving my way now?"
class LiveEndpoint extends Endpoint {
  /// Posts a live request valid for 20 minutes. A rider has at most one
  /// open request; posting again replaces the old one.
  Future<LivePoolView> requestNow(
    Session session,
    int riderId,
    String fromLabel,
    double fromLat,
    double fromLng,
    String toLabel,
    double toLat,
    double toLng,
  ) async {
    final rider = await Rider.db.findById(session, riderId);
    if (rider == null) throw notFound('Rider not found');
    if (fromLabel.trim().isEmpty || toLabel.trim().isEmpty) {
      throw invalid('Where are you and where are you going?');
    }
    for (final v in [fromLat, toLat]) {
      if (v < -90 || v > 90) throw invalid('Invalid latitude');
    }
    for (final v in [fromLng, toLng]) {
      if (v < -180 || v > 180) throw invalid('Invalid longitude');
    }
    final now = DateTime.now().toUtc();
    final open = await LiveRequest.db.find(
      session,
      where: (t) =>
          t.riderId.equals(riderId) & t.status.equals(LivePool.searching),
    );
    if (open.isNotEmpty) {
      await LiveRequest.db.update(session, [
        for (final r in open) r.copyWith(status: LivePool.cancelled),
      ]);
    }
    final req = await LiveRequest.db.insertRow(
      session,
      LiveRequest(
        riderId: riderId,
        fromLabel: fromLabel.trim(),
        fromLat: fromLat,
        fromLng: fromLng,
        toLabel: toLabel.trim(),
        toLat: toLat,
        toLng: toLng,
        status: LivePool.searching,
        createdAt: now,
        expiresAt: now.add(LivePool.validFor),
      ),
    );
    return _view(session, req, rider, now);
  }

  /// Rider polls this every few seconds.
  Future<LivePoolView> status(
    Session session,
    int riderId,
    int requestId,
  ) async {
    final req = await _own(session, riderId, requestId);
    final rider = (await Rider.db.findById(session, riderId))!;
    return _view(session, req, rider, DateTime.now().toUtc());
  }

  /// The rider's latest live request from the last hour, if any.
  Future<LivePoolView?> current(Session session, int riderId) async {
    final now = DateTime.now().toUtc();
    final req = await LiveRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.riderId.equals(riderId) &
          (t.createdAt > now.subtract(const Duration(hours: 1))),
      orderBy: (t) => t.id.desc(),
    );
    if (req == null) return null;
    final rider = (await Rider.db.findById(session, riderId))!;
    return _view(session, req, rider, now);
  }

  Future<LivePoolView> cancel(
    Session session,
    int riderId,
    int requestId,
  ) async {
    final req = await _own(session, riderId, requestId);
    final now = DateTime.now().toUtc();
    final status = LivePool.effectiveStatus(req, now);
    if (status == LivePool.completed) {
      throw notAllowed('This trip is already complete');
    }
    final updated = await LiveRequest.db.updateRow(
      session,
      req.copyWith(status: LivePool.cancelled),
    );
    await Trips.end(session, Safety.tripKeyForLive(req.id!));
    final rider = (await Rider.db.findById(session, riderId))!;
    return _view(session, updated, rider, now);
  }

  /// Driver: switch "driving now" on for 60 minutes, or off. While on,
  /// live requests along any of the driver's offering routes show up.
  Future<DriverProfile> setDrivingNow(
    Session session,
    int driverId,
    bool on,
  ) async {
    final driver = await Rider.db.findById(session, driverId);
    if (driver == null) throw notFound('Rider not found');
    if (driver.vehicle == VehicleType.none) {
      throw notAllowed('Add a bike or car to offer rides');
    }
    final now = DateTime.now().toUtc();
    final until = on ? now.add(LivePool.drivingNowFor) : null;
    final p = await Trips.profileOf(session, driverId);
    if (p == null) {
      return DriverProfile.db.insertRow(
        session,
        DriverProfile(riderId: driverId, drivingNowUntil: until),
      );
    }
    return DriverProfile.db.updateRow(
      session,
      p.copyWith(drivingNowUntil: until),
    );
  }

  /// Driver: open live requests this driver can take right now.
  Future<List<LivePoolView>> openForDriver(
    Session session,
    int driverId,
  ) async {
    final driver = await Rider.db.findById(session, driverId);
    if (driver == null) throw notFound('Rider not found');
    final now = DateTime.now().toUtc();
    final plans = await CommutePlan.db.find(
      session,
      where: (t) =>
          t.riderId.equals(driverId) &
          t.active.equals(true) &
          t.role.equals(PlanRole.offering),
    );
    if (plans.isEmpty) return [];
    final profile = await Trips.profileOf(session, driverId);
    final open = await LiveRequest.db.find(
      session,
      where: (t) => t.status.equals(LivePool.searching) & (t.expiresAt > now),
      orderBy: (t) => t.createdAt,
    );
    final out = <LivePoolView>[];
    for (final req in open) {
      final rider = await Rider.db.findById(session, req.riderId);
      if (rider == null) continue;
      double? best;
      for (final plan in plans) {
        final km = LivePool.eligible(
          req: req,
          rider: rider,
          plan: plan,
          driver: driver,
          profile: profile,
          nowUtc: now,
        );
        if (km != null && (best == null || km < best)) best = km;
      }
      if (best == null) continue;
      out.add(
        LivePoolView(
          request: req.copyWith(
            estShare: LivePool.estShare(req, driver, driver.vehicle),
          ),
          secondsLeft: LivePool.secondsLeft(req, now),
          rider: await Trips.card(session, rider),
          driversNearby: 0,
          transit: const [],
          pickupKm: best,
          nightRule: LivePool.isNight(now),
        ),
      );
    }
    return out;
  }

  /// Driver accepts. First accept wins: the update only succeeds while the
  /// request is still searching and unexpired, in one SQL statement.
  Future<LivePoolView> accept(
    Session session,
    int driverId,
    int requestId,
  ) async {
    final now = DateTime.now().toUtc();
    final req = await LiveRequest.db.findById(session, requestId);
    if (req == null) throw notFound('Live request not found');
    final driver = await Rider.db.findById(session, driverId);
    final rider = await Rider.db.findById(session, req.riderId);
    if (driver == null || rider == null) throw notFound('Rider not found');
    final plans = await CommutePlan.db.find(
      session,
      where: (t) =>
          t.riderId.equals(driverId) &
          t.active.equals(true) &
          t.role.equals(PlanRole.offering),
    );
    final profile = await Trips.profileOf(session, driverId);
    CommutePlan? plan;
    double? pickupKm;
    for (final p in plans) {
      final km = LivePool.eligible(
        req: req,
        rider: rider,
        plan: p,
        driver: driver,
        profile: profile,
        nowUtc: now,
      );
      if (km != null && (pickupKm == null || km < pickupKm)) {
        pickupKm = km;
        plan = p;
      }
    }
    if (plan == null || pickupKm == null) {
      if (LivePool.effectiveStatus(req, now) != LivePool.searching) {
        throw notAllowed('Someone else took this ride, or it expired');
      }
      throw notAllowed('This request is not on your route right now');
    }
    final eta = LivePool.etaMinutes(pickupKm);
    final share = LivePool.estShare(req, driver, plan.vehicle);
    final won = await session.db.unsafeExecute(
      'UPDATE "live_request" SET "status" = @accepted, "driverId" = @driver, '
      '"driverPlanId" = @plan, "acceptedAt" = @now, "etaMinutes" = @eta, '
      '"estShare" = @share '
      'WHERE "id" = @id AND "status" = @searching AND "expiresAt" > @now',
      parameters: QueryParameters.named({
        'accepted': LivePool.accepted,
        'searching': LivePool.searching,
        'driver': driverId,
        'plan': plan.id,
        'now': now,
        'eta': eta,
        'share': share,
        'id': requestId,
      }),
    );
    if (won != 1) {
      throw notAllowed('Someone else took this ride, or it expired');
    }
    var updated = (await LiveRequest.db.findById(session, requestId))!;
    final key = Safety.tripKeyForLive(requestId);
    await TripSafety.db.insertRow(
      session,
      TripSafety(tripKey: key, driverId: driverId),
    );
    // Share trip is on by default for women-only riders.
    if (rider.womenOnly) {
      final s = await Trips.ensureShare(session, key, rider.id!);
      updated = await LiveRequest.db.updateRow(
        session,
        updated.copyWith(shareToken: s.token),
      );
    }
    return LivePoolView(
      request: updated,
      secondsLeft: 0,
      driver: await Trips.card(session, driver),
      rider: await Trips.card(session, rider),
      driversNearby: 1,
      transit: const [],
      pickupKm: pickupKm,
      nightRule: LivePool.isNight(now),
    );
  }

  /// The driver's accepted live trip from the last 2 hours, if any, with
  /// the rider's card, so the driver sees who to pick up and where.
  Future<LivePoolView?> driving(Session session, int driverId) async {
    final now = DateTime.now().toUtc();
    final req = await LiveRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.driverId.equals(driverId) &
          t.status.equals(LivePool.accepted) &
          (t.createdAt > now.subtract(const Duration(hours: 2))),
      orderBy: (t) => t.id.desc(),
    );
    if (req == null) return null;
    final rider = await Rider.db.findById(session, req.riderId);
    final driver = await Rider.db.findById(session, driverId);
    return LivePoolView(
      request: req,
      secondsLeft: 0,
      driver: driver == null ? null : await Trips.card(session, driver),
      rider: rider == null ? null : await Trips.card(session, rider),
      driversNearby: 1,
      transit: const [],
      pickupKm: 0,
      nightRule: LivePool.isNight(now),
    );
  }

  /// Driver (or rider) marks the live trip done. Ends sharing.
  Future<LiveRequest> complete(
    Session session,
    int riderId,
    int requestId,
  ) async {
    final req = await LiveRequest.db.findById(session, requestId);
    if (req == null) throw notFound('Live request not found');
    if (req.riderId != riderId && req.driverId != riderId) {
      throw notAllowed('Not your trip');
    }
    if (req.status != LivePool.accepted) {
      throw notAllowed('Only an accepted trip can be completed');
    }
    final done = await LiveRequest.db.updateRow(
      session,
      req.copyWith(status: LivePool.completed),
    );
    await Trips.end(session, Safety.tripKeyForLive(requestId));
    return done;
  }

  /// Rider rates the driver after a live trip (1 to 5).
  Future<DriverCard> rateDriver(
    Session session,
    int riderId,
    int requestId,
    int stars,
  ) async {
    if (stars < 1 || stars > 5) throw invalid('Rating must be 1 to 5');
    final req = await _own(session, riderId, requestId);
    if (req.driverId == null || req.status != LivePool.completed) {
      throw notAllowed('Rate after the trip is complete');
    }
    final driver = (await Rider.db.findById(session, req.driverId!))!;
    final p =
        await Trips.profileOf(session, driver.id!) ??
        await DriverProfile.db.insertRow(
          session,
          DriverProfile(riderId: driver.id!),
        );
    await DriverProfile.db.updateRow(
      session,
      p.copyWith(
        ratingSum: p.ratingSum + stars,
        ratingCount: p.ratingCount + 1,
      ),
    );
    return Trips.card(session, driver);
  }

  Future<LiveRequest> _own(Session session, int riderId, int id) async {
    final req = await LiveRequest.db.findById(session, id);
    if (req == null) throw notFound('Live request not found');
    if (req.riderId != riderId) throw notAllowed('Not your request');
    return req;
  }

  Future<LivePoolView> _view(
    Session session,
    LiveRequest req,
    Rider rider,
    DateTime now,
  ) async {
    final status = LivePool.effectiveStatus(req, now);
    if (status != req.status) {
      req = await LiveRequest.db.updateRow(
        session,
        req.copyWith(status: status),
      );
    }
    DriverCard? driverCard;
    var nearby = 0;
    double pickupKm = 0;
    if (req.driverId != null) {
      final d = await Rider.db.findById(session, req.driverId!);
      if (d != null) driverCard = await Trips.card(session, d);
    } else if (status == LivePool.searching) {
      nearby = await _countEligible(session, req, rider, now);
    }
    return LivePoolView(
      request: req,
      secondsLeft: LivePool.secondsLeft(req, now),
      driver: driverCard,
      driversNearby: nearby,
      transit: Transit.options(req.fromLat, req.fromLng, req.toLat, req.toLng),
      pickupKm: pickupKm,
      nightRule: LivePool.isNight(now),
    );
  }

  Future<int> _countEligible(
    Session session,
    LiveRequest req,
    Rider rider,
    DateTime now,
  ) async {
    final plans = await CommutePlan.db.find(
      session,
      where: (t) =>
          t.active.equals(true) &
          t.role.equals(PlanRole.offering) &
          t.riderId.notEquals(rider.id!),
    );
    if (plans.isEmpty) return 0;
    final ids = plans.map((p) => p.riderId).toSet();
    final drivers = {
      for (final d in await Rider.db.find(
        session,
        where: (t) => t.id.inSet(ids),
      ))
        d.id!: d,
    };
    final profiles = {
      for (final p in await DriverProfile.db.find(
        session,
        where: (t) => t.riderId.inSet(ids),
      ))
        p.riderId: p,
    };
    final found = <int>{};
    for (final p in plans) {
      final d = drivers[p.riderId];
      if (d == null || found.contains(d.id)) continue;
      final km = LivePool.eligible(
        req: req,
        rider: rider,
        plan: p,
        driver: d,
        profile: profiles[d.id],
        nowUtc: now,
      );
      if (km != null) found.add(d.id!);
    }
    return found.length;
  }
}
