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

const _ink = Color(0xFF0F172A);
const _body = Color(0xFF334155);
const _muted = Color(0xFF64748B);
const _hairline = Color(0xFFE2E8F0);
const _sky = Color(0xFF0EA5E9);
const _red = Color(0xFFEF4444);

const _cardShadow = [
  BoxShadow(color: Color(0x0F0F172A), blurRadius: 24, offset: Offset(0, 8)),
];

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _hairline),
      boxShadow: _cardShadow,
    );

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
          data: (dash) {
            final sections = <Widget>[
              _buildHeader(context, dash),
              _buildStreakCard(context, dash),
              _buildTodayRideCard(context, dash),
              if (dash.crew != null) const VoiceReminderCard(),
              if (dash.nudges.isNotEmpty)
                _buildNudgesCarousel(context, dash.nudges),
              _buildImpactRow(context, dash.rider),
              _buildCityImpactCard(context),
              _buildQuestsSection(context, dash.weekQuests),
            ];
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(dashboardProvider),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  for (var i = 0; i < sections.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: i == sections.length - 1 ? 0 : 20),
                      child: _Entrance(index: i, child: sections[i]),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Dashboard dash) {
    final firstName = dash.rider.name.split(' ').first;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PoolUpColors.primaryGreen, _sky],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
              color: Color(0x2916A34A), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_greeting()}, $firstName',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _HeroChip(icon: Icons.workspace_premium_rounded, label: dash.tier),
              if (dash.rider.orgVerified)
                const _HeroChip(icon: Icons.verified_rounded, label: 'CMRTC'),
            ],
          ),
          const SizedBox(height: 20),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => context.go('/rewards'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'POINTS BALANCE',
                          style: TextStyle(
                            color: Color(0xD9FFFFFF),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: AnimatedIntCounter(
                            value: dash.rider.points,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Rewards',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded,
                          color: Colors.white, size: 20),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, Dashboard dash) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIndex = DateTime.now().weekday - 1;
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [PoolUpColors.streakOrange, _red],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: PoolUpColors.streakOrangeSoft,
                        shape: BoxShape.circle,
                      ),
                      child: PulsingFlame(
                          size: 28, active: dash.rider.currentStreak > 0),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              ShaderMask(
                                shaderCallback: (r) => const LinearGradient(
                                  colors: [PoolUpColors.streakOrange, _red],
                                ).createShader(r),
                                child: AnimatedIntCounter(
                                  value: dash.rider.currentStreak,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'day streak',
                                style: TextStyle(
                                  color: _body,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Personal streak',
                            style: TextStyle(color: _muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _CaptionChip(
                      icon: Icons.groups_rounded,
                      label: 'Crew ${dash.crew?.streak ?? 0}d',
                    ),
                    _CaptionChip(
                      icon: Icons.emoji_events_rounded,
                      label: 'Best ${dash.rider.bestStreak}d',
                    ),
                    _CaptionChip(
                      icon: Icons.ac_unit_rounded,
                      label: '${dash.rider.streakFreezes} freezes',
                      color: _sky,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final filled = i < dash.weekDaysRidden.length
                        ? dash.weekDaysRidden[i]
                        : false;
                    final isToday = i == todayIndex;
                    return Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: filled
                                ? const LinearGradient(
                                    colors: [PoolUpColors.streakOrange, _red],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: filled ? null : const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                            border: isToday
                                ? Border.all(
                                    color: filled
                                        ? const Color(0xFFFDBA74)
                                        : PoolUpColors.streakOrange,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: filled
                              ? const Icon(Icons.local_fire_department_rounded,
                                  size: 18, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dayLabels[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w500,
                            color: isToday ? _ink : _muted,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayRideCard(BuildContext context, Dashboard dash) {
    final crew = dash.crew;
    final ride = dash.todayRide;

    if (crew == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _TintedIcon(
                icon: Icons.group_add_rounded, color: PoolUpColors.primaryGreen),
            const SizedBox(height: 14),
            const Text(
              'No crew yet',
              style: TextStyle(
                  color: _ink, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Find verified commuters on your Hyderabad route and start your streak.',
              style: TextStyle(color: _body, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 20),
            _PrimaryButton(
              label: 'Find your crew',
              icon: Icons.search_rounded,
              onPressed: () => context.push('/plan/new'),
            ),
          ],
        ),
      );
    }

    final notConfirmed = dash.myMemberStatus == MemberStatus.pending;
    final statusLabel = ride == null
        ? 'No ride scheduled'
        : ride.status == RideStatus.completed
            ? 'Completed'
            : ride.status == RideStatus.inProgress
                ? 'In progress'
                : 'Ready at 8:30 AM';
    final statusColor = ride == null
        ? _muted
        : ride.status == RideStatus.inProgress
            ? _sky
            : PoolUpColors.primaryGreen;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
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
                    color: _muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            color: statusColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          statusLabel,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            crew.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: _ink, fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Icon(Icons.schedule_rounded, size: 14, color: _muted),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Pickup 8:30 AM · Kompally → CMR Technical Campus',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const AnimatedRouteLine(
              pickup: 'Kompally',
              drop: 'CMR Technical Campus',
              isBike: true,
            ),
          ),
          const SizedBox(height: 20),
          if (notConfirmed)
            _PrimaryButton(
              label: _confirming ? 'Confirming...' : 'I\'m in for tomorrow',
              icon: Icons.check_circle_rounded,
              onPressed:
                  _confirming ? null : () => _confirmTomorrow(dash.rider.id),
            )
          else ...[
            _PrimaryButton(
              label: 'Open ride',
              icon: Icons.navigation_rounded,
              onPressed: () => context.go('/ride/${ride?.id ?? 0}'),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (!notConfirmed)
                _SecondaryAction(
                  icon: Icons.person_search_rounded,
                  label: 'Find crew',
                  onPressed: () => context.push('/plan/new'),
                ),
              _SecondaryAction(
                icon: Icons.groups_outlined,
                label: 'View crew',
                onPressed: () => context.push('/crew/${crew.id}'),
              ),
              _SecondaryAction(
                icon: Icons.receipt_long_outlined,
                label: 'Payments',
                onPressed: () => context.push('/payments'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNudgesCarousel(BuildContext context, List<Nudge> nudges) {
    const tints = [PoolUpColors.primaryGreen, _sky, PoolUpColors.streakOrange];
    const icons = [
      Icons.tips_and_updates_rounded,
      Icons.notifications_active_rounded,
      Icons.bolt_rounded,
    ];
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: nudges.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final n = nudges[index];
          final tint = tints[index % tints.length];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: n.action != null ? () => context.go(n.action!) : null,
              child: Container(
                width: 272,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _hairline),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TintedIcon(icon: icons[index % icons.length], color: tint),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _muted, fontSize: 12, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImpactRow(BuildContext context, Rider rider) {
    const numStyle =
        TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w800);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Your PoolUp impact'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ImpactTile(
                icon: Icons.savings_rounded,
                color: PoolUpColors.primaryGreen,
                label: 'Saved',
                child: AnimatedDoubleCounter(
                  value: rider.moneySaved,
                  prefix: '₹',
                  style: numStyle,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ImpactTile(
                icon: Icons.eco_rounded,
                color: const Color(0xFF14B8A6),
                label: 'kg CO₂',
                child: AnimatedDoubleCounter(
                  value: rider.co2SavedKg,
                  decimals: 1,
                  style: numStyle,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ImpactTile(
                icon: Icons.route_rounded,
                color: _sky,
                label: 'km pooled',
                child: AnimatedDoubleCounter(
                  value: rider.kmPooled,
                  style: numStyle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCityImpactCard(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/impact'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _hairline),
            boxShadow: _cardShadow,
          ),
          child: const Row(
            children: [
              _TintedIcon(icon: Icons.location_city_rounded, color: _sky),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hyderabad impact',
                      style: TextStyle(
                          color: _ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'What every PoolUp rider saved together',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestsSection(
      BuildContext context, List<QuestProgress> quests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Weekly quests'),
        const SizedBox(height: 12),
        ...quests.map((qp) {
          final pct = (qp.progress / qp.quest.target).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          qp.quest.title,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: pct.toDouble()),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, __) => ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: v,
                              minHeight: 8,
                              backgroundColor: const Color(0xFFF1F5F9),
                              color: PoolUpColors.primaryGreen,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${qp.progress}/${qp.quest.target}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _Entrance extends StatelessWidget {
  final int index;
  final Widget child;

  const _Entrance({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) {
        // Stagger: each section starts later within its own duration.
        final delay = (index * 70) / (420 + index * 70);
        final v = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: c),
        );
      },
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
          color: _ink, fontSize: 16, fontWeight: FontWeight.w700),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _CaptionChip({
    required this.icon,
    required this.label,
    this.color = _muted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
                color: _body, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TintedIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _TintedIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const _PrimaryButton(
      {required this.label, required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label, overflow: TextOverflow.ellipsis),
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _SecondaryAction(
      {required this.icon, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: PoolUpColors.primaryGreenDark,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ImpactTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final Widget child;

  const _ImpactTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: child,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: _muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
