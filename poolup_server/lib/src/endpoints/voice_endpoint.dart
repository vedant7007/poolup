import 'package:serverpod/serverpod.dart';

import '../core/rules.dart';
import '../core/voice.dart';
import '../generated/protocol.dart';

/// Gnani.ai voice agent integration (PRD 6.11). The same logic is also
/// exposed as a plain JSON webhook at POST /voice/confirm and
/// GET /voice/reminders (see web/routes/voice_webhook_route.dart).
class VoiceEndpoint extends Endpoint {
  /// Riders (drivers and members) to call tonight about tomorrow's ride.
  ///
  /// Phones are masked here because this endpoint is public. The voice
  /// agent gets real numbers from GET /voice/reminders, which is protected
  /// by the gnaniWebhookSecret header when that secret is set.
  Future<List<Rider>> remindersForTomorrow(Session session) async {
    final list = await Voice.remindersForTomorrow(session);
    return [
      for (final r in list)
        r.rider.copyWith(phone: Rules.maskPhone(r.rider.phone)),
    ];
  }

  /// In-app voice reminder: the text the app speaks with the phone's own
  /// text-to-speech (no Gnani credits used). language: en, hi or te.
  Future<VoicePrompt> reminderScript(
    Session session,
    int riderId,
    String language,
  ) => Voice.reminderScript(session, riderId, language);

  /// Applies a spoken yes / no (English, Hindi or Telugu) to tomorrow's
  /// ride with confirmedVia 'voice'. Returns true if the answer was
  /// understood and applied.
  Future<bool> confirm(Session session, String phone, String answer) {
    return Voice.confirm(session, phone, answer);
  }
}
