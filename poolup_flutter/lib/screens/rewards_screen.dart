import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Redeem ${reward.title}?'),
        content: Text('This will use ${reward.cost} PoolPoints.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _redeeming = true);
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final redemption =
          await ref.read(repoProvider).redeem(riderId, reward.id);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('${reward.icon} Voucher Unlocked!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(reward.title,
                  style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: PoolUpColors.primaryGreenSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  redemption.code,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    letterSpacing: 1,
                    color: PoolUpColors.primaryGreenDark,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Done'),
            ),
          ],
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
      appBar: AppBar(title: const Text('Rewards Store')),
      body: SafeArea(
        child: dashAsync.when(
          loading: () => const ListSkeleton(count: 4, itemHeight: 110),
          error: (_, __) => ErrorStateView(
            title: 'Couldn\'t load rewards',
            onRetry: () {
              ref.invalidate(dashboardProvider);
              ref.invalidate(rewardsProvider);
            },
          ),
          data: (dash) => rewardsAsync.when(
            loading: () => const ListSkeleton(count: 4, itemHeight: 110),
            error: (_, __) => ErrorStateView(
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
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          PoolUpColors.primaryGreen,
                          PoolUpColors.primaryGreenDark
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 36)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'AVAILABLE BALANCE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xCC0A0D14),
                                ),
                              ),
                              AnimatedIntCounter(
                                value: dash.rider.points,
                                suffix: ' PoolPoints',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(color: PoolUpColors.onLime),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, i) {
                      final r = items[i];
                      final canAfford = dash.rider.points >= r.cost;
                      final needed = r.cost - dash.rider.points;
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.icon,
                                  style: const TextStyle(fontSize: 30)),
                              const SizedBox(height: 8),
                              Text(
                                r.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                r.partner,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PoolUpColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '🪙 ${r.cost}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: PoolUpColors.primaryGreenDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 38,
                                child: ElevatedButton(
                                  onPressed: (canAfford && !_redeeming)
                                      ? () => _redeem(r, dash.rider.points)
                                      : null,
                                  child: Text(
                                    canAfford
                                        ? 'Redeem'
                                        : 'Need $needed more',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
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
