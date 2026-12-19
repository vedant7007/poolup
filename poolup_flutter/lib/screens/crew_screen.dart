import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';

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
        _error = 'Couldn\'t load crew details.';
      });
    }
  }

  Future<void> _leaveCrew() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave crew?'),
        content: const Text(
          'Leaving your Commute Crew will end your shared crew streak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: PoolUpColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Leave Crew'),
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
            content: Text(accept ? 'Rider accepted!' : 'Request rejected')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Commute Crew'),
        actions: [
          TextButton(
            onPressed: () => context.push('/requests'),
            child: const Text('Requests'),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 140)
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _load)
                : _crew == null
                    ? EmptyStateView(
                        icon: '🚗',
                        title: 'No active crew',
                        subtitle: 'Find a crew on your daily route.',
                        actionLabel: 'Find Matches',
                        onAction: () => context.go('/plan/new'),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _crew!.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: PoolUpColors.streakOrangeSoft,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        child: Row(
                                          children: [
                                            const PulsingFlame(size: 16),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${_crew!.streak}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    PoolUpColors.streakOrange,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '8:30 AM · Mon–Fri · Best streak ${_crew!.bestStreak}d',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 16),
                                  const AnimatedRouteLine(
                                    pickup: 'Kompally',
                                    drop: 'CMR Technical Campus',
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () => context.go('/ride/0'),
                                    child: const Text('Open Today\'s Ride'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text('Crew Members',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 10),
                          ..._members.map((m) {
                            final isDriver = m.id == _crew!.driverId;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        PoolUpColors.primaryGreenSoft,
                                    child: Text(
                                      m.name.substring(0, 1),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: PoolUpColors.primaryGreenDark,
                                      ),
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Text(m.name),
                                      if (isDriver) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color:
                                                PoolUpColors.primaryGreenSoft,
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                          child: const Text(
                                            'Driver',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  PoolUpColors.primaryGreenDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  subtitle: Text(
                                      'Reliability ${m.reliability}/100 · ${m.currentStreak}d streak'),
                                ),
                              ),
                            );
                          }),
                          if (_requests.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text('Pending Requests (Driver)',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                            ..._requests.map((req) => Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                req.rider?.name ?? 'Rider',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                              Text(
                                                '${req.orgName ?? 'CMRTC'} · Reliability ${req.rider?.reliability ?? 80}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              _respondRequest(req.id, false),
                                          child: const Text('Reject'),
                                        ),
                                        const SizedBox(width: 4),
                                        FilledButton(
                                          onPressed: () =>
                                              _respondRequest(req.id, true),
                                          child: const Text('Accept'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                          ],
                          const SizedBox(height: 20),
                          OutlinedButton(
                            onPressed: _leaveCrew,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: PoolUpColors.danger,
                              side: const BorderSide(color: PoolUpColors.danger),
                            ),
                            child: const Text('Leave Crew'),
                          ),
                        ],
                      ),
      ),
    );
  }
}
