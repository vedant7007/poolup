/// Tools the language model can call, as JSON schemas, and their
/// implementations on top of the existing endpoints and core logic.
library;

import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../../endpoints/live_endpoint.dart';
import '../../endpoints/safety_endpoint.dart';
import '../../endpoints/schedule_endpoint.dart';
import '../../generated/protocol.dart';
import '../geo.dart';
import '../live_pool.dart';
import '../matching.dart';
import '../ride_engine.dart';
import '../rules.dart';
import '../safety.dart';
import '../transit.dart';
import '../trips.dart';
import '../voice.dart';
import 'places.dart';

/// Per-turn state shared by the tools: who is asking, from where, and
/// what the app should do afterwards.
class ToolContext {
  final Session session;
  final Rider rider;
  final double? lat;
  final double? lng;
  final String channel;
  final DateTime nowUtc;

  String? action;
  String? actionArg;
  bool sosRaised = false;
  Map<String, dynamic>? sosResult;

  ToolContext({
    required this.session,
    required this.rider,
    required this.channel,
    required this.nowUtc,
    this.lat,
    this.lng,
  });

  int get riderId => rider.id!;
}

/// A problem the model should relay to the person in plain words.
class ToolProblem implements Exception {
  final String message;
  ToolProblem(this.message);
}

Map<String, dynamic> _obj(
  Map<String, dynamic> props, [
  List<String> required = const [],
]) => {'type': 'object', 'properties': props, 'required': required};

const _confirmed = {
  'type': 'boolean',
  'description':
      'true only after the person clearly said yes to this exact action',
};

Map<String, dynamic> _str(String d) => {'type': 'string', 'description': d};

const _placeHelp =
    'A Hyderabad place or landmark as the person said it, or "home", '
    '"work", or "current location"';

class AssistantTools {
  static const sideEffects = {
    'confirm_tomorrow',
    'request_live_ride',
    'cancel_live_ride',
    'accept_live_request',
    'schedule_trip',
    'add_emergency_contact',
  };

  static final List<Map<String, dynamic>> schemas = [
    {
      'name': 'my_profile',
      'description':
          "The person's profile: name, rider or driver, vehicle, saved home "
          'and work, reliability, PoolPoints, tier and streak.',
      'input_schema': _obj({}),
    },
    {
      'name': 'next_ride',
      'description':
          "The person's daily crew ride: crew, driver card, pickup and drop, "
          "departure time, next ride day, today's ride status and check-in "
          'PIN, and whether they confirmed tomorrow. Also the next scheduled '
          'one-time trip.',
      'input_schema': _obj({}),
    },
    {
      'name': 'confirm_tomorrow',
      'description':
          "Tell the crew whether the person is coming on tomorrow's ride. A "
          "driver saying no cancels tomorrow's ride for the crew.",
      'input_schema': _obj(
        {
          'coming': {
            'type': 'boolean',
            'description': 'true = coming, false = not coming',
          },
          'confirmed': _confirmed,
        },
        ['coming', 'confirmed'],
      ),
    },
    {
      'name': 'find_rides',
      'description':
          'Search for people driving (or, for a driver, riders going) the '
          'same way on a day and time. Returns the best 3 with name, vehicle, '
          'departure time, match score and estimated fuel share. Read only.',
      'input_schema': _obj(
        {
          'from': _str(_placeHelp),
          'to': _str(_placeHelp),
          'time': _str('Departure time as HH:MM 24 hour, or "now"'),
          'date': _str('YYYY-MM-DD, "today" or "tomorrow". Default today'),
          'role': {
            'type': 'string',
            'enum': ['seeking', 'offering'],
            'description':
                'seeking = needs a seat (default), offering = driver '
                'looking for riders',
          },
        },
        ['from', 'to', 'time'],
      ),
    },
    {
      'name': 'request_live_ride',
      'description':
          'Post a live ride request right now ("I need a ride now"). Drivers '
          'heading the same way see it for 20 minutes. Replaces any earlier '
          'open request.',
      'input_schema': _obj(
        {
          'from': _str(_placeHelp),
          'to': _str(_placeHelp),
          'confirmed': _confirmed,
        },
        ['from', 'to', 'confirmed'],
      ),
    },
    {
      'name': 'live_status',
      'description':
          "The person's current live ride request: searching, accepted, "
          'expired or cancelled; minutes left; the accepted driver card '
          '(name, vehicle, colour, plate, verification, rating), ETA and fuel '
          'share. For drivers, also the live rider they are picking up.',
      'input_schema': _obj({}),
    },
    {
      'name': 'cancel_live_ride',
      'description': "Cancel the person's current live ride request.",
      'input_schema': _obj({'confirmed': _confirmed}, ['confirmed']),
    },
    {
      'name': 'driver_open_requests',
      'description':
          'For drivers: riders waiting right now whose route fits one of the '
          "driver's routes, with request id, pickup detour and fuel share.",
      'input_schema': _obj({}),
    },
    {
      'name': 'accept_live_request',
      'description':
          'For drivers: accept a waiting rider by request id from '
          'driver_open_requests. First driver to accept gets it.',
      'input_schema': _obj(
        {
          'requestId': {'type': 'integer'},
          'confirmed': _confirmed,
        },
        ['requestId', 'confirmed'],
      ),
    },
    {
      'name': 'schedule_trip',
      'description':
          'Plan a one-time trip on a future day (up to 30 days ahead), as a '
          'rider needing a seat or a driver offering seats. Returns matching '
          'people found so far.',
      'input_schema': _obj(
        {
          'date': _str('YYYY-MM-DD, "today" or "tomorrow"'),
          'time': _str('Departure time as HH:MM 24 hour'),
          'from': _str(_placeHelp),
          'to': _str(_placeHelp),
          'role': {
            'type': 'string',
            'enum': ['seeking', 'offering'],
            'description':
                'seeking = needs a seat (default), offering = driving and '
                'offering seats',
          },
          'seats': {
            'type': 'integer',
            'description': 'Seats offered by a driver (1 to 4)',
          },
          'confirmed': _confirmed,
        },
        ['date', 'time', 'from', 'to', 'confirmed'],
      ),
    },
    {
      'name': 'my_scheduled_trips',
      'description':
          "The person's upcoming one-time trips with seat requests and who "
          'is riding.',
      'input_schema': _obj({}),
    },
    {
      'name': 'my_savings',
      'description':
          'Money saved by pooling, CO2 saved, km pooled, rides completed, '
          'points and streak.',
      'input_schema': _obj({}),
    },
    {
      'name': 'transit_options',
      'description':
          'Public transport fallback between two places: Hyderabad Metro, '
          'MMTS train and TSRTC bus, with approximate fare and time.',
      'input_schema': _obj(
        {
          'from': _str(_placeHelp),
          'to': _str(_placeHelp),
        },
        ['from', 'to'],
      ),
    },
    {
      'name': 'known_places',
      'description':
          'Hyderabad place names PoolUp knows, plus the saved home and work.',
      'input_schema': _obj({}),
    },
    {
      'name': 'share_trip',
      'description':
          'A live tracking link for the ride in progress, to send to family '
          'so they can follow the trip. Stops working when the trip ends.',
      'input_schema': _obj({}),
    },
    {
      'name': 'emergency_contacts',
      'description': "The person's emergency contacts (up to 3).",
      'input_schema': _obj({}),
    },
    {
      'name': 'add_emergency_contact',
      'description': 'Add an emergency contact (10 digit Indian mobile).',
      'input_schema': _obj(
        {
          'name': _str('Contact name'),
          'phone': _str('Mobile number, digits'),
          'relation': _str('Son, daughter, wife, friend...'),
          'confirmed': _confirmed,
        },
        ['name', 'phone', 'confirmed'],
      ),
    },
    {
      'name': 'raise_sos',
      'description':
          'EMERGENCY. Raise an SOS at once when the person may be in danger, '
          'hurt, harassed, followed, in an accident or unwell. Records the '
          'alert with location and trip, readies the trip share link, and '
          'returns emergency contacts and helplines. Do not ask first.',
      'input_schema': _obj({
        'note': _str('Short description of what is happening'),
      }),
    },
  ];

