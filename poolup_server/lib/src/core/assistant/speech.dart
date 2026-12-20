import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import 'prompt.dart';

/// Gnani speech APIs (Prisma STT, Timbre TTS). CONTRACT: keep signatures.
/// Implemented in this file; returns empty strings when unavailable.
/// The API key is the `gnaniApiKey` password.
class GnaniSpeech {
  /// Daily caps so the speech credit lasts; over the cap the app uses
  /// the device voice and recognizer instead.
  static const speakPerDay = 600;
  static const listenPerDay = 400;
  static String _day = '';
  static int _spoken = 0, _heard = 0;
  static bool _allow(bool speaking) {
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    if (today != _day) {
      _day = today;
      _spoken = 0;
      _heard = 0;
    }
    if (speaking) {
      if (_spoken >= speakPerDay) return false;
      _spoken++;
    } else {
      if (_heard >= listenPerDay) return false;
      _heard++;
    }
    return true;
  }

  static const ttsUrl = 'https://api.vachana.ai/api/v1/tts/inference';
  static const sttUrl = 'https://api.vachana.ai/stt/v3';
  static const voice = 'Shivani';
  static const ttsModel = 'timbre-v3.0';
  static const sttModel = 'prisma-v3.0';
  static const ttsTimeout = Duration(seconds: 15);
  static const sttTimeout = Duration(seconds: 20);
  static const maxTtsChars = 600;

  /// Test hook: the HTTP client to use instead of a new one per call.
  static http.Client? debugClient;

  static Future<String> speak(
    Session session, {
    required String text,
    required String language,
  }) async {
    if (debugClient == null && !_allow(true)) return '';
    return speakWith(
      apiKey: session.passwords['gnaniApiKey'],
      text: text,
      language: language,
      client: debugClient,
      log: (m) => session.log(m, level: LogLevel.warning),
    );
  }

  static Future<String> listen(
    Session session, {
    required String audioBase64,
    required String mimeType,
    required String language,
  }) async {
    if (debugClient == null && !_allow(false)) return '';
    return listenWith(
      apiKey: session.passwords['gnaniApiKey'],
      audioBase64: audioBase64,
      mimeType: mimeType,
      client: debugClient,
      log: (m) => session.log(m, level: LogLevel.warning),
    );
  }

  /// en / hi / te (or a full locale) to the TTS locale.
  static String ttsLocale(String language) {
    final l = language.toLowerCase();
    if (l.startsWith('hi')) return 'hi-IN';
    if (l.startsWith('te')) return 'te-IN';
    return 'en-IN';
  }

  /// "audio/webm;codecs=opus" to "audio.webm".
  static String fileNameFor(String mimeType) {
    final m = mimeType.toLowerCase();
    if (m.contains('webm')) return 'audio.webm';
    if (m.contains('ogg') || m.contains('opus')) return 'audio.ogg';
    if (m.contains('mp4') || m.contains('m4a') || m.contains('aac')) {
      return 'audio.m4a';
    }
    if (m.contains('mpeg') || m.contains('mp3')) return 'audio.mp3';
    if (m.contains('flac')) return 'audio.flac';
    return 'audio.wav';
  }

  /// The TTS request body.
  static Map<String, dynamic> ttsBody(String text, String language) => {
    'text': Prompt.clean(text, maxChars: maxTtsChars),
    'voice': voice,
    'model': ttsModel,
    'language': ttsLocale(language),
    'audio_config': {
      'sample_rate': 24000,
      'encoding': 'linear_pcm',
      'container': 'wav',
    },
  };

  static http.Request buildTtsRequest(
    String apiKey,
    String text,
    String language,
  ) => http.Request('POST', Uri.parse(ttsUrl))
    ..headers.addAll({
      'Content-Type': 'application/json',
      'X-API-Key-ID': apiKey,
    })
    ..body = jsonEncode(ttsBody(text, language));

  static http.MultipartRequest buildSttRequest(
    String apiKey,
    List<int> audio,
    String mimeType,
  ) => http.MultipartRequest('POST', Uri.parse(sttUrl))
    ..headers['X-API-Key-ID'] = apiKey
    ..fields['model'] = sttModel
    ..fields['language_code'] = 'indic-auto'
    ..files.add(
      http.MultipartFile.fromBytes(
        'audio_file',
        audio,
        filename: fileNameFor(mimeType),
      ),
    );

  static String _errorOf(http.Response r) {
    try {
      final j = jsonDecode(r.body);
      if (j is Map && j['message'] != null) return '${j['message']}';
    } catch (_) {}
    return r.body.length > 200 ? r.body.substring(0, 200) : r.body;
  }

  static bool _looksLikeAudio(http.Response r) {
    final type = r.headers['content-type'] ?? '';
    if (type.startsWith('audio/') || type.contains('octet-stream')) {
      return r.bodyBytes.isNotEmpty;
    }
    final b = r.bodyBytes;
    // "RIFF" header of a WAV file.
    return b.length > 4 && b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46;
  }

  /// Base64 WAV for [text], or '' when there is no key or the call fails.
  static Future<String> speakWith({
    required String? apiKey,
    required String text,
    required String language,
    http.Client? client,
    void Function(String message)? log,
  }) async {
    if (apiKey == null || apiKey.isEmpty) return '';
    if (Prompt.clean(text).isEmpty) return '';
    final c = client ?? http.Client();
    try {
      final streamed = await c
          .send(buildTtsRequest(apiKey, text, language))
          .timeout(ttsTimeout);
      final r = await http.Response.fromStream(streamed).timeout(ttsTimeout);
      if (r.statusCode == 200 && _looksLikeAudio(r)) {
        return base64Encode(r.bodyBytes);
      }
      log?.call('Gnani TTS failed (${r.statusCode}): ${_errorOf(r)}');
    } catch (e) {
      log?.call('Gnani TTS failed: $e');
    } finally {
      if (client == null) c.close();
    }
    return '';
  }

  /// Transcript of the recording, or '' when there is no key, the audio
  /// is empty or invalid, or the call fails.
  static Future<String> listenWith({
    required String? apiKey,
    required String audioBase64,
    required String mimeType,
    http.Client? client,
    void Function(String message)? log,
  }) async {
    if (apiKey == null || apiKey.isEmpty) return '';
    List<int> audio;
    try {
      audio = base64Decode(audioBase64.replaceAll(RegExp(r'\s'), ''));
    } catch (_) {
      log?.call('Gnani STT: audio is not valid base64');
      return '';
    }
    if (audio.isEmpty) return '';
    final c = client ?? http.Client();
    try {
      final streamed = await c
          .send(buildSttRequest(apiKey, audio, mimeType))
          .timeout(sttTimeout);
      final r = await http.Response.fromStream(streamed).timeout(sttTimeout);
      if (r.statusCode == 200) {
        final j = jsonDecode(utf8.decode(r.bodyBytes));
        if (j is Map && j['transcript'] is String) {
          return (j['transcript'] as String).trim();
        }
        log?.call('Gnani STT: no transcript in response');
      } else {
        log?.call('Gnani STT failed (${r.statusCode}): ${_errorOf(r)}');
      }
    } catch (e) {
      log?.call('Gnani STT failed: $e');
    } finally {
      if (client == null) c.close();
    }
    return '';
  }
}
