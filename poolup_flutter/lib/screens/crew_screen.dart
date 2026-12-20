import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';

class CrewScreen extends ConsumerStatefulWidget {
  final int crewId;

  const CrewScreen({super.key, required this.crewId});

  @override
  ConsumerState<CrewScreen> createState() => _CrewScreenState();
}

class _CrewScreenState extends ConsumerState<CrewScreen> {
  Crew? _crew;
  List<Rider> _members = [];
  List<JoinRequest> _requests = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(repoProvider);
      final crew = await repo.getCrew(widget.crewId);
      final members = await repo.crewMembers(widget.crewId);
      final requests = await repo.pendingRequests(crew.driverId);
      if (!mounted) return;
      setState(() {
        _crew = crew;
        _members = members;
        _requests = requests;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'e_err_crew';
      });
    }
  }

  Future<void> _leaveCrew() async {
    final lang = ref.read(langProvider);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('e_leave_crew_q', lang)),
        content: Text(tr('e_leave_crew_body', lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr('c_cancel', lang)),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: M.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr('e_leave_crew', lang)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final riderId = ref.read(sessionProvider).riderId ?? 1;
    await ref.read(repoProvider).leaveCrew(widget.crewId, riderId);
    ref.invalidate(dashboardProvider);
    if (!mounted) return;
    context.go('/home');
  }

  Future<void> _respondRequest(int reqId, bool accept) async {
    await ref.read(repoProvider).respondJoinRequest(reqId, accept);
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              accept ? 'e_rider_accepted' : 'e_request_rejected',
              ref.read(langProvider),
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('e_commute_crew')),
        actions: [
          TextButton(
            onPressed: () => context.push('/requests'),
            child: Text(ref.t('e_requests')),
          ),
          const SizedBox(width: Gap.s8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 140)
            : _error != null
            ? ErrorStateView(title: ref.t(_error!), onRetry: _load)
            : _crew == null
            ? EmptyStateView(
                icon: Icons.directions_car_rounded,
                title: ref.t('e_no_crew'),
                subtitle: ref.t('e_no_crew_body'),
                actionLabel: ref.t('e_find_matches'),
                onAction: () => context.go('/plan/new'),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  Gap.s8,
                  Gap.screen,
                  Gap.s32,
                ),
                children: [
                  Enter(child: _crewCard(context)),
                  const SizedBox(height: Gap.s24),
                  SectionHeader(ref.t('e_crew_members')),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.s16,
                      vertical: Gap.s4,
                    ),
                    child: Column(
                      children: [
                        for (final (i, m) in _members.indexed) ...[
                          if (i > 0) Divider(height: 1, color: M.cardBorder),
                          _memberRow(context, m),
                        ],
                      ],
                    ),
                  ),
                  if (_requests.isNotEmpty) ...[
                    const SizedBox(height: Gap.s24),
                    SectionHeader(ref.t('e_pending_requests')),
                    for (final req in _requests)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Gap.s12),
                        child: _requestCard(context, req),
                      ),
                  ],
                  const SizedBox(height: Gap.s24),
                  SecondaryButton(
                    label: ref.t('e_leave_crew'),
                    icon: Icons.logout_rounded,
                    color: M.danger,
                    onPressed: _leaveCrew,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _crewCard(BuildContext context) {
    final crew = _crew!;
    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  crew.name,
                  style: AppText.title(context).copyWith(color: M.ink),
                ),
              ),
              StatusChip(
                ref.t('e_day_streak', {'n': crew.streak}),
                color: M.streakOrange,
                icon: Icons.local_fire_department_rounded,
              ),
            ],
          ),
          const SizedBox(height: Gap.s4),
          Text(
            ref.t('e_crew_schedule', {'n': crew.bestStreak}),
            style: AppText.caption(context),
          ),
          const SizedBox(height: Gap.s16),
          const AnimatedRouteLine(
            pickup: 'Kompally',
            drop: 'CMR Technical Campus',
          ),
          const SizedBox(height: Gap.s16),
          PrimaryButton(
            label: ref.t('e_open_todays_ride'),
            onPressed: () => context.go('/ride/0'),
          ),
        ],
      ),
    );
  }

  Widget _memberRow(BuildContext context, Rider m) {
    final isDriver = m.id == _crew!.driverId;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.s12),
      child: Row(
        children: [
          AvatarInitials(m.name),
          const SizedBox(width: Gap.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headline(context).copyWith(color: M.ink),
                ),
                Text(
                  ref.t('e_member_line', {
                    'r': m.reliability,
                    'n': m.currentStreak,
                  }),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption(context),
                ),
              ],
            ),
          ),
          if (isDriver) StatusChip(ref.t('driver'), color: M.primaryInk),
        ],
      ),
    );
  }

  Widget _requestCard(BuildContext context, JoinRequest req) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  req.rider?.name ?? ref.t('e_rider'),
                  style: AppText.headline(context).copyWith(color: M.ink),
                ),
                Text(
                  ref.t('e_request_line', {
                    'org': req.orgName ?? 'CMRTC',
                    'r': req.rider?.reliability ?? 80,
                  }),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption(context),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: M.secondary,
              minimumSize: const Size(Gap.minTap, Gap.minTap),
            ),
            onPressed: () => _respondRequest(req.id, false),
            child: Text(ref.t('e_decline')),
          ),
          const SizedBox(width: Gap.s4),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(Gap.minTap, Gap.minTap),
            ),
            onPressed: () => _respondRequest(req.id, true),
            child: Text(ref.t('e_accept')),
          ),
        ],
      ),
    );
  }
}
