import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../client.dart';
import '../../data/errors.dart';
import '../../providers/app_providers.dart';
import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../theme/app_theme.dart';
import 'voice_assistant_screen.dart' show ListeningRings;
import 'voice_intent.dart';
import 'voice_io.dart';

enum _CallStep {
  idle,
  speaking,
  listening,
  sending,
  confirmed,
  declined,
  unclear,
}

/// In-app voice reminder: the server writes tomorrow's reminder in
/// English, Hindi or Telugu, the phone/browser speaks it, then listens for
/// a yes or no and sends it to the same confirm logic the Gnani voice
/// agent uses (VoiceEndpoint.confirm).
class VoiceReminderCard extends ConsumerStatefulWidget {
  const VoiceReminderCard({super.key});

  @override
  ConsumerState<VoiceReminderCard> createState() => _VoiceReminderCardState();
}

class _VoiceReminderCardState extends ConsumerState<VoiceReminderCard> {
  final _io = VoiceIO.instance;
  String? _picked; // user's own pick; otherwise follow the app language
  String get _lang => _picked ?? voiceCode(ref.read(langProvider));
  String? _text;
  bool _hasRide = false;
  _CallStep _step = _CallStep.idle;
  String _heard = '';

  @override
  void dispose() {
    _io.stopSpeaking();
    _io.stopListening();
    super.dispose();
  }

  void _set(_CallStep s) {
    if (mounted) setState(() => _step = s);
  }

  Future<void> _play() async {
    final riderId = ref.read(sessionProvider).riderId;
    if (riderId == null) return;
    _io.useRepo(ref.read(repoProvider));
    setState(() {
      _step = _CallStep.speaking;
      _heard = '';
    });
    try {
      final prompt = await client.voice.reminderScript(riderId, _lang);
      if (!mounted) return;
      setState(() {
        _text = prompt.text;
        _hasRide = prompt.hasRide;
      });
      await _io.speak(prompt.text, _lang);
      if (!mounted) return;
      if (!prompt.hasRide) return _set(_CallStep.idle);
      await _listen();
    } catch (e) {
      showError(e, tr('err_reminder', ref.read(langProvider)));
      _set(_CallStep.idle);
    }
  }

  Future<void> _listen() async {
    _set(_CallStep.listening);
    final started = await _io.listen(
      lang: _lang,
      listenFor: const Duration(seconds: 8),
      onText: (text, _) {
        if (mounted) setState(() => _heard = text);
      },
      onDone: (text) {
        if (!mounted) return;
        final answer = VoiceIntentParser.yesNo(text);
        if (answer == null) return _set(_CallStep.unclear);
        _answer(answer, heard: text);
      },
    );
    if (!started) _set(_CallStep.unclear);
  }

  /// Sends the answer through VoiceEndpoint.confirm with the rider's
  /// phone, exactly like the voice agent webhook does.
  Future<void> _answer(bool coming, {String? heard}) async {
    final riderId = ref.read(sessionProvider).riderId;
    if (riderId == null) return;
    setState(() {
      _step = _CallStep.sending;
      if (heard != null) _heard = heard;
    });
    try {
      final rider = await ref.read(repoProvider).getRider(riderId);
      final ok = await client.voice.confirm(rider.phone, coming ? 'yes' : 'no');
      if (!ok) {
        // Fall back to the app path (same engine, via 'voice').
        await ref.read(repoProvider).confirmTomorrow(riderId, coming, 'voice');
      }
      ref.invalidate(dashboardProvider);
      _set(coming ? _CallStep.confirmed : _CallStep.declined);
    } catch (e) {
      showError(e, tr('err_confirm', ref.read(langProvider)));
      _set(_CallStep.unclear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy =
        _step == _CallStep.speaking ||
        _step == _CallStep.listening ||
        _step == _CallStep.sending;
    final showAnswer =
        _hasRide && _step != _CallStep.idle && _step != _CallStep.speaking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TonightCall(
          lang: _lang,
          onLang: (v) => setState(() {
            _picked = v;
            _text = null;
            _step = _CallStep.idle;
          }),
          onPlay: busy ? null : _play,
          busy: _step == _CallStep.speaking || _step == _CallStep.sending,
          transcript: _text,
        ),
        AnimatedSize(
          duration: Motion.medium,
          curve: Motion.curve,
          alignment: Alignment.topCenter,
          child: showAnswer
              ? Padding(
                  padding: const EdgeInsets.only(top: Gap.s8),
                  child: _AnswerPanel(
                    step: _step,
                    heard: _heard,
                    onYes: () => _answer(true),
                    onNo: () => _answer(false),
                    onListen: _listen,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _AnswerPanel extends ConsumerWidget {
  const _AnswerPanel({
    required this.step,
    required this.heard,
    required this.onYes,
    required this.onNo,
    required this.onListen,
  });

  final _CallStep step;
  final String heard;
  final VoidCallback onYes, onNo, onListen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = step == _CallStep.confirmed || step == _CallStep.declined;
    final (IconData icon, Color color, String title) = switch (step) {
      _CallStep.confirmed => (
        Icons.check_circle_rounded,
        M.primaryInk,
        ref.t('v_call_confirmed'),
      ),
      _CallStep.declined => (
        Icons.event_busy_rounded,
        M.streakOrange,
        ref.t('v_call_declined'),
      ),
      _CallStep.unclear => (
        Icons.hearing_disabled_rounded,
        M.secondary,
        ref.t('v_call_unclear'),
      ),
      _ => (Icons.mic_rounded, M.primaryInk, ref.t('v_call_listening')),
    };
    return AppCard(
      padding: const EdgeInsets.all(Gap.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (step == _CallStep.listening)
                      const Positioned.fill(child: ListeningRings()),
                    if (step == _CallStep.sending)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: M.primaryInk,
                        ),
                      )
                    else
                      Icon(icon, color: color, size: 22),
                  ],
                ),
              ),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.headline(context)),
                    if (heard.isNotEmpty)
                      Text(
                        ref.t('v_call_heard', {'text': heard}),
                        style: AppText.caption(context),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (!done && step != _CallStep.sending) ...[
            const SizedBox(height: Gap.s12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: ref.t('v_yes'),
                    icon: Icons.check_rounded,
                    onPressed: onYes,
                  ),
                ),
                const SizedBox(width: Gap.s8),
                Expanded(
                  child: SecondaryButton(
                    label: ref.t('v_no'),
                    icon: Icons.close_rounded,
                    onPressed: onNo,
                  ),
                ),
              ],
            ),
            if (step == _CallStep.unclear)
              Align(
                alignment: Alignment.centerLeft,
                child: TextLink(
                  ref.t('v_listen_again'),
                  onTap: onListen,
                  icon: Icons.mic_rounded,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
