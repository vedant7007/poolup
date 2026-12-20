import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../core/errors.dart';
import '../core/notify/sos_alert.dart';
import '../core/notify/twilio_client.dart';
import '../core/ride_engine.dart';
import '../core/safety.dart';
import '../core/trips.dart';
import '../generated/protocol.dart';

/// Safety: SOS, emergency contacts, live trip share, speed pings, driver
/// cards and the invite screen.
class SafetyEndpoint extends Endpoint {
  Future<List<EmergencyContact>> contacts(Session session, int riderId) =>
      EmergencyContact.db.find(
        session,
        where: (t) => t.riderId.equals(riderId),
        orderBy: (t) => t.id,
      );

  /// Adds an emergency contact. At most 3 per rider; same phone twice is
  /// rejected.
  Future<List<EmergencyContact>> addContact(
    Session session,
    int riderId,
    String name,
    String phone,
    String? relation,
  ) async {
    final rider = await Rider.db.findById(session, riderId);
    if (rider == null) throw notFound('Rider not found');
    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 60) {
      throw invalid('Enter a name');
    }
    final p = Safety.cleanPhone(phone);
    if (p == null) throw invalid('Enter a 10 digit mobile number');
    if (p == rider.phone) throw invalid('Add someone other than yourself');
    final existing = await contacts(session, riderId);
    if (existing.length >= Safety.maxContacts) {
      throw notAllowed('You can add up to ${Safety.maxContacts} contacts');
    }
    if (existing.any((c) => c.phone == p)) {
      throw invalid('This number is already a contact');
    }
    final rel = relation?.trim();
    await EmergencyContact.db.insertRow(
      session,
      EmergencyContact(
        riderId: riderId,
        name: cleanName,
        phone: p,
        relation: rel == null || rel.isEmpty ? null : rel,
      ),
    );
    return contacts(session, riderId);
  }

  Future<List<EmergencyContact>> removeContact(
    Session session,
    int riderId,
    int contactId,
  ) async {
    final c = await EmergencyContact.db.findById(session, contactId);
    if (c == null || c.riderId != riderId) throw notFound('Contact not found');
    await EmergencyContact.db.deleteRow(session, c);
    return contacts(session, riderId);
  }

  /// SOS on a trip ("ride:ID" or "live:ID"). Records the event, flags the
  /// trip, makes sure a share link exists, and returns who to call. The
  /// app shows call buttons; it never dials by itself.
  Future<SosResult> sos(
    Session session,
    int riderId,
    String tripKey,
    double lat,
    double lng,
  ) async {
    final rider = await Rider.db.findById(session, riderId);
    if (rider == null) throw notFound('Rider not found');
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      throw invalid('Invalid location');
    }
    final trip = await Trips.load(session, tripKey);
    if (!trip.involves(riderId)) throw notAllowed('Not your trip');
    final event = await SosEvent.db.insertRow(
      session,
      SosEvent(
        tripKey: tripKey,
        riderId: riderId,
        lat: lat,
        lng: lng,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    final s = await _safety(session, trip);
    await TripSafety.db.updateRow(
      session,
      s.copyWith(flagged: true, sosCount: s.sosCount + 1),
    );
    final share = await Trips.ensureShare(session, tripKey, riderId);
    session.log(
      'SOS rider=$riderId trip=$tripKey at $lat,$lng',
      level: LogLevel.warning,
    );
    final people = await contacts(session, riderId);
    final alerted = await alertFamily(
      session,
      rider,
      people,
      s,
      lat,
      lng,
      share.token,
    );
    return SosResult(
      event: event,
      contacts: people,
      helplines: Safety.helplinesFor(rider.gender),
      shareToken: share.token,
      alerted: alerted,
    );
  }

  /// Share link token for a live trip. The plain JSON view is served at
  /// GET /share?token=... and stops working when the trip ends.
  Future<TripShare> shareTrip(
    Session session,
    int riderId,
    String tripKey,
  ) async {
    final trip = await Trips.load(session, tripKey);
    if (!trip.involves(riderId)) throw notAllowed('Not your trip');
    if (trip.ended) throw notAllowed('This trip has ended');
    return Trips.ensureShare(session, tripKey, riderId);
  }

  Future<void> stopShare(Session session, int riderId, String token) async {
    final s = await TripShare.db.findFirstRow(
      session,
      where: (t) => t.token.equals(token),
    );
    if (s == null || s.riderId != riderId) throw notFound('Link not found');
    await TripShare.db.updateRow(session, s.copyWith(active: false));
  }

  /// Driver app sends position and speed every few seconds. Over 80 km/h
  /// for more than 10 s counts as one overspeed event and lowers the
  /// driver's safety score.
  Future<TripSafety> ping(
    Session session,
    int driverId,
    String tripKey,
    double lat,
    double lng,
    double speedKmh,
  ) async {
    final trip = await Trips.load(session, tripKey);
    if (trip.driverId != driverId) throw notAllowed('Not your trip');
    if (trip.ended) throw notAllowed('This trip has ended');
    final s = await _safety(session, trip);
    final r = Safety.applyPing(
      s,
      lat: lat,
      lng: lng,
      speedKmh: speedKmh,
      at: DateTime.now().toUtc(),
    );
    final saved = await TripSafety.db.updateRow(session, r.state);
    final p =
        await Trips.profileOf(session, driverId) ??
        await DriverProfile.db.insertRow(
          session,
          DriverProfile(riderId: driverId),
        );
    await DriverProfile.db.updateRow(
      session,
      p.copyWith(
        safetyScore: r.newEvent ? Safety.penalise(p.safetyScore) : null,
        overspeedEvents: r.newEvent ? p.overspeedEvents + 1 : null,
        maxSpeedKmh: saved.maxSpeedKmh > p.maxSpeedKmh
            ? saved.maxSpeedKmh
            : null,
      ),
    );
    return saved;
  }

  /// Current safety state of a trip (for the rider screen).
  Future<TripSafety?> tripSafety(
    Session session,
    int riderId,
    String tripKey,
  ) async {
    final trip = await Trips.load(session, tripKey);
    if (!trip.involves(riderId)) throw notAllowed('Not your trip');
    return TripSafety.db.findFirstRow(
      session,
      where: (t) => t.tripKey.equals(tripKey),
    );
  }

  Future<DriverCard> driverCard(Session session, int driverId) async {
    final d = await Rider.db.findById(session, driverId);
    if (d == null) throw notFound('Rider not found');
    return Trips.card(session, d);
  }

  /// Invite screen: referral code, share text and progress. Rewards are
  /// PoolPoints for both people, never cash.
  Future<InviteInfo> invite(Session session, int riderId) async {
    final r = await Rider.db.findById(session, riderId);
    if (r == null) throw notFound('Rider not found');
    final joined = await Rider.db.find(
      session,
      where: (t) => t.referredById.equals(riderId),
      orderBy: (t) => t.createdAt,
    );
    return InviteInfo(
      code: r.referralCode,
      shareText: Safety.inviteText(r.name, r.referralCode),
      joined: joined.length,
      goal: Safety.inviteGoal,
      pointsEach: Safety.invitePoints,
      firstRideFuelShareFree: true,
      joinedNames: [for (final j in joined) j.name.split(' ').first],
    );
  }

  /// "with driver Sai Teja, silver Maruti Baleno TS09 AB 1234" for the
  /// SOS text: the trip's driver, else the rider's daily crew driver.
  Future<String?> _rideDetails(
    Session session,
    Rider rider,
    TripSafety? safety,
  ) async {
    try {
      int? driverId;
      if (safety != null) {
        driverId = (await Trips.load(session, safety.tripKey)).driverId;
      }
      driverId ??= (await RideEngine.activeCrewFor(session, rider.id!))
          ?.driverId;
      if (driverId == null) return null;
      final d = await Rider.db.findById(session, driverId);
      if (d == null) return null;
      final card = await Trips.card(session, d);
      final car = [
        card.vehicleColour,
        card.vehicleMake,
        card.vehicleModel,
      ].whereType<String>().where((x) => x.trim().isNotEmpty).join(' ');
      final who = driverId == rider.id
          ? '${rider.name.split(' ').first} is driving'
          : 'with driver ${card.name}';
      final parts = [
        who,
        if (car.isNotEmpty) car,
        if ((card.plateNumber ?? '').isNotEmpty) 'number ${card.plateNumber}',
        'driver phone ${Phones.e164(d.phone) ?? d.phone}',
      ];
      return parts.join(', ');
    } catch (e) {
      session.log('SOS ride details failed: $e', level: LogLevel.warning);
      return null;
    }
  }

  /// SMS + WhatsApp to every contact and a voice call to the first one.
  /// Waits at most [SosAlert.waitBudget] so the SOS answer is never held
  /// up; slower sends finish in the background. Never throws.
  Future<List<String>> alertFamily(
    Session session,
    Rider rider,
    List<EmergencyContact> people,
    TripSafety? safety,
    double lat,
    double lng,
    String shareToken,
  ) async {
    if (people.isEmpty) return const [];
    try {
      final client = TwilioClient(
        TwilioConfig.fromPasswords(session.passwords),
        log: (m) => stdout.writeln('[sos] $m'),
      );
      if (!client.config.hasAccount) {
        session.log('SOS: Twilio not configured, family not messaged');
        return const [];
      }
      final (aLat, aLng) = safety == null
          ? (lat, lng)
          : SosAlert.bestPosition(lat, lng, safety);
      final details = await _rideDetails(session, rider, safety);
      final sending = SosAlert.send(
        client,
        rider: rider,
        contacts: people,
        lat: aLat,
        lng: aLng,
        shareToken: shareToken,
        rideDetails: details,
      );
      final done = await sending.timeout(
        SosAlert.waitBudget,
        onTimeout: () {
          unawaited(
            sending.then(
              (r) => stdout.writeln('[sos] late alerts: ${r.join('; ')}'),
            ),
          );
          return const ['Family alerts are being sent'];
        },
      );
      session.log('SOS alerts: ${done.join('; ')}', level: LogLevel.warning);
      return done;
    } catch (e) {
      session.log('SOS alerts failed: $e', level: LogLevel.error);
      return const [];
    }
  }

  Future<TripSafety> _safety(Session session, TripInfo trip) async {
    final s = await TripSafety.db.findFirstRow(
      session,
      where: (t) => t.tripKey.equals(trip.key),
    );
    if (s != null) return s;
    return TripSafety.db.insertRow(
      session,
      TripSafety(tripKey: trip.key, driverId: trip.driverId),
    );
  }
}
