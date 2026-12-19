import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';
import 'ride_engine.dart';
import 'rules.dart';

/// One person Gnani should call tonight.
typedef VoiceReminder = ({Rider rider, Crew crew, CommutePlan plan});

/// Gnani.ai voice confirmation logic (PRD 6.11), shared by VoiceEndpoint
/// and the plain HTTP webhook at POST /voice/confirm.
class Voice {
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
    // Same rules as the app: reliability penalty on "no", driver "no"
    // cancels tomorrow's ride.
    try {
      await RideEngine.confirmTomorrow(session, rider.id!, coming, 'voice');
    } catch (_) {
      return false; // not in a crew
    }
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

  static const _dayEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _dayHi = [
    'सोमवार',
    'मंगलवार',
    'बुधवार',
    'गुरुवार',
    'शुक्रवार',
    'शनिवार',
    'रविवार',
  ];
  static const _dayTe = [
    'సోమవారం',
    'మంగళవారం',
    'బుధవారం',
    'గురువారం',
    'శుక్రవారం',
    'శనివారం',
    'ఆదివారం',
  ];

  /// The reminder the app speaks with the device's own text-to-speech.
  /// Covers the next day the rider's crew actually rides.
  static Future<VoicePrompt> reminderScript(
    Session session,
    int riderId,
    String language, {
    DateTime? now,
  }) async {
    final lang = const {'en', 'hi', 'te'}.contains(language) ? language : 'en';
    final rider = await Rider.db.findById(session, riderId);
    if (rider == null) throw notFound('Rider not found');
    final first = rider.name.split(' ').first;
    final crew = await activeCrewFor(session, riderId);
    final plan = crew == null
        ? null
        : await CommutePlan.db.findById(session, crew.planId);
    if (crew == null || plan == null || plan.days.isEmpty) {
      final text = switch (lang) {
        'hi' =>
          'नमस्ते $first! आपकी अभी कोई PoolUp क्रू नहीं है। ऐप में अपना रूट डालिए और आज ही क्रू ढूँढिए।',
        'te' =>
          'నమస్తే $first! మీకు ఇంకా PoolUp క్రూ లేదు. యాప్‌లో మీ రూట్ పెట్టి ఈరోజే క్రూ వెతకండి.',
        _ =>
          "Hi $first! You don't have a PoolUp crew yet. Add your route in the app and find your crew today.",
      };
      return VoicePrompt(language: lang, text: text, hasRide: false);
    }
    var day = tomorrowIst(now);
    var offset = 1;
    while (!plan.days.contains(day.weekday) && offset < 8) {
      day = day.add(const Duration(days: 1));
      offset++;
    }
    final time = formatDepart(plan.departMinutes);
    final i = day.weekday - 1;
    final streak = rider.currentStreak;
    final when = switch (lang) {
      'hi' => offset == 1 ? 'कल' : '${_dayHi[i]} को',
      'te' => offset == 1 ? 'రేపు' : _dayTe[i],
      _ => offset == 1 ? 'tomorrow' : 'on ${_dayEn[i]}',
    };
    final text = switch (lang) {
      'hi' =>
        'नमस्ते $first! आपकी PoolUp क्रू "${crew.name}" $when $time बजे ${plan.pickupLabel} से निकलेगी। आपकी स्ट्रीक $streak दिन की है, इसे टूटने मत दीजिए! क्या आप आ रहे हैं? हाँ या ना बोलिए।',
      'te' =>
        'నమస్తే $first! మీ PoolUp క్రూ "${crew.name}" $when $time కి ${plan.pickupLabel} నుండి బయలుదేరుతుంది. మీ స్ట్రీక్ $streak రోజులు, దాన్ని కాపాడుకోండి! మీరు వస్తున్నారా? అవును లేదా లేదు అని చెప్పండి.',
      _ =>
        'Hi $first! Your PoolUp crew "${crew.name}" leaves $when at $time from ${plan.pickupLabel}. You\'re on a $streak-day streak, keep it going! Are you coming? Say yes or no.',
    };
    return VoicePrompt(
      language: lang,
      text: text,
      crewName: crew.name,
      departTime: time,
      rideDate: day,
      hasRide: true,
    );
  }
}
