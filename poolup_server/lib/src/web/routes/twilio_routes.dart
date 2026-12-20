import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../../core/assistant/brain.dart';
import '../../core/assistant/speech.dart';
import '../../core/notify/call_script.dart';
import '../../core/notify/twilio_client.dart';
import '../../core/notify/twiml.dart';
import '../../generated/protocol.dart';

/// Twilio webhooks: WhatsApp chat and the PoolUp phone line.
///
/// Configure in the Twilio console (all POST):
///   WhatsApp "when a message comes in": https://poolup.serverpod.space/twilio/whatsapp
///   Voice "a call comes in":             https://poolup.serverpod.space/twilio/voice
/// When twilioAuthToken is set, X-Twilio-Signature is checked and a bad
/// signature gets 403.
abstract class _TwilioRoute extends Route {
  _TwilioRoute() : super(methods: {Method.post});

  /// Public base URL Twilio calls (the server sits behind a proxy).
  static const defaultBase = 'https://poolup.serverpod.space';

  @override
  FutureOr<Result> handleCall(Session session, Request request) async {
    Map<String, String> params;
    try {
      final raw = await request.readAsString();
      params = raw.isEmpty ? {} : Uri.splitQueryString(raw);
    } catch (_) {
      return Response.badRequest(body: Body.fromString('bad form body'));
    }
    final token = session.passwords['twilioAuthToken']?.trim();
    if (token != null && token.isNotEmpty) {
      final base =
          (session.passwords['twilioWebhookBase']?.trim().isNotEmpty ?? false)
          ? session.passwords['twilioWebhookBase']!.trim()
          : defaultBase;
      final u = request.url;
      final pathQuery = u.hasQuery ? '${u.path}?${u.query}' : u.path;
      final urls = {
        '${base.replaceAll(RegExp(r'/+$'), '')}$pathQuery',
        'https://${u.host}$pathQuery',
        u.toString(),
      };
      final sig = request.headers['x-twilio-signature']?.firstOrNull;
      if (!TwilioSignature.valid(token, urls, params, sig)) {
        session.log(
          'twilio: bad signature on ${u.path}',
          level: LogLevel.warning,
        );
        return Response.forbidden(body: Body.fromString('invalid signature'));
      }
    }
    try {
      return await handle(session, request, params);
    } catch (e, st) {
      session.log(
        'twilio: ${request.url.path} failed: $e',
        level: LogLevel.error,
        exception: e,
        stackTrace: st,
      );
      return fallback();
    }
  }

  Future<Result> handle(
    Session session,
    Request request,
    Map<String, String> params,
  );

  /// TwiML returned when something breaks, so the user never hears an
  /// application error.
  Result fallback();

  static Future<Rider?> riderByPhone(Session session, String? from) async {
    final p = Phones.last10(from);
    if (p == null) return null;
    final own = await Rider.db.findFirstRow(
      session,
      where: (t) => t.phone.equals(p),
    );
    if (own != null) return own;
    // Team phones used for live demos speak as the demo rider Ravi.
    if (!demoPhones.contains(p)) return null;
    return Rider.db.findFirstRow(
      session,
      where: (t) => t.phone.equals(demoRiderPhone),
    );
  }

  static const demoRiderPhone = '9000000001';
  static const demoPhones = {'8897749889', '8008154808', '9392380501'};

  /// Runs the shared assistant in its own session so it can outlive this
  /// request (slow answers are delivered later).
  static Future<AssistantReply?> askBrain(
    Session session, {
    required int riderId,
    required String text,
    required String language,
    required String channel,
    double? lat,
    double? lng,
  }) {
    final pod = session.serverpod;
    return pod
        .withSession(
          (s) => AssistantBrain.reply(
            s,
            riderId: riderId,
            text: text,
            language: language,
            lat: lat,
            lng: lng,
            channel: channel,
          ),
        )
        .then<AssistantReply?>((r) => r)
        .catchError((Object e) {
          stdout.writeln('[twilio] assistant failed on $channel: $e');
          return null;
        });
  }
}

Response xml(String body) =>
    Response.ok(body: Body.fromString(body, mimeType: MimeType.xml));

/// POST /twilio/whatsapp. Form fields: From (whatsapp:+91...), Body,
/// Latitude, Longitude, ProfileName, NumMedia.
class TwilioWhatsAppRoute extends _TwilioRoute {
  static const inlineBudget = Duration(seconds: 12);