  /// Runs [name] and returns its result as JSON text. Never throws:
  /// problems come back as {"ok": false, "error": "..."} for the model to
  /// explain.
  static Future<String> run(
    ToolContext c,
    String name,
    Map<String, dynamic> input,
  ) async {
    Map<String, dynamic> out;
    try {
      if (sideEffects.contains(name) && input['confirmed'] != true) {
        out = {
          'ok': false,
          'needsConfirmation': true,
          'error':
              'Not done yet. Tell the person exactly what you will do and '
              'ask them to say yes first.',
        };
      } else {
        out = await _dispatch(c, name, input);
      }
    } on ToolProblem catch (e) {
      out = {'ok': false, 'error': e.message};
    } on PoolUpException catch (e) {
      out = {'ok': false, 'error': e.message};
    } catch (e, st) {
      c.session.log(
        'assistant tool $name failed: $e',
        level: LogLevel.error,
        stackTrace: st,
      );
      out = {
        'ok': false,
        'error': 'Could not do this right now because of a system problem.',
      };
    }
    return jsonEncode(out);
  }

  static Future<Map<String, dynamic>> _dispatch(
    ToolContext c,
    String name,
    Map<String, dynamic> i,
  ) => switch (name) {
    'my_profile' => _myProfile(c),
    'next_ride' => _nextRide(c),
    'confirm_tomorrow' => _confirmTomorrow(c, i),
    'find_rides' => _findRides(c, i),
    'request_live_ride' => _requestLive(c, i),
    'live_status' => _liveStatus(c),
    'cancel_live_ride' => _cancelLive(c),
    'driver_open_requests' => _openRequests(c),
    'accept_live_request' => _acceptLive(c, i),
    'schedule_trip' => _scheduleTrip(c, i),
    'my_scheduled_trips' => _myTrips(c),
    'my_savings' => _mySavings(c),
    'transit_options' => _transit(c, i),
    'known_places' => _knownPlaces(c),
    'share_trip' => _shareTrip(c),
    'emergency_contacts' => _contacts(c),
    'add_emergency_contact' => _addContact(c, i),
    'raise_sos' => raiseSos(c, note: i['note']?.toString()),
    _ => throw ToolProblem('Unknown tool $name'),
  };

