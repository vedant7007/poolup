import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class BackupMatchesScreen extends ConsumerStatefulWidget {
  final int rideId;
  final BackupCancelResult? initialResult;

  const BackupMatchesScreen({
    super.key,
    required this.rideId,
    this.initialResult,
  });

  @override
  ConsumerState<BackupMatchesScreen> createState() =>
      _BackupMatchesScreenState();
}

class _BackupMatchesScreenState extends ConsumerState<BackupMatchesScreen> {
  bool _searching = true;
  BackupCancelResult? _result;
  String? _error;
  final Set<int> _notifiedIds = {};

  @override
  void initState() {
    super.initState();
    _initSearch();
  }

  Future<void> _initSearch() async {
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      await Future.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      if (widget.initialResult != null) {
        setState(() {
          _result = widget.initialResult;
          _searching = false;
        });
        return;
      }
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final res =
          await ref.read(repoProvider).cancelRide(widget.rideId, riderId);
      if (!mounted) return;
      setState(() {
        _result = res;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = 'Couldn\'t find backup commuters.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backup Matches')),
      body: SafeArea(
        child: _searching
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        color: PoolUpColors.primaryGreen,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Finding backup commuters...',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Checking nearby verified riders on your route',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              )
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _initSearch)
                : _result == null
                    ? const EmptyStateView(
                        icon: '🔍',
                        title: 'No backup commuters found',
                        subtitle: 'We\'ll notify your crew.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: PoolUpColors.dangerSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reliability ${_result!.reliabilityDelta}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(color: PoolUpColors.danger),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_result!.reason} New score: ${_result!.newReliability}/100.',
                                  style: const TextStyle(
                                    color: PoolUpColors.danger,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Suggested Backup Commuters',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          ..._result!.matches.map((m) {
                            final notified = _notifiedIds.contains(m.plan.id);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.rider.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${m.score}% match · ⭐ ${m.rider.reliability} · ±${m.timeDiffMin} min',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 125,
                                      height: 42,
                                      child: ElevatedButton(
                                        onPressed: notified
                                            ? null
                                            : () {
                                                setState(() => _notifiedIds
                                                    .add(m.plan.id));
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Notified crew & ${m.rider.name}!',
                                                    ),
                                                  ),
                                                );
                                              },
                                        child: Text(notified
                                            ? 'Notified ✓'
                                            : 'Notify Crew'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => context.go('/home'),
                            child: const Text('Back to Home'),
                          ),
                        ],
                      ),
      ),
    );
  }
}
