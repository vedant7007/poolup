import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';

class MatchesScreen extends ConsumerStatefulWidget {
  final int planId;
  final PlanRole role;

  const MatchesScreen({
    super.key,
    required this.planId,
    this.role = PlanRole.seeking,
  });

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  List<MatchResult>? _matches;
  bool _loading = true;
  String? _error;
  final Set<int> _expandedIds = {};
  final Set<int> _submittingIds = {};
  final Set<int> _sentIds = {};

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches({int? flexOverride}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(repoProvider)
          .findMatches(widget.planId, overrideFlexMinutes: flexOverride);
      if (!mounted) return;
      setState(() {
        _matches = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'e_err_matches';
      });
    }
  }

  Future<void> _onAction(MatchResult m) async {
    if (_submittingIds.contains(m.plan.id) || _sentIds.contains(m.plan.id)) {
      return;
    }
    setState(() => _submittingIds.add(m.plan.id));
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      await ref
          .read(repoProvider)
          .requestJoin(m.crewId ?? 1, riderId, widget.planId);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      setState(() {
        _submittingIds.remove(m.plan.id);
        _sentIds.add(m.plan.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              widget.role == PlanRole.seeking ? 'e_join_sent' : 'e_invite_sent',
              ref.read(langProvider),
              {'name': m.rider.name},
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submittingIds.remove(m.plan.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorText(e, tr('e_action_failed', ref.read(langProvider))),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('e_best_matches')),
        actions: [
          TextButton(
            onPressed: () => context.go('/crew/1'),
            child: Text(ref.t('e_open_crew')),
          ),
          const SizedBox(width: Gap.s8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const ListSkeleton(count: 4, itemHeight: 168)
            : _error != null
            ? ErrorStateView(title: ref.t(_error!), onRetry: _loadMatches)
            : (_matches == null || _matches!.isEmpty)
            ? EmptyStateView(
                icon: Icons.search_rounded,
                title: ref.t('e_no_matches'),
                subtitle: ref.t('e_no_matches_body'),
                actionLabel: ref.t('e_try_45'),
                onAction: () => _loadMatches(flexOverride: 45),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  Gap.s8,
                  Gap.screen,
                  Gap.s32,
                ),
                itemCount: _matches!.length,
                separatorBuilder: (_, _) => const SizedBox(height: Gap.s12),
                itemBuilder: (context, i) => Enter(
                  index: i,
                  child: _buildMatchCard(context, _matches![i]),
                ),
              ),
      ),
    );
  }

  void _toggle(int id) => setState(() {
    if (!_expandedIds.remove(id)) _expandedIds.add(id);
  });

  Widget _buildMatchCard(BuildContext context, MatchResult m) {
    final expanded = _expandedIds.contains(m.plan.id);
    final sending = _submittingIds.contains(m.plan.id);
    final sent = _sentIds.contains(m.plan.id);
    final caption = AppText.caption(context);

    return AppCard(
      onTap: () => _toggle(m.plan.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _ScoreRing(score: m.score),
              const SizedBox(width: Gap.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            m.rider.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.headline(
                              context,
                            ).copyWith(color: M.ink),
                          ),
                        ),
                        if (m.rider.orgVerified) ...[
                          const SizedBox(width: Gap.s4),
                          Icon(Icons.verified_rounded, size: 16, color: M.info),
                        ],
                      ],
                    ),
                    Text(
                      m.orgName ?? ref.t('e_verified_commuter'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: caption,
                    ),
                    const SizedBox(height: Gap.s4),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 14, color: M.warning),
                        const SizedBox(width: 2),
                        Text('${m.rider.reliability}', style: caption),
                        const SizedBox(width: Gap.s12),
                        Icon(
                          m.plan.vehicle == VehicleType.car
                              ? Icons.directions_car_rounded
                              : Icons.two_wheeler_rounded,
                          size: 14,
                          color: M.secondary,
                        ),
                        const SizedBox(width: Gap.s4),
                        Flexible(
                          child: Text(
                            ref.t(
                              m.plan.vehicle == VehicleType.car
                                  ? 'd_vehicle_car'
                                  : 'd_vehicle_bike',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: caption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.s8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${m.estShare.round()}',
                    style: AppText.headline(context).copyWith(
                      color: M.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(ref.t('e_per_ride'), style: caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: Gap.s12),
          Wrap(
            spacing: Gap.s8,
            runSpacing: Gap.s8,
            children: [
              _MetaPill(
                Icons.trip_origin_rounded,
                ref.t('e_pickup_km', {'km': m.pickupKm.toStringAsFixed(1)}),
              ),
              _MetaPill(
                Icons.place_outlined,
                ref.t('e_drop_km', {'km': m.dropKm.toStringAsFixed(1)}),
              ),
              _MetaPill(
                Icons.schedule_rounded,
                ref.t('e_pm_min', {'n': m.timeDiffMin}),
              ),
              _MetaPill(Icons.calendar_today_rounded, _daysText(m.sharedDays)),
            ],
          ),
          AnimatedSize(
            duration: Motion.slow,
            curve: Motion.curve,
            alignment: Alignment.topCenter,
            child: expanded
                ? _MatchDnaPanel(match: m)
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: Gap.s12),
          Row(
            children: [
              Flexible(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: M.secondary,
                    minimumSize: const Size(0, Gap.minTap),
                  ),
                  onPressed: () => _toggle(m.plan.id),
                  icon: Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(
                    ref.t(expanded ? 'e_hide_details' : 'e_why_match'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: Gap.s8),
              SizedBox(
                width: 156,
                child: sent
                    ? SecondaryButton(
                        label: ref.t('e_requested'),
                        icon: Icons.check_rounded,
                        onPressed: null,
                      )
                    : PrimaryButton(
                        label: ref.t(
                          widget.role == PlanRole.seeking
                              ? 'e_request_join'
                              : 'e_invite',
                        ),
                        loading: sending,
                        onPressed: () => _onAction(m),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _daysText(List<int> days) {
    if (days.length == 5 && !days.contains(6) && !days.contains(7)) {
      return ref.t('e_mon_fri');
    }
    final initials = ref.t('e_day_initials').split(',');
    return days.map((d) => d >= 1 && d <= 7 ? initials[d - 1] : '').join(' ');
  }
}

Color _scoreColor(int score) => score >= 80
    ? M.primaryInk
    : score >= 65
    ? M.warning
    : M.muted;

/// Thin ring with the score in the middle; draws in once (300 ms).
class _ScoreRing extends ConsumerWidget {
  final int score;

  const _ScoreRing({required this.score});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _scoreColor(score);
    final rm = reduceMotion(context);
    return Semantics(
      label: ref.t('e_score_sem', {'n': score}),
      excludeSemantics: true,
      child: SizedBox(
        width: 52,
        height: 52,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: rm ? score / 100 : 0, end: score / 100),
          duration: Motion.slow,
          curve: Motion.curve,
          builder: (_, val, _) => Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: val,
                  strokeWidth: 4,
                  backgroundColor: M.raised,
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text.rich(
                TextSpan(
                  text: '$score',
                  style: AppText.headline(context).copyWith(
                    color: M.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  children: [
                    TextSpan(
                      text: '%',
                      style: AppText.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Match DNA": the labelled reasons behind the score.
class _MatchDnaPanel extends ConsumerWidget {
  final MatchResult match;

  const _MatchDnaPanel({required this.match});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bars = [
      (ref.t('e_pickup_distance'), match.pickupPct ?? 90),
      (ref.t('e_drop_distance'), match.dropPct ?? 88),
      (ref.t('e_departure_time'), match.timePct ?? 85),
      (ref.t('e_shared_days'), match.daysPct ?? 100),
      (ref.t('e_same_org'), match.orgPct ?? (match.sameOrg ? 100 : 0)),
      (ref.t('e_reliability'), match.reliabilityPct ?? match.rider.reliability),
    ];

    return Container(
      margin: const EdgeInsets.only(top: Gap.s12),
      padding: const EdgeInsets.all(Gap.s12),
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(Gap.buttonRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ref.t('e_match_dna'),
                  style: AppText.sectionLabel(context),
                ),
              ),
              Text(
                ref.t('e_overall', {'n': match.score}),
                style: AppText.label(context).copyWith(color: M.ink),
              ),
            ],
          ),
          const SizedBox(height: Gap.s8),
          for (final b in bars) _DnaBar(label: b.$1, pct: b.$2),
        ],
      ),
    );
  }
}

class _DnaBar extends StatelessWidget {
  final String label;
  final int pct;

  const _DnaBar({required this.label, required this.pct});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.s4),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: AppText.caption(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: ProgressBar(
              value: pct / 100,
              height: 6,
              color: _scoreColor(pct),
              trackColor: M.cardBorder,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$pct%',
              textAlign: TextAlign.end,
              style: AppText.label(context).copyWith(
                color: M.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaPill(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Gap.s8,
        vertical: Gap.s4,
      ),
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: M.secondary),
          const SizedBox(width: Gap.s4),
          Text(text, style: AppText.caption(context)),
        ],
      ),
    );
  }
}