  // ---------------------------------------------------------------- helpers

  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// "Monday 21 December".
  static String dayLabel(DateTime d) =>
      '${_dayNames[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

  /// Minutes after midnight from "08:30", "8:30 pm", "8 am", "18", or
  /// "now" (the current IST time). Null when not understood.
  static int? parseTime(String? raw, DateTime nowUtc) {
    if (raw == null) return null;
    final s = raw.toLowerCase().replaceAll('.', ':').trim();
    if (s == 'now' || s == 'abhi' || s == 'ippudu') {
      final n = LivePool.ist(nowUtc);
      return n.hour * 60 + n.minute;
    }
    final m = RegExp(
      r'^(\d{1,2})(?::(\d{2}))?\s*(am|pm|a m|p m)?$',
    ).firstMatch(s);
    if (m == null) return null;
    var h = int.parse(m[1]!);
    final min = int.parse(m[2] ?? '0');
    final ap = m[3]?.replaceAll(' ', '');
    if (min > 59 || h > 23) return null;
    if (ap != null) {
      if (h < 1 || h > 12) return null;
      if (ap == 'pm' && h != 12) h += 12;
      if (ap == 'am' && h == 12) h = 0;
    }
    return h * 60 + min;
  }

  /// IST calendar date (as UTC date-only) from "today", "tomorrow",
  /// "YYYY-MM-DD" or a weekday name (the next one, today included).
  static DateTime? parseDate(String? raw, DateTime nowUtc) {
    final today = Rules.todayIst(nowUtc);
    final s = (raw ?? 'today').toLowerCase().trim();
    if (s.isEmpty || s == 'today' || s == 'aaj' || s == 'ivala') return today;
    if (s == 'tomorrow' || s == 'kal' || s == 'repu') {
      return today.add(const Duration(days: 1));
    }
    final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(s);
    if (iso != null) {
      final y = int.parse(iso[1]!), mo = int.parse(iso[2]!);
      final d = int.parse(iso[3]!);
      if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
      final date = DateTime.utc(y, mo, d);
      if (date.month != mo) return null;
      return date;
    }
    if (s.length >= 3) {
      final idx = _dayNames.indexWhere((n) => n.toLowerCase().startsWith(s));
      if (idx >= 0) {
        final diff = (idx + 1 - today.weekday) % 7;
        return today.add(Duration(days: diff));
      }
    }
    return null;
  }

  static ResolvedPlace _place(ToolContext c, Object? raw, String what) {
    final q = raw?.toString() ?? '';
    final r = c.rider;
    final p = Places.resolve(
      q,
      homeLabel: r.homeLabel,
      homeLat: r.homeLat,
      homeLng: r.homeLng,
      workLabel: r.workLabel,
      workLat: r.workLat,
      workLng: r.workLng,
      lat: c.lat,
      lng: c.lng,
    );
    if (p != null) return p;
    if (q.trim().isEmpty) throw ToolProblem('Ask where the $what is.');
    if (Places.isHere(q)) {
      throw ToolProblem(
        'Their current location is not known. Ask for the area or a '
        'nearby landmark.',
      );
    }
    if (Places.isHome(q) || Places.isWork(q)) {
      throw ToolProblem(
        'No ${Places.isHome(q) ? 'home' : 'work'} place is saved. Ask for '
        'the area name.',
      );
    }
    throw ToolProblem(
      'Unknown place "$q" for the $what. Ask for a nearby well known area '
      'or landmark. Known areas include '
      '${Places.labels().take(12).join(', ')}.',
    );
  }

  static Map<String, dynamic> _card(DriverCard d) => {
    'name': d.name,
    'vehicle': d.vehicle.name,
    if (d.vehicleColour != null) 'colour': d.vehicleColour,
    if (d.vehicleMake != null) 'make': d.vehicleMake,
    if (d.vehicleModel != null) 'model': d.vehicleModel,
    if (d.plateNumber != null) 'plate': d.plateNumber,
    'licenceVerified': d.licenceVerified,
    'phoneVerified': d.phoneVerified,
    'orgVerified': d.orgVerified,
    if (d.orgName != null) 'organisation': d.orgName,
    if (d.ratingCount > 0) 'rating': d.rating,
    'ratingCount': d.ratingCount,
    'totalRides': d.totalRides,
    'safetyScore': d.safetyScore,
    'reliability': d.reliability,
  };

  /// Public link for a trip share token. The `publicShareBaseUrl`
  /// password overrides the web server address from the config.
  static String shareUrl(Session s, String token) {
    final override = s.passwords['publicShareBaseUrl'];
    if (override != null && override.isNotEmpty) {
      final base = override.endsWith('/')
          ? override.substring(0, override.length - 1)
          : override;
      return '$base/share?token=$token';
    }
    final cfg = s.serverpod.config.webServer ?? s.serverpod.config.apiServer;
    final defaultPort =
        (cfg.publicScheme == 'https' && cfg.publicPort == 443) ||
        (cfg.publicScheme == 'http' && cfg.publicPort == 80);
    final port = defaultPort ? '' : ':${cfg.publicPort}';
    return '${cfg.publicScheme}://${cfg.publicHost}$port/share?token=$token';
  }

