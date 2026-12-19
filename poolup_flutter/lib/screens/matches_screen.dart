import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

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
        _error = 'Couldn\'t load your matches.';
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
            widget.role == PlanRole.seeking
                ? 'Join request sent to ${m.rider.name}!'
                : 'Invite sent to ${m.rider.name}!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submittingIds.remove(m.plan.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorText(e, 'Action failed. Please try again.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Best Matches'),
        actions: [
          TextButton(
            onPressed: () => context.go('/crew/1'),
            child: const Text('Open Crew'),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const ListSkeleton(count: 4, itemHeight: 165)
            : _error != null
                ? ErrorStateView(
                    title: _error!,
                    onRetry: _loadMatches,
                  )
                : (_matches == null || _matches!.isEmpty)
                    ? EmptyStateView(
                        icon: '🔍',
                        title: 'No matches yet.',
                        subtitle: 'Widen your time window?',
                        actionLabel: 'Try ±45 minutes',
                        onAction: () => _loadMatches(flexOverride: 45),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _matches!.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, i) =>
                            _buildMatchCard(context, _matches![i]),
                      ),
      ),
    );
  }

  Widget _buildMatchCard(BuildContext context, MatchResult m) {
    final expanded = _expandedIds.contains(m.plan.id);
    final sending = _submittingIds.contains(m.plan.id);
    final sent = _sentIds.contains(m.plan.id);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() {
            if (expanded) {
              _expandedIds.remove(m.plan.id);
            } else {
              _expandedIds.add(m.plan.id);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ScoreRing(score: m.score),
                  const SizedBox(width: 14),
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
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (m.rider.orgVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded,
                                  size: 16, color: PoolUpColors.primaryGreen),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.orgName ?? 'Verified Commuter',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '⭐ ${m.rider.reliability}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              m.plan.vehicle == VehicleType.car
                                  ? Icons.directions_car_rounded
                                  : Icons.two_wheeler_rounded,
                              size: 15,
                              color: PoolUpColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              m.plan.vehicle == VehicleType.car ? 'Car' : 'Bike',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: PoolUpColors.textSecondary),
                            ),
                            const Spacer(),
                            Text(
                              '≈ ₹${m.estShare.round()}/ride',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PoolUpColors.primaryGreenDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaPill('Pickup ${m.pickupKm.toStringAsFixed(1)} km away'),
                  _MetaPill('Drop ${m.dropKm.toStringAsFixed(1)} km'),
                  _MetaPill('±${m.timeDiffMin} min'),
                  _MetaPill(_daysText(m.sharedDays)),
                ],
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 280),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox.shrink(),
                secondChild: _MatchDnaPanel(match: m),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        if (expanded) {
                          _expandedIds.remove(m.plan.id);
                        } else {
                          _expandedIds.add(m.plan.id);
                        }
                      });
                    },
                    icon: Icon(expanded
                        ? Icons.expand_less_rounded
                        : Icons.biotech_rounded),
                    label: Text(expanded ? 'Hide Match DNA' : 'Match DNA'),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 165,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: (sending || sent) ? null : () => _onAction(m),
                      child: sending
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PoolUpColors.onLime,
                              ),
                            )
                          : Text(
                              sent
                                  ? 'Requested ✓'
                                  : widget.role == PlanRole.seeking
                                      ? 'Request to Join'
                                      : 'Invite',
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _daysText(List<int> days) {
    if (days.length == 5 && !days.contains(6) && !days.contains(7)) {
      return 'Mon–Fri';
    }
    const map = {1: 'M', 2: 'T', 3: 'W', 4: 'T', 5: 'F', 6: 'S', 7: 'S'};
    return days.map((d) => map[d] ?? '').join(' ');
  }
}

class _ScoreRing extends StatelessWidget {
  final int score;

  const _ScoreRing({required this.score});

  @override
  Widget build(BuildContext context) {
    final color = score >= 80
        ? PoolUpColors.primaryGreen
        : score >= 65
            ? PoolUpColors.streakOrange
            : PoolUpColors.textSecondary;

    return SizedBox(
      width: 60,
      height: 60,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: score / 100),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, val, __) {
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  value: val,
                  strokeWidth: 6,
                  backgroundColor: PoolUpColors.background,
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text(
                '${(val * 100).round()}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MatchDnaPanel extends StatelessWidget {
  final MatchResult match;

  const _MatchDnaPanel({required this.match});

  @override
  Widget build(BuildContext context) {
    final bars = [
      ('Pickup', match.pickupPct ?? 90),
      ('Drop', match.dropPct ?? 88),
      ('Time', match.timePct ?? 85),
      ('Days', match.daysPct ?? 100),
      ('Org', match.orgPct ?? (match.sameOrg ? 100 : 0)),
      ('Reliability', match.reliabilityPct ?? match.rider.reliability),
    ];

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PoolUpColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MATCH DNA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
              Text(
                'MATCH ${match.score}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: PoolUpColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...bars.map((b) => _DnaBar(label: b.$1, pct: b.$2)),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: PoolUpColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct / 100),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, val, __) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 8,
                    backgroundColor: PoolUpColors.border,
                    color: pct >= 80
                        ? PoolUpColors.primaryGreen
                        : PoolUpColors.streakOrange,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 30,
            child: Text(
              '$pct',
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String text;

  const _MetaPill(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: PoolUpColors.background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: PoolUpColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
