import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design/glyphs.dart';
import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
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
      backgroundColor: M.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GlyphBadge(reward.icon, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('REDEEM', style: overline()),
                        const SizedBox(height: 4),
                        Text(reward.title, style: heading(20)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${reward.cost}', style: displayStyle(32, color: M.primaryGreen)),
                  const SizedBox(width: 8),
                  Text('POOLPOINTS', style: overline()),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${balance - reward.cost} left after redeeming.',
                style: heading(13, color: M.textMuted),
              ),
              const SizedBox(height: 20),
              LimeButton(
                label: 'Redeem',
                icon: Icons.redeem_rounded,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text('Cancel', style: heading(14, color: M.textMuted)),
                ),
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
      final redemption = await ref.read(repoProvider).redeem(riderId, reward.id);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      showDialog(
        context: context,
        barrierColor: const Color(0xCC0A0D14),
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Rewards', style: heading(20)),
      ),
      body: SafeArea(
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
              final next = (items.where((r) => r.cost > balance).toList()
                    ..sort((a, b) => a.cost.compareTo(b.cost)))
                  .firstOrNull;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  Enter(
                    child: HairCard(
                      glow: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('POOLPOINTS', style: overline()),
                          const SizedBox(height: 12),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: AnimatedIntCounter(
                              value: balance,
                              style: displayStyle(56, color: M.primaryGreen),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            next == null
                                ? 'Every reward is unlocked'
                                : '${next.cost - balance} to ${next.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: heading(13, color: M.textMuted),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: next == null ? 1 : balance / next.cost,
                              minHeight: 6,
                              backgroundColor: M.border,
                              color: M.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('STORE', style: overline()),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 216,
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
    return HairCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlyphBadge(reward.icon, dimmed: !canAfford),
          const SizedBox(height: 10),
          Text(
            reward.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: heading(15),
          ),
          const SizedBox(height: 2),
          Text(
            reward.partner.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: overline(),
          ),
          const Spacer(),
          Text(
            '${reward.cost}',
            style: displayStyle(
              20,
              color: canAfford ? M.primaryGreen : M.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          PressScale(
            onTap: onRedeem,
            child: Container(
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: onRedeem != null ? M.primaryGreen : M.raised,
                borderRadius: BorderRadius.circular(12),
                border: onRedeem != null ? null : Border.all(color: M.border),
              ),
              child: Text(
                canAfford ? 'Redeem' : 'Need $needed more',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: heading(
                  13,
                  color: onRedeem != null ? M.onLime : M.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ticket-style voucher: perforated divider with notches cut in the page colour.
class _Voucher extends StatelessWidget {
  const _Voucher({required this.reward, required this.code});
  final Reward reward;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: M.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: M.primaryGreen),
        boxShadow: M.limeGlow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Row(
              children: [
                GlyphBadge(reward.icon, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('VOUCHER UNLOCKED', style: overline(color: M.primaryGreen)),
                      const SizedBox(height: 4),
                      Text(reward.title, style: heading(18)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 24,
            width: double.infinity,
            child: CustomPaint(painter: _PerforationPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              children: [
                Text('YOUR CODE', style: overline()),
                const SizedBox(height: 8),
                SelectableText(
                  code,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: M.primaryGreen,
                  ),
                ),
                const SizedBox(height: 18),
                LimeButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final bg = Paint()..color = M.background;
    final rim = Paint()
      ..color = M.primaryGreen
      ..style = PaintingStyle.stroke;
    for (final x in [0.0, size.width]) {
      canvas.drawCircle(Offset(x, y), 12, bg);
      canvas.drawCircle(Offset(x, y), 12, rim);
    }
    final dash = Paint()
      ..color = M.border
      ..strokeWidth = 1.5;
    for (var x = 20.0; x < size.width - 20; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(x + 5, y), dash);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => false;
}
