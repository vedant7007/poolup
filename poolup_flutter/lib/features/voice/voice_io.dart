import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../data/repo.dart';

/// Speech in and out for the app.
///
/// Speaking: the server's natural Indian voice (WAV) when available, else
/// the best installed device voice through flutter_tts.
/// Listening: records the user (16 kHz mono WAV), stops on silence and
/// sends it to the server for transcription; when the server cannot
/// transcribe, falls back to on-device speech_to_text.
class VoiceIO {
  VoiceIO._();
  static final VoiceIO instance = VoiceIO._();

  static const locales = {'en': 'en-IN', 'hi': 'hi-IN', 'te': 'te-IN'};

  /// Words in a voice name that usually mean a higher quality voice.
  static const _qualityHints = [
    'natural',
    'neural',
    'online',
    'premium',
    'enhanced',
    'google',
    'wavenet',
    'network',
  ];

  // Recording and silence detection.
  static const _sampleRate = 16000;
  static const _silenceToStop = Duration(milliseconds: 1500);
  static const _noSpeechGiveUp = Duration(seconds: 8);
  static const _hardCap = Duration(seconds: 25);

  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  AudioPlayer? _player;
  AudioRecorder? _recorder;

  bool? _available;
  bool _sttAvailable = false;
  bool _ttsReady = false;
  void Function(SpeechRecognitionError error)? _onError;
  void Function(String status)? _onStatus;

  Future<String> Function(String text, String lang)? _cloudSpeak;
  Future<String> Function(String b64, String mime, String lang)? _cloudListen;

  /// Server voice health. Null until tried; false once it says it is not
  /// available, so later turns go straight to the device.
  bool? _cloudSpeakOk;
  bool? _cloudListenOk;

  /// Best device voice per language code, or null when none was found.
  final Map<String, Map<String, String>?> _voiceFor = {};

  /// Bumped by [stopSpeaking] so a multi part reply stops between parts.
  int _speakGen = 0;
  Completer<void>? _playDone;
  String _lastLang = 'en';

  /// Active recording session, if any.
  _RecSession? _rec;

  bool get isListening => _stt.isListening || _rec != null;

  /// Connects the server speech endpoints. Safe to call often.
  void useRepo(Repo repo) {
    _cloudSpeak = repo.assistantSpeak;
    _cloudListen = repo.assistantListen;
  }

  /// True when the browser or phone can take voice input (server
  /// transcription through the recorder, or on-device recognition).
  Future<bool> init() async {
    if (_available != null) return _available!;
    try {
      _sttAvailable = await _stt
          .initialize(
            onError: (SpeechRecognitionError e) => _onError?.call(e),
            onStatus: (s) => _onStatus?.call(s),
          )
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
    } catch (_) {
      _sttAvailable = false;
    }
    var rec = false;
    if (!_sttAvailable && _cloudListen != null) {
      try {
        rec = await (_recorder ??= AudioRecorder()).isEncoderSupported(
          AudioEncoder.pcm16bits,
        );
      } catch (_) {
        rec = false;
      }
    }
    _available = _sttAvailable || rec;
    return _available!;
  }

  // The device recogniser (Chrome / Android) shows words live as the
  // rider speaks and respects the chosen language, so it comes first.
  // Server transcription is the fallback where the device has none.
  bool get _useRecorder =>
      !_sttAvailable &&
      _cloudListen != null &&
      _cloudListenOk != false &&
      _cloudSpeakOk != false;