  /// The trip in progress for this person: an accepted live ride (as
  /// rider or driver) from the last 2 hours, else today's crew ride that
  /// has not finished.
  static Future<String?> currentTripKey(ToolContext c) async {
    final s = c.session;
    final id = c.riderId;
    final since = c.nowUtc.subtract(const Duration(hours: 2));
    final live = await LiveRequest.db.findFirstRow(
      s,
      where: (t) =>
          (t.riderId.equals(id) | t.driverId.equals(id)) &
          t.status.equals(LivePool.accepted) &
          (t.createdAt > since),
      orderBy: (t) => t.id.desc(),
    );
    if (live != null) return Safety.tripKeyForLive(live.id!);
    final crew = await RideEngine.activeCrewFor(s, id);
    if (crew == null) return null;
    final ride = await Ride.db.findFirstRow(
      s,
      where: (t) =>
          t.crewId.equals(crew.id!) & t.date.equals(Rules.todayIst(c.nowUtc)),
    );
    if (ride == null) return null;
    if (ride.status == RideStatus.completed ||
        ride.status == RideStatus.cancelled) {
      return null;
    }
    return Safety.tripKeyForRide(ride.id!);
  }

  // ------------------------------------------------------------------ tools

  static Future<Map<String, dynamic>> _myProfile(ToolContext c) async {
    final r = c.rider;
    final p = await Trips.profileOf(c.session, c.riderId);
    return {
      'ok': true,
      'name': r.name,
      'canDrive': r.vehicle != VehicleType.none,
      'vehicle': r.vehicle.name,
      if (p?.vehicleMake != null) 'vehicleMake': p!.vehicleMake,
      if (p?.vehicleModel != null) 'vehicleModel': p!.vehicleModel,
      if (p?.vehicleColour != null) 'vehicleColour': p!.vehicleColour,
      if (p?.plateNumber != null) 'plate': p!.plateNumber,
      'home': r.homeLabel,
      'work': r.workLabel,
      'reliability': r.reliability,
      'points': r.points,
      'tier': Rules.tier(r.lifetimePoints),
      'currentStreakDays': r.currentStreak,
      'bestStreakDays': r.bestStreak,
      'ridesCompleted': r.ridesCompleted,
      'womenOnly': r.womenOnly,
      'verifiedOnly': r.verifiedOnly,
      'orgVerified': r.orgVerified,
    };
  }

  static Future<Map<String, dynamic>> _nextRide(ToolContext c) async {
    final s = c.session;
    final id = c.riderId;
    final nextTrip = await _myTripsList(c, limit: 1);
    final crew = await RideEngine.activeCrewFor(s, id);
    if (crew == null) {
      return {
        'ok': true,
        'hasCrew': false,
        'note': 'No daily crew yet.',
        if (nextTrip.isNotEmpty) 'nextScheduledTrip': nextTrip.first,
      };
    }
    final plan = await CommutePlan.db.findById(s, crew.planId);
    if (plan == null) throw ToolProblem('Crew route not found');
    final iDrive = crew.driverId == id;
    final driver = await Rider.db.findById(s, crew.driverId);
    final today = Rules.todayIst(c.nowUtc);
    final tomorrow = today.add(const Duration(days: 1));
    final todayRide = await Ride.db.findFirstRow(
      s,
      where: (t) => t.crewId.equals(crew.id!) & t.date.equals(today),
    );
    final tomorrowRide = await Ride.db.findFirstRow(
      s,
      where: (t) => t.crewId.equals(crew.id!) & t.date.equals(tomorrow),
    );
    final nowIst = LivePool.ist(c.nowUtc);
    final nowMin = nowIst.hour * 60 + nowIst.minute;
    final todayActive =
        todayRide != null &&
        (todayRide.status == RideStatus.scheduled ||
            todayRide.status == RideStatus.inProgress);
    DateTime? next;
    for (var off = 0; off < 8; off++) {
      final d = today.add(Duration(days: off));
      if (!plan.days.contains(d.weekday)) continue;
      if (off == 0) {
        if (todayRide != null && !todayActive) continue;
        if (!todayActive && plan.departMinutes < nowMin - 60) continue;
      }
      next = d;
      break;
    }

    final members = crew.memberIds.isEmpty
        ? <Rider>[]
        : await Rider.db.find(
            s,
            where: (t) => t.id.inSet(crew.memberIds.toSet()),
          );
    final todayMember = todayRide == null || iDrive
        ? null
        : await RideEngine.memberRow(s, todayRide.id!, id);
    final tomorrowMember = tomorrowRide == null || iDrive
        ? null
        : await RideEngine.memberRow(s, tomorrowRide.id!, id);
    String yourStatus(Ride? r, RideMember? m) {
      if (iDrive) {
        return r?.status == RideStatus.cancelled ? 'cancelled' : 'driving';
      }
      return m?.status.name ?? 'not confirmed yet';
    }

    final ridesTomorrow = plan.days.contains(tomorrow.weekday);
    return {
      'ok': true,
      'hasCrew': true,
      'crewName': crew.name,
      'youAreTheDriver': iDrive,
      if (!iDrive && driver != null)
        'driver': _card(await Trips.card(s, driver)),
      'pickup': plan.pickupLabel,
      'drop': plan.dropLabel,
      'departTime': Voice.formatDepart(plan.departMinutes),
      'rideDays': [for (final d in plan.days) _dayNames[d - 1]],
      'members': [for (final m in members) m.name.split(' ').first],
      if (next != null)
        'nextRideDay': next == today
            ? 'today'
            : next == tomorrow
            ? 'tomorrow'
            : dayLabel(next),
      if (todayRide != null)
        'today': {
          'status': todayRide.status.name,
          if (todayActive) 'checkInPin': todayRide.pin,
          if (todayRide.perHead > 0)
            'fuelShareRupees': todayRide.perHead.round(),
          'yourStatus': yourStatus(todayRide, todayMember),
        },
      'ridesTomorrow': ridesTomorrow,
      if (ridesTomorrow)
        'tomorrow': {
          'status': tomorrowRide?.status.name ?? 'scheduled',
          'yourStatus': yourStatus(tomorrowRide, tomorrowMember),
        },
      if (nextTrip.isNotEmpty) 'nextScheduledTrip': nextTrip.first,
    };
  }

