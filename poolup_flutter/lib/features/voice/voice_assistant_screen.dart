import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../client.dart';
import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import 'voice_intent.dart';
import 'voice_io.dart';

class _Msg {
  const _Msg(this.text, {required this.mine});
  final String text;
  final bool mine;
}

/// "Talk to PoolUp": speak (or type) a command in English, Hindi or Telugu,
/// get a spoken reply in the same language.
class VoiceAssistantScreen extends ConsumerStatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  ConsumerState<VoiceAssistantScreen> createState() =>
      _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAssistantScreen> {
  final _io = VoiceIO.instance;
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  bool? _micAvailable;
  bool _listening = false;
  bool _working = false;
  String _live = '';

  AppLang get _lang => ref.read(langProvider);
  String get _code => voiceCode(_lang);
  String _t(String key, [Map<String, Object> args = const {}]) =>
      tr(key, _lang, args);

  @override
  void initState() {
    super.initState();
    _io.init().then((ok) {
      if (mounted) setState(() => _micAvailable = ok);
    });
  }

  @override
  void dispose() {
    _io.stopListening();
    _io.stopSpeaking();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _io.stopListening();
      return;
    }
    await _io.stopSpeaking();
    setState(() {
      _listening = true;
      _live = '';
    });
    final started = await _io.listen(
      lang: _code,
      onText: (text, _) {
        if (mounted) setState(() => _live = text);
      },
      onDone: (text) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          _live = '';
        });
        if (text.trim().isNotEmpty) _handle(text);
      },
    );
    if (!started && mounted) {
      setState(() {
        _listening = false;
        _micAvailable = false;
      });
    }
  }

  void _submitText([String? preset]) {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _working) return;
    _input.clear();
    _handle(text);
  }

  void _add(_Msg m) {
    setState(() => _msgs.add(m));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: Motion.medium,
          curve: Motion.curve,
        );
      }
    });
  }

  Future<void> _handle(String text) async {
    _add(_Msg(text, mine: true));
    setState(() => _working = true);
    final intent = VoiceIntentParser.parse(text);
    String reply;
    String? goTo;
    try {
      (reply, goTo) = await _answer(intent);
    } catch (_) {
      reply = _t('v_r_error');
    }
    if (!mounted) return;
    setState(() => _working = false);
    _add(_Msg(reply, mine: false));
    final speaking = _io.speak(reply, _code);
    if (goTo != null) {
      await Future.any([
        speaking,
        Future.delayed(const Duration(milliseconds: 1600)),
      ]);
      if (mounted) unawaited(context.push(goTo));
    }
  }

  Future<(String, String?)> _answer(VoiceIntent intent) async {
    final repo = ref.read(repoProvider);
    final riderId = ref.read(sessionProvider).riderId;
    if (riderId == null) return (_t('v_r_error'), null);
    switch (intent) {
      case VoiceIntent.confirm:
      case VoiceIntent.decline:
        final coming = intent == VoiceIntent.confirm;
        try {
          await repo.confirmTomorrow(riderId, coming, 'voice');
        } catch (_) {
          return (_t('v_r_no_crew'), null);
        }
        ref.invalidate(dashboardProvider);
        return (_t(coming ? 'v_r_confirmed' : 'v_r_declined'), null);
      case VoiceIntent.rideNow:
        return (_t('v_r_ride_now'), '/live');
      case VoiceIntent.sos:
        return (_t('v_r_sos'), '/safety');
      case VoiceIntent.savings:
        final s = await repo.impact(riderId);
        return (
          _t('v_r_savings', {
            'money': s.moneySaved.round(),
            'co2': s.co2SavedKg.toStringAsFixed(1),
            'rides': s.rides,
          }),
          null,
        );
      case VoiceIntent.streak:
        final d = await repo.dashboard(riderId);
        final crew = d.crew;
        return (
          crew == null
              ? _t('v_r_streak_solo', {'mine': d.rider.currentStreak})
              : _t('v_r_streak', {
                  'crew': crew.streak,
                  'mine': d.rider.currentStreak,
                }),
          null,
        );
      case VoiceIntent.whenRide:
        final prompt = await client.voice.reminderScript(riderId, _code);
        if (!prompt.hasRide || prompt.departTime == null) {
          return (_t('v_r_no_crew'), null);
        }
        final d = await repo.dashboard(riderId);
        var driver = '';
        final crew = d.crew;
        if (crew != null) {
          driver = crew.driverId == riderId
              ? _t('v_you')
              : (await repo.getRider(crew.driverId)).name;
        }
        return (
          _t('v_r_when', {
            'crew': prompt.crewName ?? '',
            'time': prompt.departTime!,
            'day': _dayWord(prompt.rideDate),
            'driver': driver,
          }),
          null,
        );
      case VoiceIntent.unknown:
        return (_t('v_r_unknown'), null);
    }
  }

  static const _days = {
    AppLang.en: [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    AppLang.hi: [
      'सोमवार',
      'मंगलवार',
      'बुधवार',
      'गुरुवार',
      'शुक्रवार',
      'शनिवार',
      'रविवार',
    ],
    AppLang.te: [
      'సోమవారం',
      'మంగళవారం',
      'బుధవారం',
      'గురువారం',
      'శుక్రవారం',
      'శనివారం',
      'ఆదివారం',
    ],
  };

  String _dayWord(DateTime? date) {
    if (date == null) return '';
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final tomorrow = DateTime.utc(ist.year, ist.month, ist.day + 1);
    final d = DateTime.utc(date.year, date.month, date.day);
    if (d == tomorrow) {
      return switch (_lang) {
        AppLang.hi => 'कल',
        AppLang.te => 'రేపు',
        AppLang.en => 'tomorrow',
      };
    }
    final name = _days[_lang]![d.weekday - 1];
    return switch (_lang) {
      AppLang.en => 'on $name',
      AppLang.hi => '$name को',
      AppLang.te => name,
    };
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final dash = ref.watch(dashboardProvider).value;
    final name = dash?.rider.name.split(' ').first ?? '';
    final chips = [
      'v_chip_in',
      'v_chip_now',
      'v_chip_save',
      'v_chip_streak',
      'v_chip_when',
      'v_chip_out',
      'v_chip_sos',
    ];
    return Scaffold(
      backgroundColor: M.background,
      appBar: AppBar(
        backgroundColor: M.background,
        surfaceTintColor: Colors.transparent,
        title: Text(ref.t('v_title'), style: AppText.headline(context)),
        actions: const [
          LangChip(),
          SizedBox(width: Gap.s12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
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
                    text: tr('v_greet', lang, {
                      'name': name,
                    }).replaceAll(' .', '.'),
                    mine: false,
                    label: ref.t('v_poolup'),
                  ),
                  for (final m in _msgs)
                    _Bubble(
                      text: m.text,
                      mine: m.mine,
                      label: m.mine ? ref.t('v_you') : ref.t('v_poolup'),
                    ),
                  if (_working)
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
                Gap.s12,
                Gap.screen,
                Gap.s16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MicBlock(
                    available: _micAvailable,
                    listening: _listening,
                    live: _live,
                    onTap: _micAvailable == true ? _toggleMic : null,
                  ),
                  const SizedBox(height: Gap.s12),
                  Text(ref.t('v_try'), style: AppText.sectionLabel(context)),
                  const SizedBox(height: Gap.s8),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: chips.length,
                      separatorBuilder: (_, _) => const SizedBox(width: Gap.s8),
                      itemBuilder: (_, i) => _Chip(
                        label: ref.t(chips[i]),
                        onTap: () => _submitText(tr(chips[i], lang)),
                      ),
                    ),
                  ),
                  const SizedBox(height: Gap.s12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          onSubmitted: (_) => _submitText(),
                          textInputAction: TextInputAction.send,
                          style: AppText.body(context),
                          decoration: InputDecoration(
                            hintText: ref.t('v_type_hint'),
                            isDense: true,
                            filled: true,
                            fillColor: M.raised,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: Gap.s16,
                              vertical: Gap.s12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Gap.s8),
                      IconButton.filled(
                        tooltip: ref.t('v_send'),
                        style: IconButton.styleFrom(
                          backgroundColor: M.primary,
                          foregroundColor: M.onPrimary,
                          minimumSize: const Size(Gap.minTap, Gap.minTap),
                        ),
                        onPressed: _working ? null : _submitText,
                        icon: const Icon(Icons.arrow_upward_rounded),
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

class _MicBlock extends ConsumerWidget {
  const _MicBlock({
    required this.available,
    required this.listening,
    required this.live,
    required this.onTap,
  });

  final bool? available;
  final bool listening;
  final String live;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final off = available == false;
    final caption = off
        ? ref.t('v_no_mic')
        : listening
        ? (live.isEmpty ? ref.t('v_listening') : live)
        : ref.t('v_tap_to_talk');
    return Row(
      children: [
        Semantics(
          button: true,
          label: listening ? ref.t('v_tap_to_stop') : ref.t('v_tap_to_talk'),
          child: GestureDetector(
            onTap: onTap,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (listening) const Positioned.fill(child: ListeningRings()),
                  AnimatedContainer(
                    duration: Motion.medium,
                    curve: Motion.curve,
                    width: listening ? 52 : 56,
                    height: listening ? 52 : 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: off
                          ? M.raised
                          : listening
                          ? M.danger
                          : M.primary,
                    ),
                    child: Icon(
                      off
                          ? Icons.mic_off_rounded
                          : listening
                          ? Icons.stop_rounded
                          : Icons.mic_rounded,
                      color: off
                          ? M.muted
                          : (listening ? Colors.white : M.onPrimary),
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: Gap.s12),
        Expanded(
          child: AnimatedSwitcher(
            duration: Motion.medium,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.centerLeft,
              children: [...previous, ?current],
            ),
            child: Text(
              caption,
              key: ValueKey(caption),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: listening && live.isNotEmpty
                  ? AppText.body(context)
                  : AppText.caption(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// Calm expanding rings around the mic while listening.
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
  const _Bubble({required this.text, required this.mine, required this.label});
  final String text;
  final bool mine;
  final String label;

  @override
  Widget build(BuildContext context) {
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
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.s4),
            child: Column(
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.caption(context)),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.s12,
                    vertical: Gap.s8 + 2,
                  ),
                  decoration: BoxDecoration(
                    color: mine ? M.primaryGreenSoft : M.card,
                    border: Border.all(
                      color: mine ? Colors.transparent : M.cardBorder,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(mine ? 16 : 4),
                      bottomRight: Radius.circular(mine ? 4 : 16),
                    ),
                  ),
                  child: Text(text, style: AppText.body(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.s12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: M.cardBorder),
      ),
      child: Text(label, style: AppText.label(context)),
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
            margin: const EdgeInsets.only(right: 4),
            width: 6,
            height: 6,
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
