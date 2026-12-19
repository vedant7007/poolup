import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/glyphs.dart';
import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  bool _redeeming = false;

  Future<void> _redeem(Reward reward, int balance) async {
    if (balance < reward.cost) return;
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s24,
            Gap.screen,
            Gap.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GlyphBadge(reward.icon, size: 48),
                  const SizedBox(width: Gap.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reward.title, style: AppText.title(ctx)),
                        Text(reward.partner, style: AppText.caption(ctx)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${reward.cost}',
                    style: AppText.display(ctx).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  Text(
                    'PoolPoints',
                    style: AppText.label(ctx).copyWith(color: M.secondary),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s4),
              Text(
                '${balance - reward.cost} left after redeeming.',
                style: AppText.caption(ctx),
              ),
              const SizedBox(height: Gap.s24),
              PrimaryButton(
                label: 'Redeem',
                icon: Icons.redeem_rounded,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
              const SizedBox(height: Gap.s8),
              SecondaryButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _redeeming = true);
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final redemption = await ref
          .read(repoProvider)
          .redeem(riderId, reward.id);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: Gap.s24),
          child: _Voucher(reward: reward, code: redemption.code),
        ),
      );
    } finally {
      if (mounted) setState(() => _redeeming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(dashboardProvider);
    final rewardsAsync = ref.watch(rewardsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Rewards')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: dashAsync.when(
          loading: () => const ListSkeleton(count: 4, itemHeight: 110),
          error: (_, _) => ErrorStateView(
            title: 'Couldn\'t load rewards',
            onRetry: () {
              ref.invalidate(dashboardProvider);
              ref.invalidate(rewardsProvider);
            },
          ),
          data: (dash) => rewardsAsync.when(
            loading: () => const ListSkeleton(count: 4, itemHeight: 110),
            error: (_, _) => ErrorStateView(
              title: 'Couldn\'t load rewards',
              onRetry: () => ref.invalidate(rewardsProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const EmptyStateView(
                  icon: '🎁',
                  title: 'No rewards yet',
                  subtitle: 'Your rewards journey starts with your first pool.',
                );
              }
              final balance = dash.rider.points;
              final next =
                  (items.where((r) => r.cost > balance).toList()
                        ..sort((a, b) => a.cost.compareTo(b.cost)))
                      .firstOrNull;
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  Gap.s8,
                  Gap.screen,
                  Gap.s32,
                ),
                children: [
                  Enter(
                    child: AppCard(
                      highlight: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PoolPoints balance',
                            style: AppText.label(
                              context,
                            ).copyWith(color: M.secondary),
                          ),
                          const SizedBox(height: Gap.s8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: AnimatedIntCounter(
                              value: balance,
                              style: AppText.heroNumber(
                                size: 48,
                                color: M.ink,
                              ),
                            ),
                          ),
                          const SizedBox(height: Gap.s16),
                          Text(
                            next == null
                                ? 'Every reward is unlocked'
                                : '${next.cost - balance} more to ${next.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption(context),
                          ),
                          const SizedBox(height: Gap.s8),
                          ProgressBar(
                            value: next == null ? 1 : balance / next.cost,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Gap.s24),
                  const SectionHeader('Store'),
                  const SizedBox(height: Gap.s4),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: Gap.s12,
                          mainAxisSpacing: Gap.s12,
                          mainAxisExtent: 224,
                        ),
                    itemBuilder: (context, i) {
                      final r = items[i];
                      final canAfford = balance >= r.cost;
                      return Enter(
                        index: i + 1,
                        child: _RewardCard(
                          reward: r,
                          canAfford: canAfford,
                          needed: r.cost - balance,
                          onRedeem: (canAfford && !_redeeming)
                              ? () => _redeem(r, balance)
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.reward,
    required this.canAfford,
    required this.needed,
    required this.onRedeem,
  });

  final Reward reward;
  final bool canAfford;
  final int needed;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    final enabled = onRedeem != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlyphBadge(reward.icon, size: 40, dimmed: !canAfford),
          const SizedBox(height: Gap.s12),
          Text(
            reward.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(context).copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            reward.partner,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(context),
          ),
          const Spacer(),
          Text(
            '${reward.cost} pts',
            style: AppText.label(context).copyWith(
              color: canAfford ? M.primaryInk : M.muted,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: Gap.s8),
          PressScale(
            onTap: onRedeem,
            child: Container(
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: enabled ? M.primary : M.raised,
                borderRadius: BorderRadius.circular(Gap.s12),
              ),
              child: Text(
                canAfford ? 'Redeem' : 'Need $needed more',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(context).copyWith(
                  color: enabled ? M.onPrimary : M.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Voucher shown after a successful redemption.
class _Voucher extends StatelessWidget {
  const _Voucher({required this.reward, required this.code});
  final Reward reward;
  final String code;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(Gap.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlyphBadge(reward.icon, size: 56),
          const SizedBox(height: Gap.s16),
          Text('Voucher unlocked', style: AppText.title(context)),
          const SizedBox(height: Gap.s4),
          Text(
            reward.title,
            textAlign: TextAlign.center,
            style: AppText.body(context).copyWith(color: M.secondary),
          ),
          const SizedBox(height: Gap.s24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.s16,
              vertical: Gap.s16,
            ),
            decoration: BoxDecoration(
              color: M.raised,
              borderRadius: BorderRadius.circular(Gap.buttonRadius),
              border: Border.all(color: M.cardBorder),
            ),
            child: Column(
              children: [
                Text('Your code', style: AppText.caption(context)),
                const SizedBox(height: Gap.s4),
                SelectableText(
                  code,
                  textAlign: TextAlign.center,
                  style: AppText.title(context).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.s24),
          PrimaryButton(
            label: 'Done',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
