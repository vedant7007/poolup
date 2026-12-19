import 'package:flutter/material.dart' hide Split;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../design/metro.dart';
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
        content: Text(
          accept
              ? 'The server will recalculate the ride split.'
              : 'The dispute will be marked rejected.',
        ),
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
          content: Text(accept ? 'Dispute accepted' : 'Dispute rejected'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final splitsAsync = ref.watch(mySplitsProvider);
    final disputesAsync = ref.watch(myDisputesProvider);
    final myId = ref.watch(sessionProvider).riderId ?? 1;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Payments'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'To pay'),
            Tab(text: 'To receive'),
            Tab(text: 'Disputes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          splitsAsync.when(
            loading: () => const ListSkeleton(count: 3, itemHeight: 96),
            error: (_, _) => ErrorStateView(
              title: 'Couldn\'t load payments',
              onRetry: () => ref.invalidate(mySplitsProvider),
            ),
            data: (splits) {
              final toPay = splits.where((s) => s.payerId == myId).toList();
              if (toPay.isEmpty) {
                return const EmptyStateView(
                  icon: '✅',
                  title: 'You\'re all settled up',
                  subtitle: 'No pending ride splits to pay.',
                );
              }
              return _buildSplitList(context, toPay);
            },
          ),
          splitsAsync.when(
            loading: () => const ListSkeleton(count: 3, itemHeight: 96),
            error: (_, _) => ErrorStateView(
              title: 'Couldn\'t load receivables',
              onRetry: () => ref.invalidate(mySplitsProvider),
            ),
            data: (splits) {
              final toReceive = splits.where((s) => s.payeeId == myId).toList();
              if (toReceive.isEmpty) {
                return const EmptyStateView(
                  icon: '💰',
                  title: 'Nothing to receive',
                  subtitle: 'Splits owed to you will appear here.',
                );
              }
              return _buildSplitList(context, toReceive);
            },
          ),
          disputesAsync.when(
            loading: () => const ListSkeleton(count: 2, itemHeight: 110),
            error: (_, _) => ErrorStateView(
              title: 'Couldn\'t load disputes',
              onRetry: () => ref.invalidate(myDisputesProvider),
            ),
            data: (disputes) {
              if (disputes.isEmpty) {
                return const EmptyStateView(
                  icon: '✅',
                  title: 'No disputes',
                  subtitle: 'Transparent cost-sharing keeps everyone aligned.',
                );
              }
              return ListView.separated(
                padding: _listPadding,
                itemCount: disputes.length,
                separatorBuilder: (_, _) => const SizedBox(height: Gap.s12),
                itemBuilder: (context, i) {
                  final d = disputes[i];
                  return Enter(
                    index: i,
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${d.raisedByName ?? 'Rider'} · ${d.reason}',
                                  style: AppText.headline(context),
                                ),
                              ),
                              const SizedBox(width: Gap.s8),
                              _disputeChip(d.status),
                            ],
                          ),
                          if (d.note != null) ...[
                            const SizedBox(height: Gap.s4),
                            Text(
                              d.note!,
                              style: AppText.body(
                                context,
                              ).copyWith(color: M.secondary),
                            ),
                          ],
                          if (d.status == DisputeStatus.open) ...[
                            const SizedBox(height: Gap.s16),
                            Row(
                              children: [
                                Expanded(
                                  child: SecondaryButton(
                                    label: 'Reject',
                                    onPressed: () => _respondDispute(d, false),
                                  ),
                                ),
                                const SizedBox(width: Gap.s12),
                                Expanded(
                                  child: PrimaryButton(
                                    label: 'Accept',
                                    onPressed: () => _respondDispute(d, true),
                                  ),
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
      padding: _listPadding,
      itemCount: splits.length,
      separatorBuilder: (_, _) => const SizedBox(height: Gap.s12),
      itemBuilder: (context, i) {
        final s = splits[i];
        return Enter(
          index: i,
          child: AppCard(
            onTap: () => context.push('/split/${s.id}'),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: M.raised,
                    borderRadius: BorderRadius.circular(Gap.s12),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    size: 20,
                    color: M.secondary,
                  ),
                ),
                const SizedBox(width: Gap.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.rideLabel ?? 'PoolUp ride #${s.rideId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.headline(context),
                      ),
                      const SizedBox(height: Gap.s4),
                      Text(
                        '${s.counterpartyName ?? 'Commuter'} · ₹${s.amount.toStringAsFixed(0)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.s8),
                _splitChip(s.status),
              ],
            ),
          ),
        );
      },
    );
  }
}

const _listPadding = EdgeInsets.fromLTRB(
  Gap.screen,
  Gap.s16,
  Gap.screen,
  Gap.s32,
);

Widget _splitChip(SplitStatus s) => switch (s) {
  SplitStatus.unpaid => StatusChip('Unpaid', color: M.streakOrange),
  SplitStatus.paidClaimed => StatusChip('Awaiting driver', color: M.info),
  SplitStatus.settled => StatusChip('Settled', color: M.primaryInk),
  SplitStatus.disputed => StatusChip('Disputed', color: M.danger),
};

Widget _disputeChip(DisputeStatus s) => switch (s) {
  DisputeStatus.open => StatusChip('Open', color: M.streakOrange),
  DisputeStatus.accepted => StatusChip('Accepted', color: M.primaryInk),
  DisputeStatus.rejected => StatusChip('Rejected', color: M.secondary),
  DisputeStatus.escalated => StatusChip('Escalated', color: M.danger),
};