  @override
  Future<Result> handle(
    Session session,
    Request request,
    Map<String, String> params,
  ) async {
    final from = params['From'];
    final rider = await _TwilioRoute.riderByPhone(session, from);
    if (rider == null) {
      return xml(
        (Twiml()..message(CallScript.unknownWhatsApp(params['ProfileName'])))
            .build(),
      );
    }
    final lat = double.tryParse(params['Latitude'] ?? '');
    final lng = double.tryParse(params['Longitude'] ?? '');
    final hasLocation =
        lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180;
    var text = (params['Body'] ?? '').trim();
    var heardVoice = false;
    final mediaType = (params['MediaContentType0'] ?? '').toLowerCase();
    final mediaUrl = params['MediaUrl0'];
    if (text.isEmpty && mediaUrl != null && mediaType.startsWith('audio')) {
      // A voice note: download it from Twilio and turn it into text.
      final audio = await TwilioClient(
        TwilioConfig.fromPasswords(session.passwords),
        log: (m) => stdout.writeln('[whatsapp] $m'),
      ).downloadMedia(mediaUrl);
      if (audio != null && audio.isNotEmpty) {
        final heard = await GnaniSpeech.listen(
          session,
          audioBase64: base64Encode(audio),
          mimeType: mediaType,
          language: 'auto',
        );
        text = heard.trim();
        heardVoice = text.isNotEmpty;
      }
      if (text.isEmpty) {
        return xml((Twiml()..message(CallScript.voiceNotHeard)).build());
      }
    }
    if (text.isEmpty && hasLocation) text = CallScript.locationOnly;
    if (text.isEmpty) {
      return xml((Twiml()..message(CallScript.mediaOnly)).build());
    }
    final lang = detectLanguage(text);
    final client = TwilioClient(
      TwilioConfig.fromPasswords(session.passwords),
      log: (m) => stdout.writeln('[whatsapp] $m'),
    );
    final answer = _TwilioRoute.askBrain(
      session,
      riderId: rider.id!,
      text: text,
      language: lang,
      channel: 'whatsapp',
      lat: hasLocation ? lat : null,
      lng: hasLocation ? lng : null,
    );
    var late = false;
    final reply = await answer.timeout(
      inlineBudget,
      onTimeout: () {
        late = true;
        return null;
      },
    );
    if (late) {
      // Twilio gives up after 15 s: say "one moment" now and send the
      // real answer through the REST API when it is ready.
      unawaited(
        answer.then((r) async {
          if (r != null && r.text.trim().isNotEmpty && from != null) {
            await client.sendWhatsApp(from, r.text);
          }
        }),
      );
      return xml((Twiml()..message(CallScript.oneMoment(lang))).build());
    }
    var out = reply?.text.trim() ?? '';
    if (heardVoice && out.isNotEmpty) out = 'Heard: "$text"\n\n$out';
    return xml(
      (Twiml()..message(
            out.isEmpty
                ? CallScript.tooSlow(lang)
                : TwilioClient.clip(out, 1500),
          ))
          .build(),
    );
  }

  @override
  Result fallback() => xml(
    (Twiml()..message(
          'Sorry, something went wrong on our side. Please try again in a '
          'minute. In an emergency call 112.',
        ))
        .build(),
  );
}

/// Answers still being prepared for a call, by CallSid.
final Map<String, Future<AssistantReply?>> _pending = {};

String _q(String path, Map<String, String> q) =>
    Uri(path: path, queryParameters: q.isEmpty ? null : q).toString();

String _langOf(Request r) => VoiceLang.of(r.url.queryParameters['lang']).code;

/// POST /twilio/voice: incoming call.
class TwilioVoiceRoute extends _TwilioRoute {
  @override
  Future<Result> handle(
    Session session,
    Request request,
    Map<String, String> params,
  ) async {
    final rider = await _TwilioRoute.riderByPhone(session, params['From']);
    if (rider == null) {
      return xml(
        (Twiml()
              ..say(CallScript.unknownCaller)
              ..hangup())
            .build(),
      );
    }
    final first = rider.name.split(' ').first;
    const lang = 'en';
    return xml(
      (Twiml()..gather(
            action: _q('/twilio/voice/gather', {'lang': lang}),
            lang: VoiceLang.of(lang),
            inner: (t) => t
              ..say(CallScript.greeting(lang, first))
              ..say(CallScript.offerHindi, lang: VoiceLang.hi)
              ..say(CallScript.offerTelugu, lang: VoiceLang.te),
          ))
          .build(),
    );
  }

  @override
  Result fallback() => _voiceFallback();
}

Result _voiceFallback() => xml(
  (Twiml()
        ..say(
          'Sorry, something went wrong on our side. Please call again in a '
          'minute. In an emergency, dial 112.',
        )
        ..hangup())
      .build(),
);

/// TwiML that says [reply] and listens again (or offers 112 after SOS).
String _speakReply(AssistantReply reply, String fallbackLang) {
  final lang = VoiceLang.of(
    ['en', 'hi', 'te'].contains(reply.language) ? reply.language : fallbackLang,
  );
  final t = Twiml();
  if (reply.sosRaised) {
    t.gather(
      action: _q('/twilio/voice/gather', {'lang': lang.code, 'sos': '1'}),
      lang: lang,
      inner: (g) => g
        ..say(reply.text, lang: lang)
        ..say(CallScript.sosOffer(lang.code), lang: lang),
    );
  } else {
    t.gather(
      action: _q('/twilio/voice/gather', {'lang': lang.code}),
      lang: lang,
      inner: (g) => g.say(reply.text, lang: lang),
    );
  }
  // Gather fell through without a result (it should post anyway).
  t.redirect(_q('/twilio/voice/gather', {'lang': lang.code, 'retry': '1'}));
  return t.build();
}