  static Future<Map<String, dynamic>> _confirmTomorrow(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final coming = i['coming'];
    if (coming is! bool) throw ToolProblem('Ask if they are coming or not');
    final crew = await RideEngine.activeCrewFor(c.session, c.riderId);
    if (crew == null) throw ToolProblem('They are not in a daily crew yet.');
    final m = await RideEngine.confirmTomorrow(
      c.session,
      c.riderId,
      coming,
      'assistant_${c.channel}',
    );
    c.action = 'open_ride';
    return {
      'ok': true,
      'coming': coming,
      'status': m.status.name,
      'crewName': crew.name,
      if (crew.driverId == c.riderId && !coming)
        'note': "As the driver, tomorrow's crew ride is now cancelled.",
    };
  }

  static Future<Map<String, dynamic>> _findRides(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final from = _place(c, i['from'], 'pickup');
    final to = _place(c, i['to'], 'destination');
    if (haversineKm(from.lat, from.lng, to.lat, to.lng) < 0.5) {
      throw ToolProblem('Pickup and destination are the same place.');
    }
    final date = parseDate(i['date']?.toString(), c.nowUtc);
    if (date == null) throw ToolProblem('Ask which day.');
    final minutes = parseTime(i['time']?.toString(), c.nowUtc);
    if (minutes == null) throw ToolProblem('Ask what time.');
    final offering =
        i['role'] == 'offering' && c.rider.vehicle != VehicleType.none;
    final base = CommutePlan(
      riderId: c.riderId,
      role: offering ? PlanRole.offering : PlanRole.seeking,
      type: PlanType.daily,
      vehicle: offering ? c.rider.vehicle : VehicleType.none,
      seats: offering && c.rider.vehicle == VehicleType.car ? 3 : 1,
      pickupLabel: from.label,
      pickupLat: from.lat,
      pickupLng: from.lng,
      dropLabel: to.label,
      dropLat: to.lat,
      dropLng: to.lng,
      departMinutes: minutes,
      flexMinutes: 30,
      days: [date.weekday],
      distanceKm: roadKm(from.lat, from.lng, to.lat, to.lng),
    );
    final daily = await Matching.findMatches(c.session, base, limit: 10);
    final once = await Matching.findMatches(
      c.session,
      base.copyWith(type: PlanType.oneTime, oneTimeDate: date),
      limit: 10,
    );
    final seen = <int>{};
    final all = [
      for (final m in [...daily, ...once])
        if (seen.add(m.plan.id ?? -m.rider.id!)) m,
    ]..sort((a, b) => b.score.compareTo(a.score));
    final top = all.take(3).toList();
    return {
      'ok': true,
      'from': from.label,
      'to': to.label,
      'day': dayLabel(date),
      'time': Voice.formatDepart(minutes),
      'found': top.length,
      'matches': [
        for (final m in top)
          {
            'name': m.rider.name,
            'role': m.plan.role == PlanRole.offering ? 'driver' : 'rider',
            'vehicle': m.plan.vehicle.name,
            'departTime': Voice.formatDepart(m.plan.departMinutes),
            'from': m.plan.pickupLabel,
            'to': m.plan.dropLabel,
            'kind': m.plan.type == PlanType.daily
                ? 'daily commute'
                : 'one-time trip',
            'matchScore': m.score,
            'estFuelShareRupees': m.estShare.round(),
            'pickupKmFromYou': m.pickupKm,
            'sameOrganisation': m.sameOrg,
            'reliability': m.rider.reliability,
            'verified': m.rider.orgVerified,
          },
      ],
      if (top.isEmpty) 'transit': _transitJson(from, to).take(2).toList(),
      if (top.isEmpty)
        'note':
            'Nobody matches yet. Offer a live request (if now) or scheduling '
            'the trip so drivers can find them, or the transit options.',
    };
  }

