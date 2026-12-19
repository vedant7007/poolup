import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'rules.dart';

/// One person Gnani should call tonight.
typedef VoiceReminder = ({Rider rider, Crew crew, CommutePlan plan});

/// Gnani.ai voice confirmation logic (PRD 6.11), shared by VoiceEndpoint
/// and the plain HTTP webhook at POST /voice/confirm.
class Voice {
  static final _rng = Random.secure();

  static const yesWords = {
    'yes',
    'yeah',
    'haan',
    'ha',
    'haa',
    'avunu',
    'sare',
    'ok',
    'okay',
    'coming',
    'vastanu',
    'aunu',
  };

  static const noWords = {
    'no',
    'nahi',
    'nahin',
    'ledu',
    'kaadu',
    'raanu',
    'not coming',
    'cancel',
  };

  /// Last 10 digits of a phone number ("+91 98765-43210" → "9876543210").
  static String normalizePhone(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    return d.length <= 10 ? d : d.substring(d.length - 10);
  }

  /// true = coming, false = not coming, null = not understood.
  /// Case-insensitive; accepts English, Hindi and Telugu transliterations.
  /// "no" phrases win over "yes" ones, so "not coming" is a no.
  static bool? parseAnswer(String answer) {
    final text = answer
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty) return null;
    if (noWords.contains(text)) return false;
    if (yesWords.contains(text)) return true;
    final padded = ' $text ';
    bool has(Set<String> words) => words.any((w) => padded.contains(' $w '));
    if (has(noWords)) return false;
    if (has(yesWords)) return true;
    return null;
  }

  /// Tomorrow in IST as a UTC date-only value.
  static DateTime tomorrowIst([DateTime? now]) =>
      Rules.todayIst(now).add(const Duration(days: 1));

  /// "8:30 AM" from minutes after midnight.
  static String formatDepart(int minutes) {
    final h = minutes ~/ 60 % 24;
    final m = minutes % 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
  }

  /// Drivers and members of active crews whose plan runs tomorrow (IST).
  static Future<List<VoiceReminder>> remindersForTomorrow(
    Session session, {
    DateTime? now,
  }) async {
    final weekday = tomorrowIst(now).weekday;
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
      orderBy: (t) => t.id,
    );
    if (crews.isEmpty) return [];
    final plans = {
      for (final p in await CommutePlan.db.find(
        session,
        where: (t) => t.id.inSet(crews.map((c) => c.planId).toSet()),
      ))
        p.id!: p,
    };
    final todayCrews = [
      for (final c in crews)
        if (plans[c.planId]?.days.contains(weekday) ?? false) c,
    ];
    final riderIds = {
      for (final c in todayCrews) ...[c.driverId, ...c.memberIds],
    };
    if (riderIds.isEmpty) return [];
    final riders = {
      for (final r in await Rider.db.find(
        session,
        where: (t) => t.id.inSet(riderIds),
      ))
        r.id!: r,
    };
    final out = <VoiceReminder>[];
    final seen = <int>{};
    for (final c in todayCrews) {
      for (final id in [c.driverId, ...c.memberIds]) {
        final r = riders[id];
        if (r == null || !seen.add(id)) continue;
        out.add((rider: r, crew: c, plan: plans[c.planId]!));
      }
    }
    return out;
  }

  /// Applies a voice answer for tomorrow's ride. Returns true when the
  /// answer was understood and applied, false otherwise (unknown answer,
  /// unknown phone, or no active crew).
  static Future<bool> confirm(
    Session session,
    String phone,
    String answer, {
    DateTime? now,
  }) async {
    final coming = parseAnswer(answer);
    if (coming == null) return false;
    final rider = await findRiderByPhone(session, phone);
    if (rider == null) return false;
    final crew = await activeCrewFor(session, rider.id!);
    if (crew == null) return false;

    final date = tomorrowIst(now);
    final isDriver = crew.driverId == rider.id;

    await session.db.transaction((tx) async {
      var ride = await Ride.db.findFirstRow(
        session,
        where: (t) => t.crewId.equals(crew.id!) & t.date.equals(date),
        transaction: tx,
      );
      if (ride == null) {
        final plan = await CommutePlan.db.findById(
          session,
          crew.planId,
          transaction: tx,
        );
        ride = await Ride.db.insertRow(
          session,
          Ride(
            crewId: crew.id!,
            date: date,
            status: RideStatus.scheduled,
            pin: (1000 + _rng.nextInt(9000)).toString(),
            distanceKm: plan?.distanceKm ?? 0,
          ),
          transaction: tx,
        );
      }

      if (isDriver) {
        if (!coming && ride.status == RideStatus.scheduled) {
          await Ride.db.updateRow(
            session,
            ride.copyWith(status: RideStatus.cancelled),
            transaction: tx,
          );
        } else if (coming && ride.status == RideStatus.cancelled) {
          // The driver changed their mind: bring the ride back.
          await Ride.db.updateRow(
            session,
            ride.copyWith(status: RideStatus.scheduled),
            transaction: tx,
          );
        }
        return;
      }

      final status = coming ? MemberStatus.confirmed : MemberStatus.cancelled;
      final rideId = ride.id!;
      final member = await RideMember.db.findFirstRow(
        session,
        where: (t) => t.rideId.equals(rideId) & t.riderId.equals(rider.id!),
        transaction: tx,
      );
      if (member == null) {
        await RideMember.db.insertRow(
          session,
          RideMember(
            rideId: rideId,
            riderId: rider.id!,
            status: status,
            confirmedVia: 'voice',
          ),
          transaction: tx,
        );
      } else {
        await RideMember.db.updateRow(
          session,
          member.copyWith(status: status, confirmedVia: 'voice'),
          transaction: tx,
        );
      }
    });
    return true;
  }

  /// Matches on the last 10 digits, so "+91 98765 43210" and
  /// "9876543210" are the same person.
  static Future<Rider?> findRiderByPhone(Session session, String phone) async {
    final last10 = normalizePhone(phone);
    if (last10.length < 4) return null;
    final tail = last10.substring(last10.length - 4);
    final candidates = await Rider.db.find(
      session,
      where: (t) => t.phone.like('%$tail'),
    );
    for (final r in candidates) {
      if (normalizePhone(r.phone) == last10) return r;
    }
    return null;
  }

  /// The active crew the rider drives or rides in (driving wins).
  static Future<Crew?> activeCrewFor(Session session, int riderId) async {
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
      orderBy: (t) => t.id,
    );
    for (final c in crews) {
      if (c.driverId == riderId) return c;
    }
    for (final c in crews) {
      if (c.memberIds.contains(riderId)) return c;
    }
    return null;
  }
}
