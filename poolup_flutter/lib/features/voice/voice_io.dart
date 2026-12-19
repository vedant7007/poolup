import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Device speech in and out: speech_to_text (Web Speech API on web) for
/// listening and flutter_tts for speaking. One recognizer for the app.
class VoiceIO {
  VoiceIO._();
  static final VoiceIO instance = VoiceIO._();

  static const locales = {'en': 'en-IN', 'hi': 'hi-IN', 'te': 'te-IN'};

  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool? _available;
  void Function(String error)? _onError;
  void Function(String status)? _onStatus;

  bool get isListening => _stt.isListening;

  /// True when the browser or phone can recognise speech. Cached.
  Future<bool> init() async {
    if (_available != null) return _available!;
    try {
      _available = await _stt
          .initialize(
            onError: (SpeechRecognitionError e) => _onError?.call(e.errorMsg),
            onStatus: (s) => _onStatus?.call(s),
          )
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
    } catch (_) {
      _available = false;
    }
    return _available!;
  }

  /// Listens once in [lang] (en, hi, te). [onText] gets partial and final
  /// text; [onDone] fires once when listening ends, with the last text.
  Future<bool> listen({
    required String lang,
    required void Function(String text, bool isFinal) onText,
    required void Function(String text) onDone,
    Duration listenFor = const Duration(seconds: 12),
  }) async {
    if (!await init()) return false;
    var last = '';
    var finished = false;
    void finish() {
      if (finished) return;
      finished = true;
      _onError = null;
      _onStatus = null;
      onDone(last);
    }

    _onError = (_) => finish();
    _onStatus = (s) {
      if (s == SpeechToText.doneStatus ||
          s == SpeechToText.notListeningStatus) {
        // Give the final result a moment to land before closing.
        Future.delayed(const Duration(milliseconds: 300), finish);
      }
    };
    try {
      await _stt.listen(
        onResult: (r) {
          last = r.recognizedWords;
          onText(last, r.finalResult);
          if (r.finalResult) finish();
        },
        listenOptions: SpeechListenOptions(
          localeId: locales[lang] ?? 'en-IN',
          listenFor: listenFor,
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } catch (_) {
      finish();
      return false;
    }
    // Safety net in case the platform never reports done.
    Future.delayed(listenFor + const Duration(seconds: 2), () {
      if (!finished) {
        _stt.stop();
        finish();
      }
    });
    return true;
  }

  Future<void> stopListening() => _stt.stop();

  /// Speaks [text] in [lang] and completes when speech ends (or after a
  /// length-based timeout when the platform does not report completion).
  Future<void> speak(String text, String lang) async {
    final done = Completer<void>();
    void complete() {
      if (!done.isCompleted) done.complete();
    }

    _tts.setCompletionHandler(complete);
    _tts.setCancelHandler(complete);
    _tts.setErrorHandler((_) => complete());
    try {
      await _tts.setLanguage(locales[lang] ?? 'en-IN');
      await _tts.setSpeechRate(0.9);
      await _tts.speak(text);
    } catch (_) {
      complete();
    }
    final ms = (text.length * 75).clamp(1500, 20000);
    await done.future.timeout(Duration(milliseconds: ms), onTimeout: () {});
  }

  Future<void> stopSpeaking() => _tts.stop();
}
