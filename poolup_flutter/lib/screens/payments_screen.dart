import 'package:flutter/material.dart' hide Split;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/whatsapp.dart';
import '../widgets/back_home.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final Set<int> _responding = {};

  Future<void> _refresh() async {
    ref.invalidate(mySplitsProvider);
    ref.invalidate(myDisputesProvider);
    try {
      await Future.wait([
        ref.read(mySplitsProvider.future),
        ref.read(myDisputesProvider.future),
      ]);
    } catch (_) {}
  }

  /// Payee side: nudge a crewmate who has not paid yet.
  void _remind(Split s) {
    shareOnWhatsApp(
      tr('m_remind_msg', ref.read(langProvider), {
        'name': s.counterpartyName ?? tr('m_crewmate', ref.read(langProvider)),
        'amount': s.amount.toStringAsFixed(0),
        'ride': s.rideLabel ?? tr('m_your_ride', ref.read(langProvider)),
      }),
      fallbackMessage: tr('m_whatsapp_failed', ref.read(langProvider)),
    );
  }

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
    final lang = ref.read(langProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          tr(accept ? 'e_accept_dispute_q' : 'e_reject_dispute_q', lang),
        ),
        content: Text(
          tr(accept ? 'e_accept_dispute_body' : 'e_reject_dispute_body', lang),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr('c_cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr(accept ? 'e_accept' : 'e_reject', lang)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted || _responding.contains(d.id)) return;
    HapticFeedback.mediumImpact();
    setState(() => _responding.add(d.id));
    try {
      await ref.read(repoProvider).respondDispute(d.id, accept, null);
    } catch (e) {
      showError(e);
      return;
    } finally {
      if (mounted) setState(() => _responding.remove(d.id));
    }
    ref.invalidate(myDisputesProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              accept ? 'e_dispute_accepted' : 'e_dispute_rejected',
              ref.read(langProvider),
            ),
          ),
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
        leading: backOrHome(context),
        title: Text(ref.t('payments')),
        bottom: TabBar(
          controller: _tabController,
          // Telugu and Hindi labels are long: scroll instead of clipping.
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: ref.t('e_to_pay')),
            Tab(text: ref.t('e_to_receive')),
            Tab(text: ref.t('e_disputes')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          splitsAsync.when(
            loading: () => const ListSkeleton(count: 3, itemHeight: 96),
            error: (_, _) => ErrorStateView(
              title: ref.t('e_err_payments'),
              onRetry: () => ref.invalidate(mySplitsProvider),
            ),
            data: (splits) {
              final toPay = splits.where((s) => s.payerId == myId).toList();
              if (toPay.isEmpty) {
                return EmptyStateView(
                  icon: '✅',
                  title: ref.t('e_all_settled'),
                  subtitle: ref.t('e_no_to_pay'),
                );
              }
              return _buildSplitList(context, toPay);
            },
          ),
          splitsAsync.when(
            loading: () => const ListSkeleton(count: 3, itemHeight: 96),
            error: (_, _) => ErrorStateView(
              title: ref.t('e_err_receivables'),
              onRetry: () => ref.invalidate(mySplitsProvider),
            ),
            data: (splits) {
              final toReceive = splits.where((s) => s.payeeId == myId).toList();
              if (toReceive.isEmpty) {
                return EmptyStateView(
                  icon: '💰',
                  title: ref.t('e_nothing_receive'),
                  subtitle: ref.t('e_nothing_receive_body'),
                );
              }
              return _buildSplitList(context, toReceive, remind: true);
            },
          ),
          disputesAsync.when(
            loading: () => const ListSkeleton(count: 2, itemHeight: 110),
            error: (_, _) => ErrorStateView(
              title: ref.t('e_err_disputes'),
              onRetry: () => ref.invalidate(myDisputesProvider),
            ),
            data: (disputes) {
              if (disputes.isEmpty) {
                return EmptyStateView(
                  icon: '✅',
                  title: ref.t('e_no_disputes'),
                  subtitle: ref.t('e_no_disputes_body'),
                );
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                                    '${d.raisedByName ?? ref.t('e_rider')} · ${d.reason}',
                                    style: AppText.headline(context),
                                  ),
                                ),
                                const SizedBox(width: Gap.s8),
                                _disputeChip(ref, d.status),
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
                                      label: ref.t('e_reject'),
                                      onPressed: _responding.contains(d.id)
                                          ? null
                                          : () => _respondDispute(d, false),
                                    ),
                                  ),
                                  const SizedBox(width: Gap.s12),
                                  Expanded(
                                    child: PrimaryButton(
                                      label: ref.t('e_accept'),
                                      loading: _responding.contains(d.id),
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
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSplitList(
    BuildContext context,
    List<Split> splits, {
    bool remind = false,
  }) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _listPadding,
        itemCount: splits.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.s12),
        itemBuilder: (context, i) {
          final s = splits[i];
          return Enter(
            index: i,
            child: AppCard(
              onTap: () => context.push('/split/${s.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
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
                              s.rideLabel ?? ref.t('e_ride_n', {'n': s.rideId}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.headline(context),
                            ),
                            const SizedBox(height: Gap.s4),
                            Text(
                              '${s.counterpartyName ?? ref.t('e_commuter')} · ₹${s.amount.toStringAsFixed(0)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Gap.s8),
                      _splitChip(ref, s.status),
                    ],
                  ),
                  if (remind && s.status == SplitStatus.unpaid)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextLink(
                        ref.t('m_whatsapp_remind'),
                        icon: Icons.chat_rounded,
                        onTap: () => _remind(s),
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
}

const _listPadding = EdgeInsets.fromLTRB(
  Gap.screen,
  Gap.s16,
  Gap.screen,
  Gap.s32,
);

Widget _splitChip(WidgetRef ref, SplitStatus s) => switch (s) {
  SplitStatus.unpaid => StatusChip(ref.t('unpaid'), color: M.streakOrange),
  SplitStatus.paidClaimed => StatusChip(
    ref.t('awaiting_driver'),
    color: M.info,
  ),
  SplitStatus.settled => StatusChip(ref.t('settled'), color: M.primaryInk),
  SplitStatus.disputed => StatusChip(ref.t('disputed'), color: M.danger),
};

Widget _disputeChip(WidgetRef ref, DisputeStatus s) => switch (s) {
  DisputeStatus.open => StatusChip(ref.t('e_open'), color: M.streakOrange),
  DisputeStatus.accepted => StatusChip(
    ref.t('e_accepted'),
    color: M.primaryInk,
  ),
  DisputeStatus.rejected => StatusChip(ref.t('e_rejected'), color: M.secondary),
  DisputeStatus.escalated => StatusChip(ref.t('e_escalated'), color: M.danger),
};