  static List<Map<String, dynamic>> _transitJson(
    ResolvedPlace from,
    ResolvedPlace to,
  ) => [
    for (final o in Transit.options(from.lat, from.lng, to.lat, to.lng))
      {
        'mode': o.mode,
        'title': o.title,
        'detail': o.detail,
        'approxFareRupees': o.approxFare.round(),
        'approxMinutes': o.approxMinutes,
        'walkKm': o.walkKm,
      },
  ];

  static List<Map<String, dynamic>> _briefTransit(List<TransitOption> l) => [
    for (final o in l.take(2))
      {
        'title': o.title,
        'approxFareRupees': o.approxFare.round(),
        'approxMinutes': o.approxMinutes,
      },
  ];

  static Future<Map<String, dynamic>> _requestLive(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final from = _place(c, i['from'], 'pickup');
    final to = _place(c, i['to'], 'destination');
    if (haversineKm(from.lat, from.lng, to.lat, to.lng) < 0.5) {
      throw ToolProblem('Pickup and destination are the same place.');
    }
    final v = await LiveEndpoint().requestNow(
      c.session,
      c.riderId,
      from.label,
      from.lat,
      from.lng,
      to.label,
      to.lat,
      to.lng,
    );
    c.action = 'open_live';
    c.actionArg = '${v.request.id}';
    return {
      'ok': true,
      'status': v.request.status,
      'from': v.request.fromLabel,
      'to': v.request.toLabel,
      'minutesOpen': (v.secondsLeft / 60).ceil(),
      'driversNearbyNow': v.driversNearby,
      'nightRuleVerifiedOnly': v.nightRule,
      'transitIfNobodyAccepts': _briefTransit(v.transit),
    };
  }

  static Future<Map<String, dynamic>> _liveStatus(ToolContext c) async {
    final v = await LiveEndpoint().current(c.session, c.riderId);
    final driving = c.rider.vehicle == VehicleType.none
        ? null
        : await LiveEndpoint().driving(c.session, c.riderId);
    if (v == null && driving == null) {
      return {'ok': true, 'hasLiveRide': false};
    }
    if (v != null && v.request.status == LivePool.accepted) {
      c.action = 'open_live';
      c.actionArg = '${v.request.id}';
    }
    return {
      'ok': true,
      'hasLiveRide': v != null,
      if (v != null) ...{
        'status': v.request.status,
        'from': v.request.fromLabel,
        'to': v.request.toLabel,
        if (v.secondsLeft > 0) 'minutesLeft': (v.secondsLeft / 60).ceil(),
        if (v.request.status == LivePool.searching)
          'driversNearbyNow': v.driversNearby,
        if (v.driver != null) 'driver': _card(v.driver!),
        if (v.request.etaMinutes != null)
          'driverEtaMinutes': v.request.etaMinutes,
        if (v.request.estShare > 0)
          'estFuelShareRupees': v.request.estShare.round(),
        'tripShareLinkActive': v.request.shareToken != null,
        if (v.request.status == LivePool.expired ||
            v.request.status == LivePool.searching)
          'transit': _briefTransit(v.transit),
      },
      if (driving != null)
        'youAreDriving': {
          'requestId': driving.request.id,
          if (driving.rider != null) 'riderName': driving.rider!.name,
          'pickup': driving.request.fromLabel,
          'to': driving.request.toLabel,
          'estFuelShareRupees': driving.request.estShare.round(),
        },
    };
  }

  static Future<Map<String, dynamic>> _cancelLive(ToolContext c) async {
    final v = await LiveEndpoint().current(c.session, c.riderId);
    if (v == null ||
        (v.request.status != LivePool.searching &&
            v.request.status != LivePool.accepted)) {
      throw ToolProblem('There is no open live ride request to cancel.');
    }
    final done = await LiveEndpoint().cancel(
      c.session,
      c.riderId,
      v.request.id!,
    );
    return {
      'ok': true,
      'status': done.request.status,
      'from': done.request.fromLabel,
      'to': done.request.toLabel,
    };
  }

  static Future<Map<String, dynamic>> _openRequests(ToolContext c) async {
    if (c.rider.vehicle == VehicleType.none) {
      throw ToolProblem('Only drivers with a bike or car can see requests.');
    }
    final list = await LiveEndpoint().openForDriver(c.session, c.riderId);
    return {
      'ok': true,
      'count': list.length,
      'requests': [
        for (final v in list.take(5))
          {
            'requestId': v.request.id,
            if (v.rider != null) 'riderName': v.rider!.name,
            if (v.rider != null) 'riderVerified': v.rider!.orgVerified,
            'from': v.request.fromLabel,
            'to': v.request.toLabel,
            'pickupDetourKm': v.pickupKm,
            'estFuelShareRupees': v.request.estShare.round(),
            'minutesLeft': (v.secondsLeft / 60).ceil(),
          },
      ],
      if (list.isEmpty)
        'note':
            'Requests only show when the driver has an offering route that '
            'fits and is leaving within 30 minutes or has driving now on.',
    };
  }

