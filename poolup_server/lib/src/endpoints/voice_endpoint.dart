import 'package:serverpod/serverpod.dart';

import '../core/voice.dart';
import '../generated/protocol.dart';

/// Gnani.ai voice agent integration (PRD 6.11). The same logic is also
/// exposed as a plain JSON webhook at POST /voice/confirm and
/// GET /voice/reminders (see web/routes/voice_webhook_route.dart).
class VoiceEndpoint extends Endpoint {
  /// Riders (drivers and members) to call tonight about tomorrow's ride.
  ///
  /// Phones are NOT masked here on purpose: this is a server-to-server
  /// call for the voice agent, which needs the real number to dial.
  Future<List<Rider>> remindersForTomorrow(Session session) async {
    final list = await Voice.remindersForTomorrow(session);
    return [for (final r in list) r.rider];
  }

  /// Applies a spoken yes / no (English, Hindi or Telugu) to tomorrow's
  /// ride with confirmedVia 'voice'. Returns true if the answer was
  /// understood and applied.
  Future<bool> confirm(Session session, String phone, String answer) {
    return Voice.confirm(session, phone, answer);
  }
}
