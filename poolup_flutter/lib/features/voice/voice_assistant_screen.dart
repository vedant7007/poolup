import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:poolup_client/poolup_client.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import 'voice_io.dart';

/// Where the conversation is right now.
enum VoicePhase { idle, listening, thinking, speaking, error }

class _Msg {
  const _Msg(this.text, {required this.mine});
  final String text;
  final bool mine;
}

/// "Talk to PoolUp": a hands-free conversation with the PoolUp assistant.
///
/// One tap starts the loop: listen, send the words to the server agent,
/// speak the reply, listen again. Tapping the orb interrupts speech or
/// stops listening. Typing works too.
class VoiceAssistantScreen extends ConsumerStatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  ConsumerState<VoiceAssistantScreen> createState() =>
      _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAssistantScreen> {
  static const _listenFor = Duration(seconds: 30);
  static const _pauseFor = Duration(milliseconds: 2500);
  static const _replyTimeout = Duration(seconds: 30);

  final _io = VoiceIO.instance;
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];

  VoicePhase _phase = VoicePhase.idle;
  bool? _micAvailable;
  bool _micBlocked = false;

  /// True while the hands-free loop should keep listening after replies.
  bool _conversing = false;
  bool _greeted = false;
  bool _muted = false;
  bool _sos = false;
  int _misses = 0;

  /// Bumped whenever the current step is abandoned, so late callbacks from
  /// speech, network or timers are ignored.
  int _turn = 0;
  String _live = '';
  double _level = 0;
  String? _hint;

  (double, double)? _pos;
  DateTime? _posAt;
  bool _askedLocation = false;

  AppLang get _lang => ref.read(langProvider);
  String get _code => voiceCode(_lang);
  String _t(String key, [Map<String, Object> args = const {}]) =>
      tr(key, _lang, args);

  @override
  void initState() {
    super.initState();
    _io.useRepo(ref.read(repoProvider));
    _io.init().then((ok) {
      if (mounted) setState(() => _micAvailable = ok);
    });
    ref.listenManual<AppLang>(langProvider, (prev, next) {
      // Switching language mid sentence: listen again in the new language.
      if (prev != next && _phase == VoicePhase.listening) {
        _io.cancelListening().then((_) {
          if (mounted) _listen();
        });
      }
    });
  }

  @override
  void dispose() {
    _turn++;
    _io.cancelListening();
    _io.stopSpeaking();
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _canListen => _micAvailable == true && !_micBlocked;

  void _setPhase(VoicePhase p) {
    if (mounted) setState(() => _phase = p);
  }

  void _add(_Msg m) {
    setState(() => _msgs.add(m));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: Motion.slow,
          curve: Motion.curve,
        );
      }
    });
  }

  Future<void> _say(String text, [String? lang]) async {
    if (_muted || text.trim().isEmpty) return;
    final code = const {'en', 'hi', 'te'}.contains(lang) ? lang! : _code;
    await _io.speak(text, code);
  }

  // ── Orb and loop ──────────────────────────────────────────────────────

  Future<void> _onOrbTap() async {
    switch (_phase) {
      case VoicePhase.idle:
      case VoicePhase.error:
        await _startConversation();
      case VoicePhase.listening:
        await _endConversation();
      case VoicePhase.thinking:
        _turn++;
        _conversing = false;
        _setPhase(VoicePhase.idle);
      case VoicePhase.speaking:
        // Barge in: stop talking and let the person speak.
        _turn++;
        await _io.stopSpeaking();
        if (_canListen) {
          _conversing = true;
          _misses = 0;
          await _listen();
        } else {
          _setPhase(VoicePhase.idle);
        }
    }
  }

  Future<void> _startConversation() async {
    // The person may have allowed the mic in settings since the last try:
    // a tap on the orb asks again instead of staying blocked for good.
    if (_micBlocked && _micAvailable == true) _micBlocked = false;
    if (!_canListen) {
      setState(() => _hint = _micBlocked ? 'k_mic_blocked' : 'k_no_mic');
      _inputFocus.requestFocus();
      return;
    }
    setState(() => _hint = null);
    _conversing = true;
    _misses = 0;
    if (!_greeted && !_muted) {
      _greeted = true;
      final turn = ++_turn;
      _setPhase(VoicePhase.speaking);
      await _say(_t('k_greet_spoken', {'name': _firstName()}).replaceAll(' .', '.'));
      if (!mounted || turn != _turn) return;
    }
    await _listen();
  }

  Future<void> _endConversation() async {
    _turn++;
    _conversing = false;
    await _io.cancelListening();
    await _io.stopSpeaking();
    if (!mounted) return;
    setState(() {
      _phase = VoicePhase.idle;
      _live = '';
      _level = 0;
    });
  }

  Future<void> _listen() async {
    final turn = ++_turn;
    await _io.stopSpeaking();
    if (!mounted || turn != _turn) return;
    setState(() {
      _phase = VoicePhase.listening;
      _live = '';
      _level = 0;
    });
    final started = await _io.listen(
      lang: _code,
      listenFor: _listenFor,
      pauseFor: _pauseFor,
      onText: (text, _) {
        if (mounted && turn == _turn) setState(() => _live = text);
      },
      onLevel: (l) {
        if (mounted && turn == _turn) {
          setState(() => _level = _level * 0.5 + l * 0.5);
        }
      },
      onError: (e) {
        if (turn == _turn) _micBlocked = true;
      },
      onTranscribing: () {
        if (mounted && turn == _turn) {
          setState(() {
            _phase = VoicePhase.thinking;
            _level = 0;
          });
        }
      },
      onDone: (text) {
        if (mounted && turn == _turn) _afterListen(text);
      },
    );
    if (!started && mounted && turn == _turn) {
      setState(() {
        _micAvailable = false;
        _conversing = false;
        _phase = VoicePhase.idle;
        _hint = 'k_no_mic';
      });
    }
  }

  void _afterListen(String text) {
    setState(() {
      _live = '';
      _level = 0;
    });
    if (_micBlocked) {
      _conversing = false;
      setState(() {
        _phase = VoicePhase.error;
        _hint = 'k_mic_blocked';
      });
      return;
    }
    final said = text.trim();
    if (said.isEmpty) {
      _onNoMatch();
      return;
    }
    _misses = 0;
    _send(said);
  }

  /// Nothing understood: ask once more, then rest.
  Future<void> _onNoMatch() async {
    if (!_conversing) {
      _setPhase(VoicePhase.idle);
      return;
    }
    _misses++;
    if (_misses >= 2) {
      _conversing = false;
      _misses = 0;
      setState(() {
        _phase = VoicePhase.idle;
        _hint = 'k_gave_up';
      });
      return;
    }
    final turn = ++_turn;
    _setPhase(VoicePhase.speaking);
    await _say(_t('k_retry_prompt'));
    if (!mounted || turn != _turn) return;
    await _listen();
  }

  Future<void> _send(String text) async {
    final riderId = ref.read(sessionProvider).riderId;
    _add(_Msg(text, mine: true));
    if (riderId == null) {
      _conversing = false;
      _add(_Msg(_t('k_login_needed'), mine: false));
      _setPhase(VoicePhase.error);
      return;
    }
    final turn = ++_turn;
    final lang = _code;
    setState(() {
      _phase = VoicePhase.thinking;
      _hint = null;
    });

    p.AssistantReply? reply;
    try {
      final pos = await _location();
      if (!mounted || turn != _turn) return;
      reply = await ref
          .read(repoProvider)
          .assistantChat(riderId, text, lang, lat: pos?.$1, lng: pos?.$2)
          .timeout(_replyTimeout);
    } catch (_) {
      reply = null;
    }
    if (!mounted || turn != _turn) return;

    if (reply == null || reply.text.trim().isEmpty) {
      final msg = _t('k_net_error');
      _conversing = false;
      _add(_Msg(msg, mine: false));
      _setPhase(VoicePhase.speaking);
      await _say(msg);
      if (mounted && turn == _turn) _setPhase(VoicePhase.error);
      return;
    }

    _add(_Msg(reply.text.trim(), mine: false));
    if (reply.sosRaised) setState(() => _sos = true);
    final route = _routeFor(reply.action, reply.actionArg);
    _setPhase(VoicePhase.speaking);
    final speaking = _say(reply.text, reply.language);

    if (route != null) {
      // Let the reply start, then open the screen; speech carries on.
      await Future.any([
        speaking,
        Future<void>.delayed(const Duration(milliseconds: 2500)),
      ]);
      if (!mounted || turn != _turn) return;
      _turn++;
      _conversing = false;
      _setPhase(VoicePhase.idle);
      unawaited(context.push(route));
      return;
    }

    await speaking;
    if (!mounted || turn != _turn) return;
    if (_conversing && _canListen) {
      // A short gap so the phone does not hear the end of its own voice.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted || turn != _turn) return;
      await _listen();
    } else {
      _setPhase(VoicePhase.idle);
    }
  }

  String? _routeFor(String? action, String? arg) {
    switch (action) {
      case 'open_live':
        return '/live';
      case 'open_sos':
        return '/safety';
      case 'open_ride':
        final id = int.tryParse(arg ?? '');
        return id == null ? null : '/ride/$id';
      case 'open_schedule':
        return '/schedule';
      case 'open_rewards':
        return '/rewards';
    }
    return null;
  }

  Future<void> _submitText([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _phase == VoicePhase.thinking) return;
    _input.clear();
    if (_phase == VoicePhase.listening || _phase == VoicePhase.speaking) {
      _turn++;
      await _io.cancelListening();
      await _io.stopSpeaking();
    }
    if (!mounted) return;
    await _send(text);
  }

  Future<void> _newChat() async {
    await _endConversation();
    if (!mounted) return;
    final riderId = ref.read(sessionProvider).riderId;
    setState(() {
      _msgs.clear();
      _sos = false;
      _hint = null;
      _greeted = false;
      _misses = 0;
    });
    if (riderId != null) {
      try {
        await ref
            .read(repoProvider)
            .assistantReset(riderId)
            .timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(_t('k_new_chat_done'))));
  }

  Future<void> _toggleMute() async {
    setState(() => _muted = !_muted);
    if (_muted && _phase == VoicePhase.speaking) await _io.stopSpeaking();
  }

  // ── Location: best effort, never blocks for more than 3 s ─────────────

  Future<(double, double)?> _location() async {
    final at = _posAt;
    if (_pos != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 2)) {
      return _pos;
    }
    try {
      final fresh = await _readLocation().timeout(const Duration(seconds: 3));
      if (fresh != null) {
        _pos = fresh;
        _posAt = DateTime.now();
      }
      return fresh ?? _pos;
    } catch (_) {
      return _pos;
    }
  }

  Future<(double, double)?> _readLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied && !_askedLocation) {
      _askedLocation = true;
      perm = await Geolocator.requestPermission();
    }
    if (perm != LocationPermission.whileInUse &&
        perm != LocationPermission.always) {
      return null;
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 3),
      ),
    );
    return (pos.latitude, pos.longitude);
  }

  Future<void> _call112() async {
    try {
      await launchUrl(Uri(scheme: 'tel', path: '112'));
    } catch (_) {}
  }

  String _firstName() {
    final name = ref.read(dashboardProvider).value?.rider.name ?? '';
    return name.split(' ').first;
  }

  // ── UI ────────────────────────────────────────────────────────────────

  String _statusKey() {
    if (_hint != null && _phase != VoicePhase.listening) return _hint!;
    if (_micAvailable == false && _phase == VoicePhase.idle) return 'k_no_mic';
    return switch (_phase) {
      VoicePhase.idle => 'k_state_idle',
      VoicePhase.listening => 'k_state_listening',
      VoicePhase.thinking => 'k_state_thinking',
      VoicePhase.speaking => 'k_state_speaking',
      VoicePhase.error => 'k_state_error',
    };
  }

  String _orbLabelKey() => switch (_phase) {
    VoicePhase.idle || VoicePhase.error => 'k_sem_start',
    VoicePhase.listening => 'k_sem_stop',
    VoicePhase.thinking => 'k_sem_cancel',
    VoicePhase.speaking => 'k_sem_interrupt',
  };

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final dash = ref.watch(dashboardProvider).value;
    final name = dash?.rider.name.split(' ').first ?? '';
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bigText = AppText.body(context).copyWith(fontSize: 18, height: 1.4);
    const chips = [
      'k_chip_bus',
      'k_chip_book',
      'k_chip_when',
      'k_chip_save',
      'k_chip_help',
    ];
    final active = _conversing || _phase != VoicePhase.idle;

    return Scaffold(
      backgroundColor: M.background,
      appBar: AppBar(
        backgroundColor: M.background,
        surfaceTintColor: Colors.transparent,
        title: Text(ref.t('k_title'), style: AppText.headline(context)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.s4),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: M.danger,
                foregroundColor: Colors.white,
                minimumSize: const Size(Gap.minTap, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () {
                HapticFeedback.heavyImpact();
                _send('SOS. I am in danger, I need help now.');
              },
              icon: const Icon(Icons.sos_rounded, size: 20),
              label: const Text(
                'SOS',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          IconButton(
            tooltip: ref.t(_muted ? 'k_unmute' : 'k_mute'),
            constraints: const BoxConstraints(
              minWidth: Gap.minTap,
              minHeight: Gap.minTap,
            ),
            onPressed: _toggleMute,
            icon: Icon(
              _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: _muted ? M.danger : M.secondary,
            ),
          ),
          IconButton(
            tooltip: ref.t('k_new_chat'),
            constraints: const BoxConstraints(
              minWidth: Gap.minTap,
              minHeight: Gap.minTap,
            ),
            onPressed: _newChat,
            icon: Icon(Icons.add_comment_outlined, color: M.secondary),
          ),
          const SizedBox(width: Gap.s4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                0,
                Gap.screen,
                Gap.s8,
              ),
              child: _LangSelector(
                lang: lang,
                label: ref.t('k_lang_label'),
                onPick: (l) => ref.read(langProvider.notifier).set(l),
              ),
            ),
            if (_sos)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  0,
                  Gap.screen,
                  Gap.s8,
                ),
                child: _SosBanner(
                  onCall: _call112,
                  onSafety: () => context.push('/safety'),
                  onDismiss: () => setState(() => _sos = false),
                ),
              ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  Gap.s8,
                  Gap.screen,
                  Gap.s16,
                ),
                children: [
                  _Bubble(
                    text: tr('k_greet', lang, {
                      'name': name,
                    }).replaceAll(' .', '.').replaceAll(' ।', '।'),
                    mine: false,
                    label: ref.t('k_poolup'),
                    style: bigText,
                  ),
                  for (final m in _msgs)
                    _Bubble(
                      text: m.text,
                      mine: m.mine,
                      label: m.mine ? ref.t('k_you') : ref.t('k_poolup'),
                      style: bigText,
                    ),
                  if (_phase == VoicePhase.thinking)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: Gap.s8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _TypingDots(),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: M.card,
                border: Border(top: BorderSide(color: M.cardBorder)),
              ),
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s16,
                Gap.screen,
                Gap.s16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: VoiceOrb(
                      phase: _phase,
                      level: _level,
                      disabled: _micAvailable == false || _micBlocked,
                      size: keyboardOpen ? 72 : 128,
                      semanticLabel: ref.t(_orbLabelKey()),
                      onTap: _onOrbTap,
                    ),
                  ),
                  const SizedBox(height: Gap.s12),
                  Semantics(
                    liveRegion: true,
                    child: AnimatedSwitcher(
                      duration: Motion.medium,
                      child: Text(
                        ref.t(_statusKey()),
                        key: ValueKey('${_statusKey()}$lang'),
                        textAlign: TextAlign.center,
                        style: AppText.headline(context).copyWith(
                          fontSize: 19,
                          color: _phase == VoicePhase.error
                              ? M.danger
                              : M.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  if (_phase == VoicePhase.listening && _live.isNotEmpty) ...[
                    const SizedBox(height: Gap.s8),
                    Text(
                      '"$_live"',
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: bigText.copyWith(
                        color: M.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (active)
                    Center(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(Gap.minTap, Gap.minTap),
                          foregroundColor: M.textSecondary,
                        ),
                        onPressed: _endConversation,
                        icon: const Icon(Icons.stop_circle_outlined),
                        label: Text(ref.t('k_end')),
                      ),
                    )
                  else
                    const SizedBox(height: Gap.s8),
                  if (!keyboardOpen) ...[
                    Text(
                      ref.t('k_suggest'),
                      style: AppText.sectionLabel(context),
                    ),
                    const SizedBox(height: Gap.s8),
                    SizedBox(
                      height: Gap.minTap,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: chips.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: Gap.s8),
                        itemBuilder: (_, i) => _Chip(
                          label: ref.t(chips[i]),
                          danger: chips[i] == 'k_chip_help',
                          onTap: () => _submitText(tr(chips[i], lang)),
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.s12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          focusNode: _inputFocus,
                          onSubmitted: (_) => _submitText(),
                          textInputAction: TextInputAction.send,
                          minLines: 1,
                          maxLines: 3,
                          style: bigText,
                          decoration: InputDecoration(
                            hintText: ref.t('k_type_hint'),
                            filled: true,
                            fillColor: M.raised,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: Gap.s16,
                              vertical: Gap.s12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Gap.s8),
                      IconButton.filled(
                        tooltip: ref.t('k_send'),
                        style: IconButton.styleFrom(
                          backgroundColor: M.primary,
                          foregroundColor: M.onPrimary,
                          minimumSize: const Size(52, 52),
                        ),
                        onPressed: _phase == VoicePhase.thinking
                            ? null
                            : _submitText,
                        icon: const Icon(Icons.arrow_upward_rounded, size: 26),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// EN / हिं / తె segmented picker with large targets.
class _LangSelector extends StatelessWidget {
  const _LangSelector({
    required this.lang,
    required this.label,
    required this.onPick,
  });

  final AppLang lang;
  final String label;
  final ValueChanged<AppLang> onPick;

  static const _items = [
    (AppLang.en, 'EN', 'English'),
    (AppLang.hi, 'हिं', 'हिंदी'),
    (AppLang.te, 'తె', 'తెలుగు'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppText.label(context)),
        const SizedBox(width: Gap.s12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(Gap.s4),
            decoration: BoxDecoration(
              color: M.raised,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: M.cardBorder),
            ),
            child: Row(
              children: [
                for (final (l, short, full) in _items)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: l == lang,
                      label: full,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onPick(l),
                        child: AnimatedContainer(
                          duration: Motion.medium,
                          curve: Motion.curve,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: l == lang ? M.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ExcludeSemantics(
                            child: Text(
                              short,
                              style: AppText.label(context).copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: l == lang ? M.onPrimary : M.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SosBanner extends ConsumerWidget {
  const _SosBanner({
    required this.onCall,
    required this.onSafety,
    required this.onDismiss,
  });

  final VoidCallback onCall;
  final VoidCallback onSafety;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(Gap.s16),
        decoration: BoxDecoration(
          color: M.danger,
          borderRadius: BorderRadius.circular(Gap.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(width: Gap.s8),
                Expanded(
                  child: Text(
                    ref.t('k_sos_banner'),
                    style: AppText.headline(context).copyWith(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: ref.t('k_dismiss'),
                  onPressed: onDismiss,
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: Gap.s4),
            Text(
              ref.t('k_sos_body'),
              style: AppText.body(context).copyWith(color: Colors.white),
            ),
            const SizedBox(height: Gap.s12),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: M.danger,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Gap.buttonRadius),
                  ),
                ),
                onPressed: onCall,
                icon: const Icon(Icons.call_rounded, size: 26),
                label: Text(ref.t('k_call_112')),
              ),
            ),
            const SizedBox(height: Gap.s8),
            SizedBox(
              height: Gap.minTap,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Gap.buttonRadius),
                  ),
                ),
                onPressed: onSafety,
                child: Text(ref.t('k_open_safety')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The big round talk button. Breathes when idle, swells with the mic
/// level while listening, spins while thinking, ripples while speaking.
class VoiceOrb extends StatefulWidget {
  const VoiceOrb({
    super.key,
    required this.phase,
    required this.level,
    required this.onTap,
    required this.semanticLabel,
    this.size = 128,
    this.disabled = false,
  });

  final VoicePhase phase;
  final double level;
  final VoidCallback onTap;
  final String semanticLabel;
  final double size;
  final bool disabled;

  @override
  State<VoiceOrb> createState() => _VoiceOrbState();
}

class _VoiceOrbState extends State<VoiceOrb>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  IconData get _icon {
    if (widget.disabled && widget.phase == VoicePhase.idle) {
      return Icons.mic_off_rounded;
    }
    return switch (widget.phase) {
      VoicePhase.idle => Icons.mic_rounded,
      VoicePhase.listening => Icons.mic_rounded,
      VoicePhase.thinking => Icons.more_horiz_rounded,
      VoicePhase.speaking => Icons.volume_up_rounded,
      VoicePhase.error => Icons.refresh_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final off = widget.disabled && widget.phase == VoicePhase.idle;
    final fill = off
        ? M.raised
        : widget.phase == VoicePhase.error
        ? M.danger
        : M.primary;
    final iconColor = off
        ? M.muted
        : widget.phase == VoicePhase.error
        ? Colors.white
        : M.onPrimary;
    final box = widget.size * 1.45;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: box,
          height: box,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: _OrbPainter(
                t: _c.value,
                phase: off ? VoicePhase.idle : widget.phase,
                level: widget.level,
                core: widget.size / 2,
                fill: fill,
                ring: M.primaryInk,
                still: off,
              ),
              child: Center(
                child: Icon(_icon, color: iconColor, size: widget.size * 0.36),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.t,
    required this.phase,
    required this.level,
    required this.core,
    required this.fill,
    required this.ring,
    required this.still,
  });

  final double t;
  final VoicePhase phase;
  final double level;
  final double core;
  final Color fill;
  final Color ring;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    final wave = math.sin(t * 2 * math.pi);
    var r = core;

    switch (phase) {
      case VoicePhase.idle:
        if (!still) r = core * (1 + 0.025 * wave);
      case VoicePhase.listening:
        // Mic level where the platform gives one, else a steady pulse.
        final l = level > 0.02 ? level : 0.25 + 0.15 * wave;
        r = core * (1 + 0.1 * l);
        canvas.drawCircle(
          c,
          r + (maxR - r) * (0.35 + 0.65 * l),
          Paint()..color = fill.withValues(alpha: 0.16),
        );
        for (var i = 0; i < 2; i++) {
          final p = (t * 1.5 + i * 0.5) % 1.0;
          final rr = r + (maxR - r) * Curves.easeOutCubic.transform(p);
          canvas.drawCircle(
            c,
            rr,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = ring.withValues(alpha: (1 - p) * 0.55),
          );
        }
      case VoicePhase.thinking:
        final arcR = core + 10;
        canvas.drawCircle(
          c,
          arcR,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = ring.withValues(alpha: 0.15),
        );
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: arcR),
          t * 2 * math.pi * 1.5,
          math.pi * 0.6,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 4
            ..color = ring,
        );
      case VoicePhase.speaking:
        r = core * (1 + 0.04 * wave);
        for (var i = 0; i < 3; i++) {
          final p = (t + i / 3) % 1.0;
          final rr = core + (maxR - core) * p;
          canvas.drawCircle(
            c,
            rr,
            Paint()..color = fill.withValues(alpha: (1 - p) * 0.22),
          );
        }
      case VoicePhase.error:
        break;
    }

    canvas.drawCircle(
      c.translate(0, 4),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: still ? 0.0 : 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(c, r, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.t != t ||
      old.phase != phase ||
      old.level != level ||
      old.core != core ||
      old.fill != fill;
}

/// Calm expanding rings around a mic while listening. Also used by the
/// voice reminder card.
class ListeningRings extends StatefulWidget {
  const ListeningRings({super.key});

  @override
  State<ListeningRings> createState() => _ListeningRingsState();
}

class _ListeningRingsState extends State<ListeningRings>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) =>
        CustomPaint(painter: _RingPainter(_c.value, M.primaryInk)),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    for (var i = 0; i < 2; i++) {
      final p = (t + i * 0.5) % 1.0;
      final eased = Curves.easeOutCubic.transform(p);
      final r = 26 + (maxR - 26) * eased;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: (1 - p) * 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.mine,
    required this.label,
    required this.style,
  });
  final String text;
  final bool mine;
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width * 0.82;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.medium,
      curve: Motion.curve,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - v)),
          child: child,
        ),
      ),
      child: Semantics(
        label: label,
        child: Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: math.min(maxW, 520)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.s4 + 2),
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Text(label, style: AppText.caption(context)),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.s16,
                      vertical: Gap.s12,
                    ),
                    decoration: BoxDecoration(
                      color: mine ? M.primaryGreenSoft : M.card,
                      border: Border.all(
                        color: mine ? Colors.transparent : M.cardBorder,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(mine ? 18 : 4),
                        bottomRight: Radius.circular(mine ? 4 : 18),
                      ),
                    ),
                    child: SelectableText(text, style: style),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.danger = false});
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Gap.s16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: danger ? M.dangerSoft : M.raised,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: danger ? M.danger : M.cardBorder),
        ),
        child: Text(
          label,
          style: AppText.label(context).copyWith(
            fontSize: 16,
            color: danger ? M.danger : M.textPrimary,
          ),
        ),
      ),
    ),
  );
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.only(right: 5),
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: M.muted.withValues(
                alpha:
                    0.35 +
                    0.65 *
                        (0.5 +
                            0.5 * math.sin((_c.value - i * 0.2) * 2 * math.pi)),
              ),
            ),
          ),
      ],
    ),
  );
}
