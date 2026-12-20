import 'package:serverpod/serverpod.dart';

import '../core/assistant/brain.dart';
import '../core/assistant/speech.dart';
import '../generated/protocol.dart';

/// Conversational assistant for the app (voice and text).
class AssistantEndpoint extends Endpoint {
  Future<AssistantReply> chat(
    Session session,
    int riderId,
    String text,
    String language,
    double? lat,
    double? lng,
  ) => AssistantBrain.reply(
    session,
    riderId: riderId,
    text: text,
    language: language,
    lat: lat,
    lng: lng,
    channel: 'app',
  );

  /// Clears the app conversation (new chat).
  Future<void> reset(Session session, int riderId) async {
    await AssistantMessage.db.deleteWhere(
      session,
      where: (t) => t.riderId.equals(riderId) & t.channel.equals('app'),
    );
  }

  /// Natural Indian-language voice for [text] (Gnani Timbre TTS).
  /// Returns base64 WAV, or an empty string when unavailable so the app
  /// falls back to the device voice.
  Future<String> speak(Session session, String text, String language) =>
      GnaniSpeech.speak(session, text: text, language: language);

  /// Transcribes a short recording (max 30 s) with Gnani Prisma STT.
  /// Returns the transcript, or an empty string on failure.
  Future<String> listen(
    Session session,
    String audioBase64,
    String mimeType,
    String language,
  ) => GnaniSpeech.listen(
    session,
    audioBase64: audioBase64,
    mimeType: mimeType,
    language: language,
  );
}
