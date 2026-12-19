import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../client.dart';
import '../data/errors.dart';
import '../design/metro.dart';
import '../features/tour/tour_target.dart';
import '../features/voice/voice_reminder_card.dart';
import '../l10n/locale_provider.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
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
    if (hour < 12) return ref.t('good_morning');
    if (hour < 17) return ref.t('good_afternoon');
    return ref.t('good_evening');
  }

  String _t(String key) => tr(key, ref.read(langProvider));

  Future<void> _confirmTomorrow(int riderId) async {
    setState(() => _confirming = true);
    try {
      await ref.read(repoProvider).confirmTomorrow(riderId, true, 'app');
      ref.invalidate(dashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('h_confirmed'))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText(e, _t('err_confirm'))),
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

    return dashAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: DashboardSkeleton()),
      ),
      error: (_, _) => Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ErrorStateView(
            title: ref.t('err_dashboard'),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
        ),
      ),
      data: (dash) {
        // (widget, gap before it): 12 between related cards, 24 between sections.
        final sections = <(Widget, double)>[
          (_buildHeader(context, dash), 0),
          (
            TourTarget(id: 'streak', child: _buildStreak(context, dash)),
            Gap.s16,
          ),
          (_buildCrew(context, dash), Gap.s12),
          if (dash.crew != null) (_buildTodayRide(context, dash), Gap.s12),
          if (dash.crew != null)
            (
              const TourTarget(id: 'voice', child: VoiceReminderCard()),
              Gap.s24,
            ),
          if (dash.nudges.isNotEmpty)
            (_buildNudgesCarousel(context, dash.nudges), Gap.s24),
          (
            TourTarget(
              id: 'impact',
              child: _CityImpactRow(future: _city),
            ),
            Gap.s24,
          ),
          (
            TourTarget(
              id: 'reliability',
              child: _buildImpactRow(context, dash.rider),
            ),
            Gap.s24,
          ),
          (_buildPointsAndQuests(context, dash), Gap.s24),
        ];
        return AppScaffold(
          onRefresh: () async => ref.invalidate(dashboardProvider),
          children: [
            for (final (i, (w, gap)) in sections.indexed)
              Padding(
                padding: EdgeInsets.only(top: gap),
                child: Enter(index: i, child: w),
              ),
          ],
        );
      },
    );
  }

  // Greeting + theme toggle + avatar.
  Widget _buildHeader(BuildContext context, Dashboard dash) {
    final firstName = dash.rider.name.split(' ').first;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.t('greeting_name', {
                  'greeting': _greeting(),
                  'name': firstName,
                }),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.title(context),
              ),
              const SizedBox(height: Gap.s8),
              Wrap(
                spacing: Gap.s8,
                runSpacing: Gap.s8,
                children: [
                  StatusChip(dash.tier, icon: Icons.workspace_premium_rounded),
                  if (dash.rider.orgVerified)
                    StatusChip(
                      ref.t('cmrtc_verified'),
                      color: M.info,
                      icon: Icons.verified_rounded,
                    ),
                ],
              ),
            ],
          ),
        ),
        const LangChip(),
        IconButton(
          tooltip: ref.t(M.isDark ? 'h_theme_light' : 'h_theme_dark'),
          constraints: const BoxConstraints(
            minWidth: Gap.minTap,
            minHeight: Gap.minTap,
          ),
          onPressed: () => ref
              .read(themeModeProvider.notifier)
              .set(M.isDark ? ThemeMode.light : ThemeMode.dark),
          icon: Icon(
            M.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: M.secondary,
          ),
        ),
        const SizedBox(width: Gap.s4),
        Semantics(
          button: true,
          label: ref.t('nav_profile'),
          child: PressScale(
            onTap: () => context.go('/profile'),
            child: AvatarInitials(dash.rider.name, size: 40),
          ),
        ),
      ],
    );
  }

  // Streak hero: count-up, Mon–Sun dots, crew/best/freezes.
  Widget _buildStreak(BuildContext context, Dashboard dash) {
    final dayLabels = ref.t('a_weekdays').split(',');
    final todayIndex = DateTime.now().weekday - 1;
    final freezes = dash.rider.streakFreezes;
    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: M.streakOrange,
                size: 32,
              ),
              const SizedBox(width: Gap.s8),
              AnimatedIntCounter(
                value: dash.rider.currentStreak,
                style: AppText.heroNumber(size: 48, color: M.streakOrange),
              ),
              const SizedBox(width: Gap.s8),
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.s8),
                child: Text(
                  ref.t('h_day_streak'),
                  style: AppText.headline(context).copyWith(
                    color: M.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final rode =
                  i < dash.weekDaysRidden.length && dash.weekDaysRidden[i];
              final isToday = i == todayIndex;
              return Column(
                children: [
                  AnimatedContainer(
                    duration: Motion.slow,
                    curve: Motion.curve,
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: rode ? M.primary : M.raised,
                      shape: BoxShape.circle,
                      border: isToday
                          ? Border.all(color: M.primaryInk, width: 2)
                          : null,
                    ),
                    child: rode
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: M.onPrimary,
                          )
                        : null,
                  ),
                  const SizedBox(height: Gap.s4),
                  Text(
                    dayLabels[i],
                    style: AppText.caption(context).copyWith(
                      color: isToday ? M.ink : M.muted,
                      fontWeight: isToday ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: Gap.s16),
          Wrap(
            spacing: Gap.s8,
            runSpacing: Gap.s8,
            children: [
              StatusChip(
                ref.t('h_crew_days', {'n': dash.crew?.streak ?? 0}),
                color: M.streakOrange,
                icon: Icons.groups_rounded,
              ),
              StatusChip(
                ref.t('h_best_days', {'n': dash.rider.bestStreak}),
                color: M.secondary,
              ),
              StatusChip(
                ref.t(freezes == 1 ? 'freeze_one' : 'freeze_many', {
                  'n': freezes,
                }),
                color: M.info,
                icon: Icons.ac_unit_rounded,
              ),
            ],
          ),
        ],
      ),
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

  // Crew card: route, members, status, shared streak, primary action.
  Widget _buildCrew(BuildContext context, Dashboard dash) {
    final crew = dash.crew;
    final ride = dash.todayRide;

    if (crew == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ref.t('h_no_crew'), style: AppText.title(context)),
            const SizedBox(height: Gap.s4),
            Text(
              ref.t('no_line_body'),
              style: AppText.body(context).copyWith(color: M.secondary),
            ),
            const SizedBox(height: Gap.s16),
            PrimaryButton(
              label: ref.t('find_your_crew'),
              icon: Icons.search_rounded,
              onPressed: () => context.push('/plan/new'),
            ),
          ],
        ),
      );
    }

    final line = _parseLine(crew.name);
    final notConfirmed = dash.myMemberStatus == MemberStatus.pending;
    final (statusLabel, statusColor) = _rideStatus(ride, line.time, ref);
    final lit = ride == null
        ? 0
        : ride.status == RideStatus.completed
        ? 2
        : 1;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ref.t('h_your_crew'),
                  style: AppText.headline(context),
                ),
              ),
              Flexible(child: StatusChip(statusLabel, color: statusColor)),
            ],
          ),
          const SizedBox(height: Gap.s4),
          Text(
            crew.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(context),
          ),
          const SizedBox(height: Gap.s12),
          MetroLine(
            stations: line.stations,
            lit: lit,
            subtitles: [ref.t('pickup'), ref.t('drop')],
          ),
          const SizedBox(height: Gap.s12),
          Row(
            children: [
              Icon(Icons.groups_rounded, size: 20, color: M.secondary),
              const SizedBox(width: Gap.s8),
              Text(
                ref.t(
                  crew.memberIds.length == 1 ? 'h_member_one' : 'h_member_many',
                  {'n': crew.memberIds.length},
                ),
                style: AppText.label(context),
              ),
            ],
          ),
          const SizedBox(height: Gap.s12),
          TourTarget(
            id: 'crew_streak',
            child: Container(
              padding: const EdgeInsets.all(Gap.s12),
              decoration: BoxDecoration(
                color: M.streakOrangeSoft,
                borderRadius: BorderRadius.circular(Gap.s12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 18,
                    color: M.streakOrange,
                  ),
                  const SizedBox(width: Gap.s8),
                  Expanded(
                    child: Text(
                      ref.t('h_shared_streak'),
                      style: AppText.label(context).copyWith(color: M.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.s16),
          if (notConfirmed)
            PrimaryButton(
              label: ref.t('im_in_tomorrow'),
              icon: Icons.check_circle_rounded,
              loading: _confirming,
              onPressed: _confirming
                  ? null
                  : () => _confirmTomorrow(dash.rider.id),
            )
          else
            PrimaryButton(
              label: ref.t('open_ride'),
              icon: Icons.navigation_rounded,
              onPressed: () => context.go('/ride/${ride?.id ?? 0}'),
            ),
          const SizedBox(height: Gap.s4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (!notConfirmed)
                TextLink(
                  ref.t('find_crew'),
                  onTap: () => context.push('/plan/new'),
                ),
              TextLink(
                ref.t('view_crew'),
                onTap: () => context.push('/crew/${crew.id}'),
              ),
              TextLink(
                ref.t('payments'),
                onTap: () => context.push('/payments'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static (String, Color) _rideStatus(Ride? ride, String? time, WidgetRef ref) {
    if (ride == null) return (ref.t('no_ride_scheduled'), M.secondary);
    return switch (ride.status) {
      RideStatus.completed => (ref.t('completed'), M.primaryInk),
      RideStatus.inProgress => (ref.t('in_progress'), M.info),
      _ => (ref.t('ready_at', {'time': time ?? '8:30 AM'}), M.primaryInk),
    };
  }

  // Today's ride summary.
  Widget _buildTodayRide(BuildContext context, Dashboard dash) {
    final ride = dash.todayRide;
    final (status, _) = _rideStatus(
      ride,
      _parseLine(dash.crew?.name ?? '').time,
      ref,
    );
    final checkedIn = dash.myMemberStatus == MemberStatus.checkedIn;
    return TourTarget(
      id: 'today_ride',
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.s16,
          vertical: Gap.s4,
        ),
        child: ListRow(
          icon: Icons.directions_car_rounded,
          title: ref.t('b_todays_ride'),
          subtitle: ride == null
              ? status
              : '$status · ${ref.t(checkedIn ? 'checked_in' : 'h_pin_checkin')}',
          onTap: () => context.go('/ride/${ride?.id ?? 0}'),
        ),
      ),
    );
  }

  // Nudges.
  Widget _buildNudgesCarousel(BuildContext context, List<Nudge> nudges) {
    final tints = [M.primaryInk, M.info, M.streakOrange];
    const icons = [
      Icons.tips_and_updates_rounded,
      Icons.notifications_active_rounded,
      Icons.bolt_rounded,
    ];
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: nudges.length,
        separatorBuilder: (_, _) => const SizedBox(width: Gap.s12),
        itemBuilder: (context, index) {
          final n = nudges[index];
          final tint = tints[index % tints.length];
          return SizedBox(
            width: 264,
            child: AppCard(
              onTap: n.action != null ? () => context.go(n.action!) : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icons[index % icons.length], color: tint, size: 20),
                  const SizedBox(width: Gap.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _noEmoji(n.title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.label(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: Gap.s4),
                        Text(
                          _noEmoji(n.body),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption(context),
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

  // Personal impact tiles.
  Widget _buildImpactRow(BuildContext context, Rider rider) {
    final numStyle = AppText.title(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(ref.t('h_your_impact')),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                label: ref.t('h_saved'),
                value: AnimatedDoubleCounter(
                  value: rider.moneySaved,
                  prefix: '₹',
                  style: numStyle.copyWith(color: M.primaryInk),
                ),
              ),
            ),
            const SizedBox(width: Gap.s12),
            Expanded(
              child: _MiniStat(
                label: ref.t('h_kg_co2_cut'),
                value: AnimatedDoubleCounter(
                  value: rider.co2SavedKg,
                  decimals: 1,
                  style: numStyle,
                ),
              ),
            ),
            const SizedBox(width: Gap.s12),
            Expanded(
              child: _MiniStat(
                label: ref.t('h_km_pooled'),
                value: AnimatedDoubleCounter(
                  value: rider.kmPooled,
                  style: numStyle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Points + weekly quests, compact.
  Widget _buildPointsAndQuests(BuildContext context, Dashboard dash) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.go('/rewards'),
            borderRadius: BorderRadius.circular(Gap.s12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Gap.minTap),
              child: Row(
                children: [
                  Icon(Icons.stars_rounded, color: M.primaryInk, size: 24),
                  const SizedBox(width: Gap.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedIntCounter(
                          value: dash.rider.points,
                          style: AppText.title(context),
                        ),
                        Text('PoolPoints', style: AppText.caption(context)),
                      ],
                    ),
                  ),
                  Text(
                    ref.t('nav_rewards'),
                    style: AppText.label(context).copyWith(
                      color: M.primaryInk,
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: M.primaryInk),
                ],
              ),
            ),
          ),
          if (dash.weekQuests.isNotEmpty) ...[
            const SizedBox(height: Gap.s12),
            Divider(height: 1, color: M.cardBorder),
            const SizedBox(height: Gap.s12),
            Text(ref.t('h_weekly_quests'), style: AppText.headline(context)),
            const SizedBox(height: Gap.s8),
            for (final qp in dash.weekQuests) _QuestRow(qp),
          ],
        ],
      ),
    );
  }
}

/// Compact number tile that scales long values down instead of clipping.
class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(Gap.s12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: value,
        ),
        const SizedBox(height: Gap.s4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption(context),
        ),
      ],
    ),
  );
}

class _QuestRow extends ConsumerWidget {
  const _QuestRow(this.qp);
  final QuestProgress qp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = qp.quest.target;
    final done = qp.progress >= target;
    final shown = done ? target : qp.progress;
    final pct = done ? 1.0 : (qp.progress / target).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (done) ...[
                Icon(Icons.check_circle_rounded, size: 18, color: M.primaryInk),
                const SizedBox(width: Gap.s8),
              ],
              Expanded(
                child: Text(qp.quest.title, style: AppText.label(context)),
              ),
              const SizedBox(width: Gap.s8),
              Text(
                ref.t('plus_pts', {'n': qp.quest.rewardPoints}),
                style: AppText.caption(context).copyWith(
                  color: M.primaryInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s8),
          Row(
            children: [
              Expanded(child: ProgressBar(value: pct, height: 6)),
              const SizedBox(width: Gap.s12),
              Text(
                '$shown/$target',
                style: AppText.caption(context).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Static row of city-wide stats; hidden until loaded and on error.
class _CityImpactRow extends ConsumerWidget {
  const _CityImpactRow({required this.future});
  final Future<p.CityImpact> future;

  static String _group(num n) => n.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<p.CityImpact>(
      future: future,
      builder: (context, snap) {
        final c = snap.data;
        if (c == null) return const SizedBox.shrink();
        final style = AppText.title(context);
        Widget value(String s) => Text(
          s,
          maxLines: 1,
          style: style.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: Gap.minTap,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: M.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  Expanded(
                    child: Text(
                      ref.t('h_live_impact'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sectionLabel(context),
                    ),
                  ),
                  TextLink(
                    ref.t('h_see_all'),
                    onTap: () => context.push('/impact'),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: ref.t('h_saved_pooling'),
                    value: value('₹${_group(c.moneySaved)}'),
                  ),
                ),
                const SizedBox(width: Gap.s12),
                Expanded(
                  child: _MiniStat(
                    label: ref.t('h_kg_co2_cut'),
                    value: value(_group(c.co2SavedKg)),
                  ),
                ),
                const SizedBox(width: Gap.s12),
                Expanded(
                  child: _MiniStat(
                    label: ref.t('h_cars_off'),
                    value: value(c.carsOffRoadDaily.toStringAsFixed(1)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.s4),
            Text(
              ref.t('h_rides_pooled', {'n': _group(c.rides)}),
              style: AppText.caption(context),
            ),
          ],
        );
      },
    );
  }
}

/// Server nudges may carry emoji; show text only.
final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
  unicode: true,
);
String _noEmoji(String s) =>
    s.replaceAll(_emoji, '').replaceAll(RegExp(r'\s{2,}'), ' ').trim();
