import 'dart:async';
import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../../core/trips.dart';
import '../../generated/protocol.dart';

/// GET /share?token=... : read-only live trip view as plain JSON for the
/// people a rider shares the trip with. Returns 404 once the trip ends.
class ShareRoute extends Route {
  ShareRoute() : super(methods: {Method.get});

  @override
  FutureOr<Result> handleCall(Session session, Request request) async {
    final token = request.url.queryParameters['token'] ?? '';
    if (token.isEmpty || token.length > 64) return _json({'ok': false}, 404);
    final share = await TripShare.db.findFirstRow(
      session,
      where: (t) => t.token.equals(token),
    );
    if (share == null || !share.active) {
      return _json({'ok': false, 'error': 'link expired'}, 404);
    }
    final TripInfo trip;
    try {
      trip = await Trips.load(session, share.tripKey);
    } catch (_) {
      return _json({'ok': false, 'error': 'link expired'}, 404);
    }
    if (trip.ended) {
      await TripShare.db.updateRow(session, share.copyWith(active: false));
      return _json({'ok': false, 'error': 'trip ended'}, 404);
    }
    final rider = await Rider.db.findById(session, share.riderId);
    final driver = trip.driverId < 0
        ? null
        : await Rider.db.findById(session, trip.driverId);
    final card = driver == null ? null : await Trips.card(session, driver);
    final safety = await TripSafety.db.findFirstRow(
      session,
      where: (t) => t.tripKey.equals(share.tripKey),
    );
    return _json({
      'ok': true,
      'rider': rider?.name.split(' ').first,
      'from': trip.fromLabel,
      'to': trip.toLabel,
      'driver': card == null
          ? null
          : {
              'name': card.name,
              'vehicle': card.vehicle.name,
              'make': card.vehicleMake,
              'model': card.vehicleModel,
              'colour': card.vehicleColour,
              'plate': card.plateNumber,
              'licenceVerified': card.licenceVerified,
              'orgVerified': card.orgVerified,
              'safetyScore': card.safetyScore,
            },
      'lastPosition': safety?.lastLat == null
          ? null
          : {
              'lat': safety!.lastLat,
              'lng': safety.lastLng,
              'speedKmh': safety.lastSpeedKmh,
              'at': safety.lastAt?.toIso8601String(),
            },
      'sos': (safety?.sosCount ?? 0) > 0,
    }, 200);
  }
}

Response _json(Object body, int status) {
  final b = Body.fromString(jsonEncode(body), mimeType: MimeType.json);
  return status == 200 ? Response.ok(body: b) : Response.notFound(body: b);
}