  static Future<Map<String, dynamic>> _acceptLive(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final id = i['requestId'];
    final reqId = id is int ? id : int.tryParse('$id');
    if (reqId == null) throw ToolProblem('Which request? Check open requests');
    final v = await LiveEndpoint().accept(c.session, c.riderId, reqId);
    c.action = 'open_live';
    c.actionArg = '$reqId';
    return {
      'ok': true,
      'status': v.request.status,
      if (v.rider != null) 'riderName': v.rider!.name,
      'pickup': v.request.fromLabel,
      'to': v.request.toLabel,
      'pickupDetourKm': v.pickupKm,
      if (v.request.etaMinutes != null) 'etaMinutes': v.request.etaMinutes,
      'estFuelShareRupees': v.request.estShare.round(),
    };
  }

  static Future<Map<String, dynamic>> _scheduleTrip(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final from = _place(c, i['from'], 'pickup');
    final to = _place(c, i['to'], 'destination');
    final date = parseDate(i['date']?.toString(), c.nowUtc);
    if (date == null) throw ToolProblem('Ask which day.');
    final minutes = parseTime(i['time']?.toString(), c.nowUtc);
    if (minutes == null) throw ToolProblem('Ask what time.');
    if (date == Rules.todayIst(c.nowUtc)) {
      final n = LivePool.ist(c.nowUtc);
      if (minutes < n.hour * 60 + n.minute) {
        throw ToolProblem('That time today has already passed.');
      }
    }
    final offering = i['role'] == 'offering';
    if (offering && c.rider.vehicle == VehicleType.none) {
      throw ToolProblem('They have no vehicle saved, so they can only ride.');
    }
    final seatsIn = i['seats'];
    final seats = seatsIn is int ? seatsIn : int.tryParse('$seatsIn') ?? 1;
    final saved = await ScheduleEndpoint().saveTrip(
      c.session,
      CommutePlan(
        riderId: c.riderId,
        role: offering ? PlanRole.offering : PlanRole.seeking,
        type: PlanType.oneTime,
        vehicle: offering ? c.rider.vehicle : VehicleType.none,
        seats: offering ? seats : 1,
        pickupLabel: from.label,
        pickupLat: from.lat,
        pickupLng: from.lng,
        dropLabel: to.label,
        dropLat: to.lat,
        dropLng: to.lng,
        departMinutes: minutes,
        flexMinutes: 30,
        days: [date.weekday],
        oneTimeDate: date,
      ),
    );
    final matches = await ScheduleEndpoint().matches(c.session, saved.id!);
    c.action = 'open_schedule';
    c.actionArg = '${saved.id}';
    return {
      'ok': true,
      'tripId': saved.id,
      'day': dayLabel(date),
      'time': Voice.formatDepart(minutes),
      'from': from.label,
      'to': to.label,
      'role': offering ? 'driver offering seats' : 'rider needing a seat',
      'matchesFound': matches.length,
      'topMatches': [
        for (final m in matches.take(3))
          {
            'name': m.rider.name,
            'vehicle': m.plan.vehicle.name,
            'departTime': Voice.formatDepart(m.plan.departMinutes),
            'estFuelShareRupees': m.estShare.round(),
          },
      ],
      'note':
          'They can send a seat request to a match from the Schedule '
          'screen in the app.',
    };
  }

  static Future<List<Map<String, dynamic>>> _myTripsList(
    ToolContext c, {
    int limit = 5,
  }) async {
    final list = await ScheduleEndpoint().upcoming(c.session, c.riderId);
    return [
      for (final t in list.take(limit))
        {
          'tripId': t.plan.id,
          'day': dayLabel(t.plan.oneTimeDate!),
          'time': Voice.formatDepart(t.plan.departMinutes),
          'from': t.plan.pickupLabel,
          'to': t.plan.dropLabel,
          'role': t.plan.role == PlanRole.offering
              ? 'driver offering ${t.plan.seats} seats'
              : 'rider needing a seat',
          'seatsTaken': t.seatsTaken,
          'requests': [
            for (final r in t.requests)
              {
                'with': r.requesterId == c.riderId
                    ? r.ownerName
                    : r.requesterName,
                'status': r.status,
                'sentByYou': r.requesterId == c.riderId,
              },
          ],
        },
    ];
  }

  static Future<Map<String, dynamic>> _myTrips(ToolContext c) async {
    final trips = await _myTripsList(c);
    return {'ok': true, 'count': trips.length, 'trips': trips};
  }

  static Future<Map<String, dynamic>> _mySavings(ToolContext c) async {
    final r = await Rider.db.findById(c.session, c.riderId) ?? c.rider;
    c.action = 'open_rewards';
    return {
      'ok': true,
      'ridesCompleted': r.ridesCompleted,
      'moneySavedRupees': r.moneySaved.round(),
      'co2SavedKg': round2(r.co2SavedKg),
      'kmPooled': r.kmPooled.round(),
      'points': r.points,
      'tier': Rules.tier(r.lifetimePoints),
      'currentStreakDays': r.currentStreak,
    };
  }

