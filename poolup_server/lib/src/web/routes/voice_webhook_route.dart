import 'dart:async';
import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../../core/voice.dart';

/// Plain HTTP webhooks for the Gnani.ai voice agent (PRD 6.11).
///
/// If the `gnaniWebhookSecret` password is configured, every call must
/// send it in the `x-poolup-secret` header.
abstract class _VoiceRoute extends Route {
  _VoiceRoute({required super.methods});

  @override
  FutureOr<Result> handleCall(Session session, Request request) async {
    final secret = session.passwords['gnaniWebhookSecret'];
    if (secret != null && secret.isNotEmpty) {
      final sent = request.headers['x-poolup-secret']?.firstOrNull;
      if (sent != secret) {
        return _json({'ok': false, 'error': 'unauthorized'}, status: 401);
      }
    }
    return handle(session, request);
  }

  Future<Result> handle(Session session, Request request);
}

/// POST /voice/confirm with {"phone": "...", "answer": "..."}.
/// Also accepts caller / to / mobile for the phone and
/// user_response / transcript / response / intent for the answer.
class VoiceConfirmRoute extends _VoiceRoute {
  VoiceConfirmRoute() : super(methods: {Method.post});

  static const phoneKeys = ['phone', 'caller', 'to', 'mobile'];
  static const answerKeys = [
    'answer',
    'user_response',
    'transcript',
    'response',
    'intent',
  ];

  @override
  Future<Result> handle(Session session, Request request) async {
    Map<String, dynamic> body;
    try {
      final decoded = jsonDecode(await request.readAsString());
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      body = decoded;
    } catch (_) {
      return _json({
        'ok': false,
        'error': 'expected a JSON object',
      }, status: 400);
    }
    final phone = _first(body, phoneKeys);
    final answer = _first(body, answerKeys);
    if (phone == null || answer == null) {
      return _json({
        'ok': false,
        'error': 'phone and answer are required',
      }, status: 400);
    }
    final understood = await Voice.confirm(session, phone, answer);
    return _json({'ok': true, 'understood': understood});
  }

  static String? _first(Map<String, dynamic> body, List<String> keys) {
    for (final k in keys) {
      final v = body[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return null;
  }
}

/// GET /voice/reminders → [{name, phone, crew, departTime}].
/// Phones are unmasked: this is for the voice agent to dial.
class VoiceRemindersRoute extends _VoiceRoute {
  VoiceRemindersRoute() : super(methods: {Method.get});

  @override
  Future<Result> handle(Session session, Request request) async {
    final list = await Voice.remindersForTomorrow(session);
    return _json([
      for (final r in list)
        {
          'name': r.rider.name,
          'phone': r.rider.phone,
          'crew': r.crew.name,
          'departTime': Voice.formatDepart(r.plan.departMinutes),
        },
    ]);
  }
}

Response _json(Object body, {int status = 200}) {
  final b = Body.fromString(jsonEncode(body), mimeType: MimeType.json);
  return switch (status) {
    200 => Response.ok(body: b),
    400 => Response.badRequest(body: b),
    401 => Response.unauthorized(body: b),
    _ => Response(status, body: b),
  };
}