  /// Listens once in [lang] (en, hi, te). [onText] gets partial and final
  /// text; [onDone] fires exactly once when listening ends, with the last
  /// text (empty when nothing was understood). [onLevel] gets a 0..1 mic
  /// level. [onTranscribing] fires when a recording goes to the server.
  /// [onError] fires for errors that will not fix themselves (for example
  /// a blocked microphone), before [onDone].
  Future<bool> listen({
    required String lang,
    required void Function(String text, bool isFinal) onText,
    required void Function(String text) onDone,
    void Function(double level)? onLevel,
    void Function(String error)? onError,
    VoidCallback? onTranscribing,
    Duration listenFor = const Duration(seconds: 12),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    if (!await init()) return false;
    if (_useRecorder) {
      final started = await _listenRecorded(
        lang: lang,
        onText: onText,
        onDone: onDone,
        onLevel: onLevel,
        onError: onError,
        onTranscribing: onTranscribing,
        cap: listenFor < _hardCap ? listenFor : _hardCap,
      );
      if (started) return true;
    }
    if (!_sttAvailable) return false;
    return _listenDevice(
      lang: lang,
      onText: onText,
      onDone: onDone,
      onLevel: onLevel,
      onError: onError,
      listenFor: listenFor,
      pauseFor: pauseFor,
    );
  }

  // ── Server transcription path ────────────────────────────────────────

  Future<bool> _listenRecorded({
    required String lang,
    required void Function(String text, bool isFinal) onText,
    required void Function(String text) onDone,
    required Duration cap,
    void Function(double level)? onLevel,
    void Function(String error)? onError,
    VoidCallback? onTranscribing,
  }) async {
    final recorder = _recorder ??= AudioRecorder();
    try {
      if (!await recorder.isEncoderSupported(AudioEncoder.pcm16bits)) {
        _cloudListenOk = false;
        return false;
      }
      if (!await recorder.hasPermission()) {
        onError?.call('permission');
        // Reported as started so the caller hears about the blocked mic.
        scheduleMicrotask(() => onDone(''));
        return true;
      }
    } catch (_) {
      return false;
    }

    final session = _RecSession();
    _rec = session;
    final started = DateTime.now();
    DateTime? lastLoud;
    var speech = false;
    var floorDb = -50.0;
    var frames = 0;
    Timer? guard;

    Future<void> finish({required bool keep}) async {
      if (session.closed) return;
      session.closed = true;
      guard?.cancel();
      await session.sub?.cancel();
      try {
        await recorder.stop();
      } catch (_) {}
      if (identical(_rec, session)) _rec = null;
      if (session.cancelled) return;
      if (!keep || !speech || session.bytes.isEmpty) {
        onDone('');
        return;
      }
      onTranscribing?.call();
      var text = '';
      try {
        final wav = _wav(session.bytes.takeBytes());
        text = (await _cloudListen!(
          base64Encode(wav),
          'audio/wav',
          lang,
        ).timeout(const Duration(seconds: 20))).trim();
      } catch (_) {
        text = '';
      }
      if (session.cancelled) return;
      if (text.isEmpty) {
        // Server could not transcribe: use the device recognizer next time.
        if (_sttAvailable) _cloudListenOk = false;
      } else {
        _cloudListenOk = true;
        onText(text, true);
      }
      onDone(text);
    }

    session.stop = finish;

    try {
      final stream = await recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
          echoCancel: true,
          noiseSuppress: true,
          autoGain: true,
        ),
      );
      session.sub = stream.listen(
        (chunk) {
          if (session.closed) return;
          session.bytes.add(chunk);
          final db = _dbfs(chunk);
          final now = DateTime.now();
          frames++;
          // Learn the room noise from the first few chunks.
          if (!speech && frames <= 6) {
            floorDb = frames == 1 ? db : math.max(floorDb, db);
          }
          onLevel?.call(((db + 55) / 45).clamp(0.0, 1.0));
          final loud = db > math.max(floorDb + 10, -48);
          if (loud) {
            lastLoud = now;
            if (frames > 3) speech = true;
          }
          final ll = lastLoud;
          if (speech && ll != null && now.difference(ll) >= _silenceToStop) {
            finish(keep: true);
          } else if (!speech && now.difference(started) >= _noSpeechGiveUp) {
            finish(keep: false);
          }
        },
        onError: (Object _) => finish(keep: true),
        onDone: () => finish(keep: true),
      );
    } catch (_) {
      if (identical(_rec, session)) _rec = null;
      session.closed = true;
      return false;
    }
    guard = Timer(cap, () => finish(keep: true));
    return true;
  }

  static double _dbfs(Uint8List chunk) {
    final data = ByteData.sublistView(chunk);
    final n = chunk.length ~/ 2;
    if (n == 0) return -90;
    var sum = 0.0;
    for (var i = 0; i < n; i++) {
      final s = data.getInt16(i * 2, Endian.little) / 32768.0;
      sum += s * s;
    }
    final rms = math.sqrt(sum / n);
    return rms <= 0 ? -90 : 20 * math.log(rms) / math.ln10;
  }

  static Uint8List _wav(Uint8List pcm) {
    final len = pcm.length - pcm.length % 2;
    final out = ByteData(44 + len);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        out.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    out.setUint32(4, 36 + len, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    out.setUint32(16, 16, Endian.little);
    out.setUint16(20, 1, Endian.little); // PCM
    out.setUint16(22, 1, Endian.little); // mono
    out.setUint32(24, _sampleRate, Endian.little);
    out.setUint32(28, _sampleRate * 2, Endian.little);
    out.setUint16(32, 2, Endian.little);
    out.setUint16(34, 16, Endian.little);
    str(36, 'data');
    out.setUint32(40, len, Endian.little);
    final bytes = out.buffer.asUint8List();
    bytes.setRange(44, 44 + len, pcm);
    return bytes;
  }

  // ── On-device recognition path ───────────────────────────────────────

  Future<bool> _listenDevice({
    required String lang,
    required void Function(String text, bool isFinal) onText,
    required void Function(String text) onDone,
    required Duration listenFor,
    required Duration pauseFor,
    void Function(double level)? onLevel,
    void Function(String error)? onError,
  }) async {
    var last = '';
    var finished = false;
    void finish() {
      if (finished) return;
      finished = true;
      _onError = null;
      _onStatus = null;
      onDone(last);
    }

    _onError = (e) {
      final msg = e.errorMsg.toLowerCase();
      final fatal =
          msg.contains('permission') ||
          msg.contains('not-allowed') ||
          msg.contains('service-not-allowed') ||
          msg.contains('audio-capture') ||
          msg.contains('error_audio');
      if (fatal) onError?.call(msg);
      finish();
    };
    _onStatus = (s) {
      if (s == SpeechToText.doneStatus ||
          s == SpeechToText.notListeningStatus) {
        // Give the final result a moment to land before closing.
        Future.delayed(const Duration(milliseconds: 400), finish);
      }
    };
    try {
      await _stt.listen(
        onResult: (r) {
          last = r.recognizedWords;
          onText(last, r.finalResult);
          if (r.finalResult) finish();
        },
        onSoundLevelChange: onLevel == null
            ? null
            : (db) => onLevel(((db + 2) / 12).clamp(0.0, 1.0)),
        listenOptions: SpeechListenOptions(
          localeId: locales[lang] ?? 'en-IN',
          listenFor: listenFor,
          pauseFor: pauseFor,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (_) {
      finish();
      return false;
    }
    // Safety net in case the platform never reports done.
    Future.delayed(listenFor + const Duration(seconds: 3), () {
      if (!finished) {
        _stt.stop();
        finish();
      }
    });
    return true;
  }

  /// Stops and keeps what was heard (onDone still fires).
  Future<void> stopListening() async {
    final rec = _rec;
    if (rec != null) {
      await rec.stop?.call(keep: true);
      return;
    }
    try {
      await _stt.stop();
    } catch (_) {}
  }

  /// Stops and throws away what was heard.
  Future<void> cancelListening() async {
    final rec = _rec;
    if (rec != null) {
      rec.cancelled = true;
      await rec.stop?.call(keep: false);
    }
    _onError = null;
    _onStatus = null;
    try {
      await _stt.cancel();
    } catch (_) {}
  }

  // ── Speaking ─────────────────────────────────────────────────────────

  Future<void> _prepareTts() async {
    if (_ttsReady) return;
    _ttsReady = true;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      // Android and iOS treat 0.5 as normal speed; the browser uses 1.0.
      await _tts.setSpeechRate(kIsWeb ? 0.95 : 0.5);
    } catch (_) {}
  }

  static String _norm(String s) => s.replaceAll('_', '-').toLowerCase();

  /// Picks the most natural sounding installed voice for [lang].
  Future<Map<String, String>?> _bestVoice(String lang) async {
    if (_voiceFor.containsKey(lang)) return _voiceFor[lang];
    final locale = _norm(locales[lang] ?? 'en-IN');
    final base = locale.split('-').first;
    var voices = <Map<String, String>>[];
    // Browsers load voices lazily, so ask a few times.
    for (var i = 0; i < 6 && voices.isEmpty; i++) {
      try {
        final raw = await _tts.getVoices;
        if (raw is List) {
          voices = [
            for (final v in raw)
              if (v is Map && v['name'] != null && v['locale'] != null)
                {'name': '${v['name']}', 'locale': '${v['locale']}'},
          ];
        }
      } catch (_) {}
      if (voices.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    }
    Map<String, String>? best;
    var bestScore = 0;
    for (final v in voices) {
      final loc = _norm(v['locale']!);
      var score = 0;
      if (loc == locale) {
        score += 100;
      } else if (loc.split('-').first == base) {
        score += 40;
      } else {
        continue;
      }
      final name = v['name']!.toLowerCase();
      for (final h in _qualityHints) {
        if (name.contains(h)) score += 10;
      }
      if (name.contains('neerja') || name.contains('swara')) score += 5;
      if (name.contains('compact') || name.contains('legacy')) score -= 20;
      if (score > bestScore) {
        bestScore = score;
        best = v;
      }
    }
    if (voices.isNotEmpty) _voiceFor[lang] = best;
    return best;
  }

  /// Splits a reply into sentences.
  static List<String> sentences(String text) {
    final parts = text
        .replaceAll(RegExp(r'\s+'), ' ')
        .split(RegExp(r'(?<=[.!?।|])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? [text.trim()] : parts;
  }

  /// First sentence alone (so speech starts fast), then the rest together.
  static List<String> _chunks(String text) {
    final s = sentences(text);
    if (s.length <= 1) return s;
    return [s.first, s.skip(1).join(' ')];
  }

  /// Speaks [text] in [lang]; completes when speech ends, when
  /// [stopSpeaking] is called, or after a length based timeout.
  Future<void> speak(String text, String lang) async {
    if (text.trim().isEmpty) return;
    final gen = ++_speakGen;
    _lastLang = lang;
    final cloud = _cloudSpeak;
    if (cloud == null || _cloudSpeakOk == false) {
      await _speakDevice(text, lang, gen);
      return;
    }

    Future<Uint8List?> fetch(String s) async {
      try {
        final b64 = await cloud(s, lang).timeout(const Duration(seconds: 10));
        if (b64.isEmpty) {
          // Not configured on the server: stop asking.
          _cloudSpeakOk ??= false;
          return null;
        }
        _cloudSpeakOk = true;
        return base64Decode(b64);
      } catch (_) {
        return null;
      }
    }

    final chunks = _chunks(text);
    // Fetch the next part while the current one plays.
    var next = fetch(chunks.first);
    for (var i = 0; i < chunks.length; i++) {
      final audio = await next;
      if (gen != _speakGen) return;
      if (_cloudSpeakOk == false) {
        await _speakDevice(chunks.skip(i).join(' '), lang, gen);
        return;
      }
      if (i + 1 < chunks.length) next = fetch(chunks[i + 1]);
      if (audio == null) {
        await _speakDevice(chunks[i], lang, gen);
      } else {
        await _play(audio, chunks[i], lang, gen);
      }
    }
  }

  Future<void> _play(Uint8List wav, String text, String lang, int gen) async {
    if (gen != _speakGen) return;
    final player = _player ??= AudioPlayer();
    final done = Completer<void>();
    _playDone = done;
    void complete() {
      if (!done.isCompleted) done.complete();
    }

    final sub = player.onPlayerComplete.listen((_) => complete());
    try {
      await player.stop();
      await player.play(BytesSource(wav, mimeType: 'audio/wav'));
    } catch (_) {
      await sub.cancel();
      // Could not play the audio: use the device voice for this part.
      await _speakDevice(text, lang, gen);
      return;
    }
    // Duration from the WAV header when possible, else from text length.
    var ms = text.length * 90;
    if (wav.length > 44) {
      final rate = ByteData.sublistView(wav).getUint32(28, Endian.little);
      if (rate > 0 && rate < 1000000) {
        ms = ((wav.length - 44) * 1000 / rate).round();
      }
    }
    await done.future.timeout(
      Duration(milliseconds: ms.clamp(1000, 60000) + 2500),
      onTimeout: () {},
    );
    await sub.cancel();
  }

  Future<void> _speakDevice(String text, String lang, int gen) async {
    if (lang.isEmpty) lang = _lastLang;
    await _prepareTts();
    try {
      await _tts.setLanguage(locales[lang] ?? 'en-IN');
      final voice = await _bestVoice(lang);
      if (voice != null) await _tts.setVoice(voice);
    } catch (_) {}
    // Sentence by sentence so long replies do not trip browser limits.
    for (final s in sentences(text)) {
      if (gen != _speakGen) return;
      await _speakOne(s);
    }
  }

  Future<void> _speakOne(String text) async {
    final done = Completer<void>();
    void complete() {
      if (!done.isCompleted) done.complete();
    }

    _tts.setCompletionHandler(complete);
    _tts.setCancelHandler(complete);
    _tts.setErrorHandler((_) => complete());
    // Not awaited: on some platforms the speak future never completes after
    // an error, so the handlers and the timeout below decide.
    unawaited(
      _tts.speak(text).catchError((Object _) {
        complete();
        return null;
      }),
    );
    final ms = (text.length * 90).clamp(2500, 30000);
    await done.future.timeout(Duration(milliseconds: ms), onTimeout: () {});
  }

  Future<void> stopSpeaking() async {
    _speakGen++;
    final d = _playDone;
    if (d != null && !d.isCompleted) d.complete();
    try {
      await _player?.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

class _RecSession {
  final bytes = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? sub;
  Future<void> Function({required bool keep})? stop;
  bool closed = false;
  bool cancelled = false;
}
