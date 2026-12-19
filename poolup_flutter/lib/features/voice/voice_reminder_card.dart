import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../client.dart';
import '../../data/errors.dart';
import '../../providers/app_providers.dart';
import '../../design/components.dart';
import '../../l10n/locale_provider.dart';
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
  Widget build(BuildContext context) {
    ref.watch(langProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.record_voice_over_rounded,
                size: 20,
                color: PoolUpColors.primaryInk,
              ),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Text(ref.t('voice_reminder'), style: AppText.headline(context)),
              ),
            ],
          ),
          const SizedBox(height: Gap.s4),
          Text(
            '${ref.t('voice_reminder_body')} ${ref.t('c_powered_gnani')}',
            style: AppText.caption(context),
          ),
          const SizedBox(height: Gap.s12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'te', label: Text('తెలుగు')),
                ButtonSegment(value: 'hi', label: Text('हिंदी')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {_lang},
              onSelectionChanged: (v) => setState(() => _picked = v.first),
            ),
          ),
          const SizedBox(height: Gap.s12),
          SecondaryButton(
            label: _busy ? ref.t('loading') : ref.t('play_reminder'),
            icon: Icons.volume_up_rounded,
            onPressed: _busy ? null : _play,
          ),
          if (_text != null) ...[
            const SizedBox(height: Gap.s12),
            Text(_text!, style: AppText.body(context)),
          ],
        ],
      ),
    );
  }
}
