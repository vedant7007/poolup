import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../client.dart';
import '../../data/errors.dart';
import '../../providers/app_providers.dart';
import '../../design/signature.dart';
import '../../l10n/locale_provider.dart';

/// In-app voice reminder: the server writes tomorrow's reminder in
/// English, Hindi or Telugu and the phone/browser speaks it.
class VoiceReminderCard extends ConsumerStatefulWidget {
  const VoiceReminderCard({super.key});

  @override
  ConsumerState<VoiceReminderCard> createState() => _VoiceReminderCardState();
}

class _VoiceReminderCardState extends ConsumerState<VoiceReminderCard> {
  static const _locales = {'en': 'en-IN', 'hi': 'hi-IN', 'te': 'te-IN'};
  final _tts = FlutterTts();
  String? _picked; // user's own pick; otherwise follow the app language
  String get _lang => _picked ?? voiceCode(ref.read(langProvider));
  String? _text;
  bool _busy = false;

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _play() async {
    final riderId = ref.read(sessionProvider).riderId;
    if (riderId == null) return;
    setState(() => _busy = true);
    try {
      final prompt = await client.voice.reminderScript(riderId, _lang);
      setState(() => _text = prompt.text);
      await _tts.setLanguage(_locales[_lang]!);
      await _tts.setSpeechRate(0.9);
      await _tts.speak(prompt.text);
    } catch (e) {
      showError(e, tr('err_reminder', ref.read(langProvider)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TonightCall(
    lang: _lang,
    onLang: (v) => setState(() {
      _picked = v;
      _text = null;
    }),
    onPlay: _busy ? null : _play,
    busy: _busy,
    transcript: _text,
  );
}