  static Future<Map<String, dynamic>> _transit(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final from = _place(c, i['from'], 'start');
    final to = _place(c, i['to'], 'destination');
    return {
      'ok': true,
      'from': from.label,
      'to': to.label,
      'options': _transitJson(from, to).take(3).toList(),
      'note': 'Fares and times are approximate.',
    };
  }

  static Future<Map<String, dynamic>> _knownPlaces(ToolContext c) async => {
    'ok': true,
    'places': Places.labels(),
    'home': c.rider.homeLabel,
    'work': c.rider.workLabel,
    'currentLocationKnown': c.lat != null && c.lng != null,
  };

  static Future<Map<String, dynamic>> _shareTrip(ToolContext c) async {
    final key = await currentTripKey(c);
    if (key == null) {
      throw ToolProblem(
        'No ride is in progress right now, so there is nothing to share yet.',
      );
    }
    final share = await SafetyEndpoint().shareTrip(c.session, c.riderId, key);
    final trip = await Trips.load(c.session, key);
    return {
      'ok': true,
      'link': shareUrl(c.session, share.token),
      'from': trip.fromLabel,
      'to': trip.toLabel,
      'note': 'The link stops working when the trip ends.',
    };
  }

  static String _maskTail(String phone) =>
      phone.length <= 4 ? phone : 'ending ${phone.substring(phone.length - 4)}';

  static Future<Map<String, dynamic>> _contacts(ToolContext c) async {
    final list = await SafetyEndpoint().contacts(c.session, c.riderId);
    return {
      'ok': true,
      'count': list.length,
      'max': Safety.maxContacts,
      'contacts': [
        for (final e in list)
          {
            'name': e.name,
            if (e.relation != null) 'relation': e.relation,
            'phone': _maskTail(e.phone),
          },
      ],
    };
  }

  static Future<Map<String, dynamic>> _addContact(
    ToolContext c,
    Map<String, dynamic> i,
  ) async {
    final list = await SafetyEndpoint().addContact(
      c.session,
      c.riderId,
      '${i['name'] ?? ''}',
      '${i['phone'] ?? ''}',
      i['relation']?.toString(),
    );
    return {
      'ok': true,
      'count': list.length,
      'contacts': [for (final e in list) e.name],
    };
  }

  /// Raises an SOS. On a trip it goes through [SafetyEndpoint.sos] (event,
  /// trip flag, share link). With no trip in progress the event is still
  /// recorded, with trip key "none". Safe to call twice in one turn.
  static Future<Map<String, dynamic>> raiseSos(
    ToolContext c, {
    String? note,
  }) async {
    if (c.sosRaised && c.sosResult != null) return c.sosResult!;
    final s = c.session;
    final r = c.rider;
    final key = await currentTripKey(c);
    final lat = c.lat ?? r.homeLat ?? 0;
    final lng = c.lng ?? r.homeLng ?? 0;
    s.log(
      'assistant SOS rider=${c.riderId} channel=${c.channel} '
      'trip=${key ?? 'none'} note=${note ?? ''}',
      level: LogLevel.warning,
    );
    SosResult? viaTrip;
    if (key != null) {
      try {
        viaTrip = await SafetyEndpoint().sos(s, c.riderId, key, lat, lng);
      } catch (e) {
        s.log('assistant SOS on trip failed: $e', level: LogLevel.error);
      }
    }
    List<EmergencyContact> contacts;
    List<Helpline> helplines;
    var alerted = const <String>[];
    String? link;
    if (viaTrip != null) {
      contacts = viaTrip.contacts;
      helplines = viaTrip.helplines;
      link = shareUrl(s, viaTrip.shareToken);
      alerted = viaTrip.alerted ?? const [];
    } else {
      await SosEvent.db.insertRow(
        s,
        SosEvent(
          tripKey: key ?? 'none',
          riderId: c.riderId,
          lat: lat,
          lng: lng,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      contacts = await SafetyEndpoint().contacts(s, c.riderId);
      helplines = Safety.helplinesFor(r.gender);
      // No trip: still alert family by SMS, WhatsApp and a call.
      alerted = await SafetyEndpoint().alertFamily(
        s,
        r,
        contacts,
        null,
        lat,
        lng,
        '',
      );
    }
    c.sosRaised = true;
    c.action = 'open_sos';
    c.actionArg = key;
    final onTrip = viaTrip != null;
    final out = <String, dynamic>{
      'ok': true,
      'sosRecorded': true,
      'onTrip': onTrip,
      'locationKnown': c.lat != null && c.lng != null,
      'emergencyContacts': [
        for (final e in contacts)
          {'name': e.name, if (e.relation != null) 'relation': e.relation},
      ],
      'helplines': [for (final h in helplines) '${h.label} ${h.number}'],
      'tripShareLink': ?link,
      'familyAlerted': alerted,
      'whatHappened':
          'The SOS is recorded${onTrip ? ' and the trip is flagged' : ''}. '
          '${alerted.isEmpty ? 'No family message could be sent automatically. ' : 'Family was alerted: ${alerted.join('; ')}. '}'
          'The app shows one-tap call buttons for 112 and the emergency '
          'contacts.'
          '${link != null ? ' A live trip link is ready to send to family.' : ''}',
    };
    c.sosResult = out;
    return out;
  }
}
