import 'package:flutter/material.dart' hide Split;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _respondDispute(Dispute d, bool accept) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(accept ? 'Accept dispute?' : 'Reject dispute?'),
        content: Text(accept
            ? 'The server will recalculate the ride split.'
            : 'The dispute will be marked rejected.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(accept ? 'Accept' : 'Reject'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(repoProvider).respondDispute(d.id, accept, null);
    ref.invalidate(myDisputesProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(accept ? 'Dispute accepted' : 'Dispute rejected')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final splitsAsync = ref.watch(mySplitsProvider);
    final disputesAsync = ref.watch(myDisputesProvider);
    final myId = ref.watch(sessionProvider).riderId ?? 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'To Pay'),
            Tab(text: 'To Receive'),
            Tab(text: 'Disputes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          splitsAsync.when(
            loading: () => const ListSkeleton(count: 3, itemHeight: 96),
            error: (_, __) => ErrorStateView(
              title: 'Couldn\'t load payments',
              onRetry: () => ref.invalidate(mySplitsProvider),
            ),
            data: (splits) {
              final toPay = splits.where((s) => s.payerId == myId).toList();
              if (toPay.isEmpty) {
                return const EmptyStateView(
                  icon: '✅',
                  title: 'You\'re all settled up ✓',
                  subtitle: 'No pending ride splits to pay.',
                );
              }
              return _buildSplitList(context, toPay);
            },
          ),
          splitsAsync.when(
            loading: () => const ListSkeleton(count: 3, itemHeight: 96),
            error: (_, __) => ErrorStateView(
              title: 'Couldn\'t load receivables',
              onRetry: () => ref.invalidate(mySplitsProvider),
            ),
            data: (splits) {
              final toReceive = splits.where((s) => s.payeeId == myId).toList();
              if (toReceive.isEmpty) {
                return const EmptyStateView(
                  icon: '💸',
                  title: 'Nothing to receive',
                  subtitle: 'Splits owed to you will appear here.',
                );
              }
              return _buildSplitList(context, toReceive);
            },
          ),
          disputesAsync.when(
            loading: () => const ListSkeleton(count: 2, itemHeight: 110),
            error: (_, __) => ErrorStateView(
              title: 'Couldn\'t load disputes',
              onRetry: () => ref.invalidate(myDisputesProvider),
            ),
            data: (disputes) {
              if (disputes.isEmpty) {
                return const EmptyStateView(
                  icon: '🤝',
                  title: 'No disputes',
                  subtitle: 'Transparent cost-sharing keeps everyone aligned.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: disputes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final d = disputes[i];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${d.raisedByName ?? 'Rider'} · ${d.reason}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              _StatusChip(d.status.name.toUpperCase()),
                            ],
                          ),
                          if (d.note != null) ...[
                            const SizedBox(height: 6),
                            Text(d.note!,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                          if (d.status == DisputeStatus.open) ...[
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => _respondDispute(d, false),
                                  child: const Text('Reject'),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () => _respondDispute(d, true),
                                  child: const Text('Accept'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSplitList(BuildContext context, List<Split> splits) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: splits.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final s = splits[i];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(s.rideLabel ?? 'PoolUp Ride #${s.rideId}',
                style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text('${s.counterpartyName ?? 'Commuter'} · ₹${s.amount.toStringAsFixed(0)}'),
            trailing: _StatusChip(s.status.name.toUpperCase()),
            onTap: () => context.push('/split/${s.id}'),
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;

  const _StatusChip(this.label);

  @override
  Widget build(BuildContext context) {
    final isGood = label == 'SETTLED' || label == 'ACCEPTED';
    final isWarn = label == 'PAIDCLAIMED' || label == 'OPEN';
    final color = isGood
        ? PoolUpColors.primaryGreenDark
        : isWarn
            ? PoolUpColors.streakOrange
            : PoolUpColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
