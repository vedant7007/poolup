import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../client.dart';
import '../data/errors.dart';
import '../design/metro.dart';
import '../features/voice/voice_reminder_card.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _confirming = false;
  late final Future<p.CityImpact> _city = client.game.cityImpact();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _confirmTomorrow(int riderId) async {
    setState(() => _confirming = true);
    try {
      await ref.read(repoProvider).confirmTomorrow(riderId, true, 'app');
      ref.invalidate(dashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Confirmed for tomorrow\'s pool!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText(e, 'Could not confirm. Please try again.')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(dashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: dashAsync.when(
          loading: () => const DashboardSkeleton(),
          error: (_, _) => ErrorStateView(
            title: 'Couldn\'t load your dashboard',
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (dash) {
            final sections = <Widget>[
              _buildHeader(context, dash),
              _buildStreak(dash),
              _buildYourLine(context, dash),
              _CityTicker(future: _city),
              if (dash.crew != null) const VoiceReminderCard(),
              if (dash.nudges.isNotEmpty)
                _buildNudgesCarousel(context, dash.nudges),
              _buildImpactRow(dash.rider),
              _buildQuestsSection(dash.weekQuests),
              _buildCityImpactCard(context),
            ];
            return RefreshIndicator(
              color: M.limeInk,
              backgroundColor: M.surface,
              onRefresh: () async => ref.invalidate(dashboardProvider),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  for (var i = 0; i < sections.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == sections.length - 1 ? 0 : 24,
                      ),
                      child: Enter(index: i, child: sections[i]),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // 1. Greeting row.
  Widget _buildHeader(BuildContext context, Dashboard dash) {
    final firstName = dash.rider.name.split(' ').first;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_greeting()}, $firstName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: heading(15, color: M.textMuted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  SignalChip(dash.tier),
                  if (dash.rider.orgVerified)
                    SignalChip('CMRTC verified', color: M.info),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: M.isDark ? 'Switch to light theme' : 'Switch to dark theme',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => ref
              .read(themeModeProvider.notifier)
              .set(M.isDark ? ThemeMode.light : ThemeMode.dark),
          icon: Icon(
            M.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: M.textSecondary,
          ),
        ),
        const SizedBox(width: 4),
        PressScale(
          onTap: () => context.go('/rewards'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('POINTS ›', style: overline()),
              const SizedBox(height: 6),
              AnimatedIntCounter(
                value: dash.rider.points,
                style: displayStyle(28, color: M.limeInk),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 2. Streak hero.
  Widget _buildStreak(Dashboard dash) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIndex = DateTime.now().weekday - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DAY STREAK', style: overline(color: M.streakOrange)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(right: 14, bottom: 14),
            child: ExtrudedNumber('${dash.rider.currentStreak}', size: 112),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            final rode =
                i < dash.weekDaysRidden.length && dash.weekDaysRidden[i];
            final isToday = i == todayIndex;
            return Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: rode ? M.primaryGreen : M.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: rode || isToday ? M.limeInk : M.border,
                      width: isToday ? 2.5 : 2,
                    ),
                    boxShadow: rode
                        ? [
                            BoxShadow(
                              color: M.primaryGreen.withAlpha(90),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: rode
                      ? Icon(Icons.check_rounded,
                          size: 15, color: M.onLime)
                      : null,
                ),
                const SizedBox(height: 6),
                Text(
                  dayLabels[i],
                  style: overline(
                    color: isToday ? M.textPrimary : M.textMuted,
                  ),
                ),
              ],
            );
          }),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SignalChip('Crew ${dash.crew?.streak ?? 0}d',
                color: M.streakOrange),
            SignalChip('Best ${dash.rider.bestStreak}d', color: M.textMuted),
            SignalChip(
              '${dash.rider.streakFreezes} ${dash.rider.streakFreezes == 1 ? 'freeze' : 'freezes'}',
              color: M.info,
            ),
          ],
        ),
      ],
    );
  }

  /// Parses "Kompally → CMR Technical Campus 8:30 AM" into stations + time.
  static ({List<String> stations, String? time}) _parseLine(String name) {
    final time = RegExp(r'\d{1,2}:\d{2}\s*[AaPp][Mm]').firstMatch(name)?[0];
    final parts = name.split(RegExp(r'→|->'));
    if (parts.length < 2) {
      return (stations: const ['Kompally', 'CMR Technical Campus'], time: time);
    }
    String clean(String s) =>
        (time == null ? s : s.replaceAll(time, '')).trim();
    return (stations: [clean(parts.first), clean(parts.last)], time: time);
  }

  // 3. YOUR LINE.
  Widget _buildYourLine(BuildContext context, Dashboard dash) {
    final crew = dash.crew;
    final ride = dash.todayRide;

    if (crew == null) {
      return HairCard(
        glow: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUR LINE', style: overline(color: M.limeInk)),
            const SizedBox(height: 10),
            Text('No line yet', style: heading(22)),
            const SizedBox(height: 6),
            Text(
              'Find verified commuters on your Hyderabad route and start your streak.',
              style: heading(14, color: M.textMuted)
                  .copyWith(fontWeight: FontWeight.w500, height: 1.4),
            ),
            const SizedBox(height: 20),
            LimeButton(
              label: 'Find your crew',
              icon: Icons.search_rounded,
              onPressed: () => context.push('/plan/new'),
            ),
          ],
        ),
      );
    }

    final line = _parseLine(crew.name);
    final notConfirmed = dash.myMemberStatus == MemberStatus.pending;
    final statusLabel = ride == null
        ? 'No ride scheduled'
        : ride.status == RideStatus.completed
            ? 'Completed'
            : ride.status == RideStatus.inProgress
                ? 'In progress'
                : 'Ready at ${line.time ?? '8:30 AM'}';
    final statusColor = ride == null
        ? M.textMuted
        : ride.status == RideStatus.inProgress
            ? M.info
            : M.limeInk;
    final lit = ride == null
        ? 0
        : ride.status == RideStatus.completed
            ? 2
            : 1;

    return HairCard(
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('YOUR LINE', style: overline(color: M.limeInk)),
              ),
              Flexible(child: SignalChip(statusLabel, color: statusColor)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            crew.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: heading(20),
          ),
          const SizedBox(height: 18),
          MetroLine(
            stations: line.stations,
            lit: lit,
            subtitles: const ['PICKUP', 'DROP'],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.groups_rounded, size: 16, color: M.primaryGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Shared streak: if one person skips, the whole crew\'s streak breaks.',
                  style: heading(13, color: M.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (notConfirmed)
            LimeButton(
              label: 'I\'m in for tomorrow',
              icon: Icons.check_circle_rounded,
              loading: _confirming,
              onPressed:
                  _confirming ? null : () => _confirmTomorrow(dash.rider.id),
            )
          else
            LimeButton(
              label: 'Open ride',
              icon: Icons.navigation_rounded,
              onPressed: () => context.go('/ride/${ride?.id ?? 0}'),
            ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (!notConfirmed)
                _TextLink('Find crew', () => context.push('/plan/new')),
              _TextLink('View crew', () => context.push('/crew/${crew.id}')),
              _TextLink('Payments', () => context.push('/payments')),
            ],
          ),
        ],
      ),
    );
  }

  // 6. Nudges.
  Widget _buildNudgesCarousel(BuildContext context, List<Nudge> nudges) {
    final tints = [M.limeInk, M.info, M.streakOrange];
    const icons = [
      Icons.tips_and_updates_rounded,
      Icons.notifications_active_rounded,
      Icons.bolt_rounded,
    ];
    return SizedBox(
      height: 116,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: nudges.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final n = nudges[index];
          final tint = tints[index % tints.length];
          return SizedBox(
            width: 260,
            child: HairCard(
              padding: const EdgeInsets.all(16),
              onTap: n.action != null ? () => context.go(n.action!) : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icons[index % icons.length], color: tint, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _noEmoji(n.title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: heading(14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _noEmoji(n.body),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: heading(12, color: M.textMuted).copyWith(
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 7. Impact tiles.
  Widget _buildImpactRow(Rider rider) {
    final numStyle = displayStyle(24);
    Widget tile(String label, Widget value) => Expanded(
          child: HairCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: value,
                ),
                const SizedBox(height: 8),
                Text(label, maxLines: 1, style: overline()),
              ],
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('YOUR IMPACT', style: overline()),
        const SizedBox(height: 12),
        Row(
          children: [
            tile(
              'SAVED',
              AnimatedDoubleCounter(
                value: rider.moneySaved,
                prefix: '₹',
                style: numStyle.copyWith(color: M.limeInk),
              ),
            ),
            const SizedBox(width: 10),
            tile(
              'KG CO₂',
              AnimatedDoubleCounter(
                value: rider.co2SavedKg,
                decimals: 1,
                style: numStyle,
              ),
            ),
            const SizedBox(width: 10),
            tile(
              'KM POOLED',
              AnimatedDoubleCounter(value: rider.kmPooled, style: numStyle),
            ),
          ],
        ),
      ],
    );
  }

  // 8. Quests as stations.
  Widget _buildQuestsSection(List<QuestProgress> quests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('WEEKLY QUESTS', style: overline()),
        const SizedBox(height: 14),
        Stack(
          children: [
            if (quests.length > 1)
              Positioned(
                left: 10,
                top: 12,
                bottom: 30,
                child: SizedBox(
                  width: 2,
                  child: ColoredBox(color: M.border),
                ),
              ),
            Column(
              children: [
                for (final qp in quests) _QuestStation(qp),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // 9. Hyderabad impact link.
  Widget _buildCityImpactCard(BuildContext context) {
    return HairCard(
      padding: const EdgeInsets.all(18),
      onTap: () => context.push('/impact'),
      child: Row(
        children: [
          Icon(Icons.location_city_rounded, color: M.info, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hyderabad impact', style: heading(15)),
                const SizedBox(height: 2),
                Text(
                  'What every PoolUp rider saved together',
                  overflow: TextOverflow.ellipsis,
                  style: heading(12, color: M.textMuted)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: M.limeInk),
        ],
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink(this.label, this.onPressed);
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: M.limeInk),
        child: Text('$label ›', style: heading(13, color: M.limeInk)),
      );
}

class _QuestStation extends StatelessWidget {
  const _QuestStation(this.qp);
  final QuestProgress qp;

  @override
  Widget build(BuildContext context) {
    final target = qp.quest.target;
    final done = qp.progress >= target;
    final shown = done ? target : qp.progress;
    final pct =
        done ? 1.0 : (qp.progress / target).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: done ? M.primaryGreen : M.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: pct > 0 ? M.limeInk : M.textMuted,
                width: 3,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(qp.quest.title, style: heading(14)),
                    ),
                    const SizedBox(width: 8),
                    if (done) ...[
                      const SignalChip('Done'),
                      const SizedBox(width: 6),
                    ],
                    SignalChip('+${qp.quest.rewardPoints} pts'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: pct),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => Container(
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: M.border),
                          ),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: v,
                            child: Container(
                              decoration: BoxDecoration(
                                color: M.limeInk,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$shown/$target',
                      style: overline(color: M.textPrimary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Single-line marquee of city-wide stats; hidden on error, static when
/// reduce-motion is on.
class _CityTicker extends StatefulWidget {
  const _CityTicker({required this.future});
  final Future<p.CityImpact> future;

  @override
  State<_CityTicker> createState() => _CityTickerState();
}

class _CityTickerState extends State<_CityTicker>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  static String _group(num n) => n.round().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<p.CityImpact>(
      future: widget.future,
      builder: (context, snap) {
        final c = snap.data;
        if (c == null) return const SizedBox.shrink();
        final text = 'LIVE HYDERABAD IMPACT · SDG 11  ·  '
            '₹${_group(c.moneySaved)} SAVED BY HYDERABAD POOLING  ·  '
            '${_group(c.co2SavedKg)} KG CO₂ CUT  ·  '
            '${c.carsOffRoadDaily.toStringAsFixed(1)} CARS OFF ROAD TODAY  ·  '
            '${_group(c.rides)} RIDES  ·  ';
        final style = overline(color: M.limeInk);
        final strip = Container(
          height: 36,
          decoration: BoxDecoration(
            border: Border.symmetric(horizontal: BorderSide(color: M.border)),
          ),
          child: ClipRect(
            child: reduceMotion(context)
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Text(text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style),
                  )
                : OverflowBox(
                    maxWidth: double.infinity,
                    alignment: Alignment.centerLeft,
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) => FractionalTranslation(
                        translation: Offset(-_c.value / 2, 0),
                        child: child,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(text, style: style),
                          Text(text, style: style),
                        ],
                      ),
                    ),
                  ),
          ),
        );
        return Semantics(
          label: text,
          child: ExcludeSemantics(child: RepaintBoundary(child: strip)),
        );
      },
    );
  }
}

/// Server nudges may carry emoji; Metro Night shows text only.
final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
  unicode: true,
);
String _noEmoji(String s) =>
    s.replaceAll(_emoji, '').replaceAll(RegExp(r'\s{2,}'), ' ').trim();
