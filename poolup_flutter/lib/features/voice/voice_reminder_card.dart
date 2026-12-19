import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../client.dart';
import '../../data/errors.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';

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
  String _lang = 'te';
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
      showError(e, 'Could not play the reminder');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.record_voice_over_rounded,
                  color: PoolUpColors.primaryGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Voice reminder',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Hear tomorrow\'s ride reminder in your language. '
              'Powered by Gnani · Telugu / Hindi / English',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'te', label: Text('తెలుగు')),
                ButtonSegment(value: 'hi', label: Text('हिंदी')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {_lang},
              onSelectionChanged: (v) => setState(() => _lang = v.first),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _busy ? null : _play,
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(_busy ? 'Loading...' : 'Play reminder'),
              ),
            ),
            if (_text != null) ...[
              const SizedBox(height: 10),
              Text(_text!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