String _listen(
  String lang,
  String say, {
  Map<String, String> extra = const {},
}) {
  final v = VoiceLang.of(lang);
  return (Twiml()..gather(
        action: _q('/twilio/voice/gather', {'lang': lang, ...extra}),
        lang: v,
        inner: (g) => g.say(say, lang: v),
      ))
      .build();
}

/// POST /twilio/voice/gather?lang=en|hi|te[&retry=1][&sos=1]
class TwilioGatherRoute extends _TwilioRoute {
  static const firstWait = Duration(seconds: 9);

  @override
  Future<Result> handle(
    Session session,
    Request request,
    Map<String, String> params,
  ) async {
    final q = request.url.queryParameters;
    final lang = _langOf(request);
    final v = VoiceLang.of(lang);
    final speech = (params['SpeechResult'] ?? '').trim();
    final retry = q['retry'] == '1';

    if (speech.isEmpty) {
      if (!retry) {
        return xml(
          _listen(
            lang,
            CallScript.notHeard(lang),
            extra: {'retry': '1', if (q['sos'] == '1') 'sos': '1'},
          ),
        );
      }
      return xml(
        (Twiml()
              ..say(CallScript.silentGoodbye(lang), lang: v)
              ..hangup())
            .build(),
      );
    }

    if (q['sos'] == '1') {
      final yes = CallScript.yesNo(speech);
      if (yes == true) {
        return xml(
          (Twiml()
                ..say(CallScript.connecting112(lang), lang: v)
                ..dial('112'))
              .build(),
        );
      }
      if (yes == false) {
        return xml(_listen(lang, CallScript.anythingElse(lang)));
      }
      // Anything else: carry on with the conversation below.
    }

    final switchTo = CallScript.languageRequest(speech);
    if (switchTo != null) {
      return xml(_listen(switchTo, CallScript.switched(switchTo)));
    }

    if (CallScript.isGoodbye(speech)) {
      return xml(
        (Twiml()
              ..say(CallScript.goodbye(lang), lang: v)
              ..hangup())
            .build(),
      );
    }

    final rider = await _TwilioRoute.riderByPhone(session, params['From']);
    if (rider == null) {
      return xml(
        (Twiml()
              ..say(CallScript.unknownCaller)
              ..hangup())
            .build(),
      );
    }

    final callSid = params['CallSid'] ?? 'call-${rider.id}';
    final answer = _TwilioRoute.askBrain(
      session,
      riderId: rider.id!,
      text: speech,
      language: lang,
      channel: 'phone',
    );
    return _deliver(callSid, answer, lang, wait: firstWait, round: 0);
  }

  @override
  Result fallback() => _voiceFallback();
}

/// Returns the answer if it is ready within [wait]; otherwise says "one
/// moment" and has Twilio come back to /twilio/voice/wait.
Future<Result> _deliver(
  String callSid,
  Future<AssistantReply?> answer,
  String lang, {
  required Duration wait,
  required int round,
}) async {
  var late = false;
  final reply = await answer.timeout(
    wait,
    onTimeout: () {
      late = true;
      return null;
    },
  );
  if (late) {
    if (round >= 2) {
      _pending.removeWhere((k, _) => k == callSid);
      return xml(_listen(lang, CallScript.tooSlow(lang)));
    }
    _pending[callSid] = answer;
    // Forget abandoned answers (caller hung up).
    Timer(const Duration(minutes: 2), () {
      _pending.removeWhere((k, f) => k == callSid && identical(f, answer));
    });
    final v = VoiceLang.of(lang);
    final t = Twiml();
    if (round == 0) t.say(CallScript.oneMoment(lang), lang: v);
    t.redirect(
      _q('/twilio/voice/wait', {'lang': lang, 'round': '${round + 1}'}),
    );
    return xml(t.build());
  }
  _pending.removeWhere((k, _) => k == callSid);
  if (reply == null || reply.text.trim().isEmpty) {
    return xml(_listen(lang, CallScript.tooSlow(lang)));
  }
  return xml(_speakReply(reply, lang));
}

/// POST /twilio/voice/wait?lang=..&round=N: picks up a slow answer.
class TwilioWaitRoute extends _TwilioRoute {
  static const roundWait = Duration(seconds: 10);

  @override
  Future<Result> handle(
    Session session,
    Request request,
    Map<String, String> params,
  ) async {
    final lang = _langOf(request);
    final round = int.tryParse(request.url.queryParameters['round'] ?? '') ?? 1;
    final callSid = params['CallSid'] ?? '';
    final answer = _pending[callSid];
    if (answer == null) {
      return xml(_listen(lang, CallScript.tooSlow(lang)));
    }
    return _deliver(callSid, answer, lang, wait: roundWait, round: round);
  }

  @override
  Result fallback() => _voiceFallback();
}
