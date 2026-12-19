import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../models/models.dart' as m;
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';

class RideCompleteScreen extends ConsumerStatefulWidget {
  final int rideId;
  final m.RideSummary? summary;

  const RideCompleteScreen({super.key, required this.rideId, this.summary});

  @override
  ConsumerState<RideCompleteScreen> createState() => _RideCompleteScreenState();
}

class _RideCompleteScreenState extends ConsumerState<RideCompleteScreen> {
  late final ConfettiController _confetti;
  bool _streakBumped = false;

  m.RideSummary get _data =>
      widget.summary ??
      m.RideSummary(
        ride: m.Ride(
          id: widget.rideId,
          crewId: 1,
          date: DateTime.now(),
          status: m.RideStatus.completed,
          pin: '4829',
          distanceKm: 18.6,
          tollCost: 0,
          detourKm: 0.5,
          petrolPrice: 115.69,
          totalCost: 96,
          perHead: 48,
        ),
        myShare: 48,
        pointsEarned: 15,
        newStreak: 7,
        crewStreak: 7,
        moneySaved: 102,
        co2SavedKg: 3.5,
        newBadges: const [
          m.Badge(
            code: 'STREAK_7',
            title: '7 Day Warrior',
            description: 'Pooled 7 working days in a row without breaking.',
            icon: '🏆',
          ),
        ],
      );

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3))
      ..play();

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _streakBumped = true);
    });

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && _data.newBadges.isNotEmpty) {
        showDialog(
          context: context,
          builder: (_) => BadgeUnlockDialog(badge: _data.newBadges.first),
        );
      }
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _data;
    final prevStreak = (s.newStreak - 1).clamp(0, 999);
    final still = reduceMotion(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          Gap.screen,
          Gap.s8,
          Gap.screen,
          Gap.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: s.split == null
                  ? ref.t('view_payments')
                  : ref.t('pay_your_share', {'amount': s.myShare.round()}),
              onPressed: () => s.split == null
                  ? context.go('/payments')
                  : context.go('/split/${s.split!.id}'),
            ),
            const SizedBox(height: Gap.s4),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: M.secondary),
              onPressed: () => context.go('/home'),
              child: Text(ref.t('b_back_home')),
            ),
          ],
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s32,
                Gap.screen,
                Gap.s32,
              ),
              children: [
                Enter(
                  child: Column(
                    children: [
                      StatusChip(
                        ref.t('b_ride_completed'),
                        icon: Icons.check_circle_rounded,
                      ),
                      const SizedBox(height: Gap.s12),
                      Text(
                        ref.t('b_great_pool'),
                        textAlign: TextAlign.center,
                        style: AppText.display(context),
                      ),
                      const SizedBox(height: Gap.s24),
                      _SpinCoin(points: s.pointsEarned),
                      const SizedBox(height: Gap.s12),
                      Text(
                        ref.t('b_points_earned'),
                        style: AppText.label(context).copyWith(
                          color: M.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Gap.s32),
                Enter(
                  index: 1,
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref.t('b_streak'),
                          style: AppText.headline(context),
                        ),
                        const SizedBox(height: Gap.s12),
                        Row(
                          children: [
                            Expanded(
                              child: _StreakCard(
                                value: prevStreak,
                                active: false,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Gap.s8,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: M.muted,
                              ),
                            ),
                            Expanded(
                              child: AnimatedOpacity(
                                opacity: _streakBumped || still ? 1 : 0,
                                duration: still ? Duration.zero : Motion.slow,
                                curve: Motion.curve,
                                child: AnimatedScale(
                                  scale: _streakBumped || still ? 1 : 0.96,
                                  duration: still ? Duration.zero : Motion.slow,
                                  curve: Motion.curve,
                                  child: _StreakCard(
                                    value: s.newStreak,
                                    active: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Gap.s12),
                        Text(
                          ref.t('b_personal_crew_streak', {'n': s.crewStreak}),
                          style: AppText.caption(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Gap.s12),
                Enter(
                  index: 2,
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref.t('f_todays_impact'),
                          style: AppText.headline(context),
                        ),
                        const SizedBox(height: Gap.s12),
                        Row(
                          children: [
                            Expanded(
                              child: _Stat(
                                value: '₹${s.moneySaved.round()}',
                                label: ref.t('saved_today'),
                                color: M.primaryInk,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 48,
                              color: M.cardBorder,
                            ),
                            const SizedBox(width: Gap.s16),
                            Expanded(
                              child: _Stat(
                                value: s.co2SavedKg.toStringAsFixed(1),
                                unit: ref.t('kg'),
                                label: ref.t('co2_avoided'),
                                color: M.info,
                              ),
                            ),
                          ],
                        ),
                        if (s.newBadges.isNotEmpty) ...[
                          const SizedBox(height: Gap.s16),
                          Divider(height: 1, color: M.cardBorder),
                          const SizedBox(height: Gap.s16),
                          Text(
                            ref.t('b_new_badges'),
                            style: AppText.label(context),
                          ),
                          const SizedBox(height: Gap.s8),
                          Wrap(
                            spacing: Gap.s8,
                            runSpacing: Gap.s8,
                            children: [
                              for (final b in s.newBadges)
                                StatusChip(
                                  b.title,
                                  color: M.streakOrange,
                                  icon: Icons.emoji_events_rounded,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (s.split != null) ...[
                  const SizedBox(height: Gap.s12),
                  Enter(
                    index: 3,
                    child: TicketStub(
                      share: s.myShare,
                      payee: s.split!.counterpartyName ?? 'your driver',
                      from: 'Kompally',
                      to: 'CMRTC',
                      people: s.split!.participantCount ?? 2,
                      upiLink: s.split!.upiLink,
                      dateLabel: s.split!.rideLabel,
                      state: s.split!.status == m.SplitStatus.settled
                          ? TicketState.settled
                          : TicketState.unpaid,
                      rows: [
                        (
                          ref.t('distance'),
                          '${s.ride.distanceKm.toStringAsFixed(1)} ${ref.t('km')}',
                        ),
                        (
                          ref.t('petrol_rate'),
                          ref.t('b_per_l', {'n': s.ride.petrolPrice.toStringAsFixed(2)}),
                        ),
                        (ref.t('toll'), '₹${s.ride.tollCost.toStringAsFixed(0)}'),
                        (
                          ref.t('total_ride_cost'),
                          '₹${s.ride.totalCost.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          RepaintBoundary(
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [M.primary, M.streakFill, M.info],
            ),
          ),
        ],
      ),
    );
  }
}

/// 104px coin: grows in and turns twice, then settles.
class _SpinCoin extends StatefulWidget {
  const _SpinCoin({required this.points});
  final int points;

  @override
  State<_SpinCoin> createState() => _SpinCoinState();
}

class _SpinCoinState extends State<_SpinCoin>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.value = 1;
    } else if (_c.value == 0 && !_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: 104,
      height: 104,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: M.primary,
        boxShadow: M.cardShadow,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(Gap.s16),
          child: Text(
            '+${widget.points}',
            style: AppText.heroNumber(size: 36, color: M.onPrimary),
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final scale = Tween<double>(begin: 0.6, end: 1).transform(
          const Interval(
            0,
            0.4,
            curve: Curves.easeOutCubic,
          ).transform(_c.value),
        );
        final angle = 4 * math.pi * Curves.easeOutCubic.transform(_c.value);
        // Mirror the face while its back is showing so "+N" never reads reversed.
        final back = math.cos(angle) < 0;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..scaleByDouble(scale, scale, 1, 1)
            ..rotateY(angle),
          child: Transform.flip(flipX: back, child: child),
        );
      },
      child: face,
    );
  }
}

class _StreakCard extends ConsumerWidget {
  const _StreakCard({required this.value, required this.active});
  final int value;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 104,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? M.streakOrangeSoft : M.raised,
        borderRadius: BorderRadius.circular(Gap.s16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.s12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: active
                    ? AppText.heroNumber(size: 48, color: M.streakOrange)
                    : AppText.display(context).copyWith(color: M.muted),
              ),
              const SizedBox(height: Gap.s4),
              Text(ref.t('b_days'), style: AppText.caption(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.color,
    this.unit,
  });
  final String value;
  final String label;
  final Color color;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final title = AppText.title(context).copyWith(color: color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              text: value,
              style: title,
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: AppText.label(context).copyWith(color: color),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.s4),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption(context),
        ),
      ],
    );
  }
}
