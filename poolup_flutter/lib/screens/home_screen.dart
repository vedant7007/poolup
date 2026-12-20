import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../client.dart';
import '../data/errors.dart';
import '../design/metro.dart';
import '../features/map/demo_route.dart';
import '../features/map/ride_map.dart';
import '../features/tour/tour_target.dart';
import '../features/voice/voice_fab.dart';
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
            TourTarget(id: 'streak', child: _buildCrewLine(context, dash)),
            Gap.s16,
          ),
          if (dash.crew != null) (_buildRouteCard(context, dash), Gap.s12),
          (_buildQuickActions(context), Gap.s12),
          if (dash.crew != null) (_buildTodayRide(context, dash), Gap.s12),
          if (dash.crew != null)
            (
              const TourTarget(id: 'voice', child: VoiceReminderCard()),
              Gap.s12,
            ),
          (
            TourTarget(
              id: 'impact',
              child: _CityImpact(future: _city),
            ),
            Gap.s12,
          ),
          (
            TourTarget(
              id: 'reliability',
              child: _buildImpactRow(context, dash.rider),
            ),
            Gap.s24,
          ),
          (_buildPointsAndQuests(context, dash), Gap.s12),
        ];
        return Stack(
          children: [
            AppScaffold(
              onRefresh: () async {
                ref.invalidate(dashboardProvider);
                final c = dash.crew;
                if (c != null) ref.invalidate(crewMembersProvider(c.id));
                final r = dash.todayRide;
                if (r != null) ref.invalidate(rideMembersProvider(r.id));
                // Keep the spinner until fresh data is in.
                try {
                  await ref.read(dashboardProvider.future);
                } catch (_) {}
              },
              children: [
                for (final (i, (w, gap)) in sections.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: gap),
                    child: Enter(index: i, child: w),
                  ),
                // Room so the voice button never covers the last card.
                const SizedBox(height: 72),
              ],
            ),
            const Positioned(
              right: Gap.screen,
              bottom: Gap.s16,
              child: VoiceFab(),
            ),
          ],
        );
      },
    );
  }

  bool _isDriver(Dashboard dash) => dash.crew?.driverId == dash.rider.id;

  // Greeting, verified badge, theme toggle, avatar.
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.title(context),
              ),
              const SizedBox(height: Gap.s8),
              Wrap(
                spacing: Gap.s8,
                runSpacing: Gap.s8,
                children: [
                  if (dash.rider.orgVerified)
                    StatusChip(
                      ref.t('cmrtc_verified'),
                      color: M.info,
                      icon: Icons.verified_rounded,
                    ),
                  StatusChip(
                    dash.rider.womenOnly
                        ? ref.t('f_women_crew')
                        : ref.t('f_verified_crew'),
                    color: M.secondary,
                    icon: Icons.shield_outlined,
                  ),
                ],
              ),
            ],
          ),
        ),
        const LangChip(),
        IconButton(
          tooltip: ref.t('v_open'),
          constraints: const BoxConstraints(minWidth: Gap.minTap, minHeight: Gap.minTap),
          onPressed: () => context.push('/voice'),
          icon: Icon(Icons.mic_none_rounded, color: M.secondary),
        ),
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

  /// Station-board short name: "CMR Technical Campus" -> "CMRTC".
  static String _short(String place) {
    if (place.toLowerCase().contains('cmr technical')) return 'CMRTC';
    final words = place.split(RegExp(r'\s+'));
    return words.length > 2 ? words.take(2).join(' ') : place;
  }

  static StationState _stateOf(MemberStatus? s) => switch (s) {
    MemberStatus.confirmed => StationState.confirmed,
    MemberStatus.checkedIn => StationState.checkedIn,
    MemberStatus.noShow || MemberStatus.cancelled => StationState.missed,
    _ => StationState.waiting,
  };

  // Hero: the crew as a metro line with the shared streak.
  Widget _buildCrewLine(BuildContext context, Dashboard dash) {
    final crew = dash.crew;
    final ride = dash.todayRide;

    if (crew == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ref.t('f_no_crew_line'), style: AppText.title(context)),
            const SizedBox(height: Gap.s4),
            Text(
              ref.t('f_no_crew_body'),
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
    final members = ref.watch(crewMembersProvider(crew.id)).value ?? const [];
    final rideMembers = ride == null
        ? const <RideMember>[]
        : ref.watch(rideMembersProvider(ride.id)).value ?? const [];
    final statusOf = {for (final m in rideMembers) m.riderId: m.status};

    final driver = members.where((r) => r.id == crew.driverId).firstOrNull;
    final riders = members.where((r) => r.id != crew.driverId).toList();
    final stations = <CrewStation>[
      CrewStation(
        name: driver?.name ?? line.stations.first,
        state: StationState.confirmed,
        isDriver: true,
      ),
      for (final r in riders)
        CrewStation(
          name: r.name,
          state: _stateOf(
            statusOf[r.id] ??
                (r.id == dash.rider.id ? dash.myMemberStatus : null),
          ),
        ),
    ];
    if (members.isEmpty) {
      // Members still loading: draw the line from the crew size.
      for (var i = 1; i < crew.memberIds.length; i++) {
        stations.add(const CrewStation(name: ' '));
      }
    }

    final notConfirmed = dash.myMemberStatus == MemberStatus.pending;
    final driverView = _isDriver(dash);

    return CrewLine(
      streak: crew.streak,
      bestStreak: math.max(crew.bestStreak, crew.streak),
      stations: stations,
      destination: _short(line.stations.last),
      arrived: ride?.status == RideStatus.completed,
      time: ref.t('f_daily_time', {'time': line.time ?? '8:30 AM'}),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notConfirmed && !driverView)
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
              label: ref.t('f_open_todays_ride'),
              icon: Icons.arrow_forward_rounded,
              onPressed: () => context.go('/ride/${ride?.id ?? 0}'),
            ),
          const SizedBox(height: Gap.s4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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

  // Ride now (missed the bus) and Safety, one tap from Home.
  Widget _buildQuickActions(BuildContext context) {
    Widget tile(IconData icon, String title, String sub, String route, Color tint) {
      return Expanded(
        child: AppCard(
          onTap: () => context.push(route),
          padding: const EdgeInsets.all(Gap.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: tint),
              ),
              const SizedBox(height: Gap.s12),
              Text(title, style: AppText.headline(context)),
              const SizedBox(height: 2),
              Text(sub, style: AppText.caption(context)),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(Icons.bolt_rounded, ref.t('f_ride_now'), ref.t('h_missed_bus'), '/live', M.primaryInk),
        const SizedBox(width: Gap.s12),
        tile(Icons.shield_outlined, ref.t('f_safety'), ref.t('h_sos_share'), '/safety', M.danger),
      ],
    );
  }

  // Compact satellite map of the crew's route.
  Widget _buildRouteCard(BuildContext context, Dashboard dash) {
    final ride = dash.todayRide;
    final status = ride?.status;
    final moving = status == RideStatus.inProgress;
    return AppCard(
      onTap: () => context.go('/ride/${ride?.id ?? 0}'),
      padding: const EdgeInsets.all(Gap.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, Gap.s8),
            child: Row(
              children: [
                Icon(Icons.map_outlined, size: 18, color: M.primaryInk),
                const SizedBox(width: Gap.s8),
                Expanded(
                  child: Text(
                    ref.t('f_your_route'),
                    style: AppText.headline(context),
                  ),
                ),
                Text(
                  ref.t('f_live_route_caps'),
                  style: AppText.sectionLabel(context),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 170,
            child: RideMap(
              route: kDemoRoute,
              stops: kDemoStops,
              progress: status == RideStatus.completed
                  ? 1.0
                  : moving
                  ? null
                  : 0.0,
              live: moving,
              totalDuration: kDemoRouteDuration,
              showStyleToggle: false,
              interactive: false,
              borderRadius: 14,
              follow: true,
              followZoom: 14.2,
            ),
          ),
        ],
      ),
    );
  }

  // Today's ride: time, route, PIN badge.
  Widget _buildTodayRide(BuildContext context, Dashboard dash) {
    final ride = dash.todayRide;
    final line = _parseLine(dash.crew?.name ?? '');
    final time = line.time ?? '8:30 AM';
    final tParts = time.split(' ');
    final checkedIn = dash.myMemberStatus == MemberStatus.checkedIn;
    final driverView = _isDriver(dash);
    final status = switch (ride?.status) {
      null => ref.t('no_ride_scheduled'),
      RideStatus.completed => ref.t('f_completed_counted'),
      RideStatus.inProgress => ref.t('on_the_way'),
      RideStatus.cancelled => ref.t('cancelled'),
      _ =>
        driverView
            ? ref.t('f_show_pin_pickup')
            : checkedIn
            ? ref.t('f_checked_in_pin')
            : ref.t('f_checkin_driver_pin'),
    };
    return TourTarget(
      id: 'today_ride',
      child: AppCard(
        onTap: () => context.go('/ride/${ride?.id ?? 0}'),
        padding: const EdgeInsets.all(Gap.s16),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ref.t('f_today_caps'), style: AppText.sectionLabel(context)),
                  Text(
                    tParts.first,
                    style: AppText.title(context).copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (tParts.length > 1)
                    Text(tParts.last, style: AppText.caption(context)),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 44,
              margin: const EdgeInsets.only(right: Gap.s12),
              color: M.cardBorder,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ref.t('mq_route', {
                      'from': line.stations.first,
                      'to': _short(line.stations.last),
                    }),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.s8),
            _PinBadge(
              verifiedLabel: ref.t('f_verified'),
              pin: driverView ? ride?.pin : null,
              checkedIn: checkedIn,
            ),
          ],
        ),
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

/// Live city-wide impact strip; hidden until loaded and on error.
class _CityImpact extends ConsumerWidget {
  const _CityImpact({required this.future});
  final Future<p.CityImpact> future;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<p.CityImpact>(
      future: future,
      builder: (context, snap) {
        final c = snap.data;
        if (c == null) return const SizedBox.shrink();
        return ImpactStrip(
          rupees: c.moneySaved.toDouble(),
          co2Kg: c.co2SavedKg.toDouble(),
          carsOff: c.carsOffRoadDaily.toDouble(),
          onTap: () => context.push('/impact'),
        );
      },
    );
  }
}

/// Small PIN badge on the ride row. Driver: today's digits on mini board
/// tiles. Rider: four empty tiles, or a check once checked in.
class _PinBadge extends StatelessWidget {
  const _PinBadge({this.pin, this.checkedIn = false, this.verifiedLabel = 'Verified'});
  final String verifiedLabel;
  final String? pin;
  final bool checkedIn;

  @override
  Widget build(BuildContext context) {
    final digits = (pin ?? '    ').padRight(4).split('').take(4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('PIN', style: AppText.sectionLabel(context)),
        const SizedBox(height: Gap.s4),
        if (checkedIn && pin == null)
          Container(
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: Gap.s8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: M.primaryGreenSoft,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_rounded, size: 14, color: M.primaryInk),
                const SizedBox(width: 2),
                Text(
                  verifiedLabel,
                  style: AppText.caption(context).copyWith(
                    color: M.primaryInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final d in digits)
                Container(
                  width: 18,
                  height: 26,
                  margin: const EdgeInsets.only(left: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: M.isDark
                        ? const Color(0xFF0A0D14)
                        : const Color(0xFF1C2029),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    d.trim().isEmpty ? '' : d,
                    style: AppText.label(context).copyWith(
                      color: const Color(0xFFF4F1EA),
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
