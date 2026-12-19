import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../features/voice/voice_reminder_card.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _confirming = false;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _confirmTomorrow(int riderId) async {
    setState(() => _confirming = true);
    try {
      await ref.read(repoProvider).confirmTomorrow(riderId, true, 'app');
      ref.invalidate(dashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Confirmed for tomorrow\'s pool!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorText(e, 'Could not confirm. Please try again.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(dashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: dashAsync.when(
          loading: () => const DashboardSkeleton(),
          error: (_, __) => ErrorStateView(
            title: 'Couldn\'t load your dashboard',
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (dash) => RefreshIndicator(
            onRefresh: () async => ref.invalidate(dashboardProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _buildHeader(context, dash),
                const SizedBox(height: 16),
                _buildStreakCard(context, dash),
                const SizedBox(height: 16),
                _buildTodayRideCard(context, dash),
                const SizedBox(height: 16),
                if (dash.crew != null) ...[
                  const VoiceReminderCard(),
                  const SizedBox(height: 16),
                ],
                if (dash.nudges.isNotEmpty) ...[
                  _buildNudgesCarousel(context, dash.nudges),
                  const SizedBox(height: 16),
                ],
                _buildImpactRow(context, dash.rider),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: const Text('🌆', style: TextStyle(fontSize: 26)),
                    title: const Text('Hyderabad impact'),
                    subtitle: const Text('What every PoolUp rider saved together'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/impact'),
                  ),
                ),
                const SizedBox(height: 20),
                _buildQuestsSection(context, dash.weekQuests),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Dashboard dash) {
    final firstName = dash.rider.name.split(' ').first;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_greeting()}, $firstName 👋',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: PoolUpColors.streakOrangeSoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      dash.tier,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PoolUpColors.streakOrange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (dash.rider.orgVerified)
                    const Text(
                      '✓ CMRTC',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PoolUpColors.primaryGreenDark,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.go('/rewards'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PoolUpColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                AnimatedIntCounter(
                  value: dash.rider.points,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStreakCard(BuildContext context, Dashboard dash) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF7ED), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: PoolUpColors.streakOrange.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PulsingFlame(size: 38, active: dash.rider.currentStreak > 0),
              const SizedBox(width: 10),
              AnimatedIntCounter(
                value: dash.rider.currentStreak,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: PoolUpColors.streakOrange,
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal streak',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Crew: ${dash.crew?.streak ?? 0}d · Best: ${dash.rider.bestStreak}d',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PoolUpColors.border),
                ),
                child: Text(
                  '❄️ ${dash.rider.streakFreezes}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final filled = i < dash.weekDaysRidden.length
                  ? dash.weekDaysRidden[i]
                  : false;
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: filled
                          ? PoolUpColors.streakOrange
                          : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: filled
                            ? PoolUpColors.streakOrange
                            : PoolUpColors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: filled
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: Colors.white)
                        : Text(
                            dayLabels[i],
                            style: const TextStyle(
                              fontSize: 12,
                              color: PoolUpColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dayLabels[i],
                    style: const TextStyle(
                      fontSize: 11,
                      color: PoolUpColors.textSecondary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayRideCard(BuildContext context, Dashboard dash) {
    final crew = dash.crew;
    final ride = dash.todayRide;

    if (crew == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No crew yet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Find verified commuters on your Hyderabad route and start your streak.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.push('/plan/new'),
                child: const Text('Find your crew'),
              ),
            ],
          ),
        ),
      );
    }

    final notConfirmed = dash.myMemberStatus == MemberStatus.pending;
    final statusLabel = ride == null
        ? 'No ride scheduled'
        : ride.status == RideStatus.completed
            ? 'Completed ✓'
            : ride.status == RideStatus.inProgress
                ? 'In progress'
                : 'Ready at 8:30 AM';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'TODAY\'S RIDE',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: PoolUpColors.primaryGreenDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: PoolUpColors.primaryGreenSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    statusLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PoolUpColors.primaryGreenDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              crew.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Pickup: Kompally · Drop: CMR Technical Campus · 8:30 AM',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            const AnimatedRouteLine(
              pickup: 'Kompally',
              drop: 'CMR Technical Campus',
              isBike: true,
            ),
            const SizedBox(height: 16),
            if (notConfirmed)
              ElevatedButton(
                onPressed: _confirming
                    ? null
                    : () => _confirmTomorrow(dash.rider.id),
                child: Text(_confirming
                    ? 'Confirming...'
                    : 'I\'m in for tomorrow'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          context.go('/ride/${ride?.id ?? 0}'),
                      child: const Text('Open ride'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.push('/plan/new'),
                      child: const Text('Find your crew'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => context.push('/crew/${crew.id}'),
                    icon: const Icon(Icons.groups_outlined, size: 18),
                    label: const Text('View crew', overflow: TextOverflow.ellipsis),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => context.push('/payments'),
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('Payments', overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNudgesCarousel(BuildContext context, List<Nudge> nudges) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: nudges.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final n = nudges[index];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: n.action != null ? () => context.go(n.action!) : null,
            child: Container(
              width: 280,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PoolUpColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    n.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImpactRow(BuildContext context, Rider rider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your PoolUp Impact',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ImpactTile(
                label: '₹ Saved',
                child: AnimatedDoubleCounter(
                  value: rider.moneySaved,
                  prefix: '₹',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: PoolUpColors.primaryGreenDark,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ImpactTile(
                label: 'kg CO₂',
                child: AnimatedDoubleCounter(
                  value: rider.co2SavedKg,
                  decimals: 1,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: PoolUpColors.primaryGreenDark,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ImpactTile(
                label: 'km Pooled',
                child: AnimatedDoubleCounter(
                  value: rider.kmPooled,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: PoolUpColors.textPrimary,
                      ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestsSection(
      BuildContext context, List<QuestProgress> quests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weekly Quests',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        ...quests.map((qp) {
          final pct = (qp.progress / qp.quest.target).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            qp.quest.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: PoolUpColors.primaryGreenSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '+${qp.quest.rewardPoints} pts',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: PoolUpColors.primaryGreenDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 8,
                              backgroundColor: PoolUpColors.background,
                              color: PoolUpColors.primaryGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${qp.progress}/${qp.quest.target}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: PoolUpColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ImpactTile extends StatelessWidget {
  final String label;
  final Widget child;

  const _ImpactTile({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PoolUpColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: PoolUpColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
