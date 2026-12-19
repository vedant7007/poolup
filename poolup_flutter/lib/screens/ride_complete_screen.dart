import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../models/models.dart' as m;
import '../widgets/motion_widgets.dart';

class RideCompleteScreen extends StatefulWidget {
  final int rideId;
  final m.RideSummary? summary;

  const RideCompleteScreen({super.key, required this.rideId, this.summary});

  @override
  State<RideCompleteScreen> createState() => _RideCompleteScreenState();
}

class _RideCompleteScreenState extends State<RideCompleteScreen> {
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
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
              children: [
                Enter(
                  child: Column(
                    children: [
                      Text(
                        'RIDE COMPLETED',
                        style: overline(color: M.limeInk),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Awesome pool!',
                        textAlign: TextAlign.center,
                        style: heading(28),
                      ),
                      const SizedBox(height: 24),
                      _SpinCoin(points: s.pointsEarned),
                      const SizedBox(height: 14),
                      Text('POOLPOINTS EARNED', style: overline()),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Enter(
                  index: 1,
                  child: HairCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STREAK',
                          style: overline(color: M.streakOrange),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _StreakCard(
                                value: prevStreak,
                                active: false,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: M.textMuted,
                              ),
                            ),
                            Expanded(
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(end: _streakBumped ? 0 : 1),
                                duration: still
                                    ? Duration.zero
                                    : const Duration(milliseconds: 650),
                                curve: Curves.easeOutBack,
                                builder: (_, t, c) => Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.001)
                                    ..rotateX(t * math.pi / 2),
                                  child: c,
                                ),
                                child: _StreakCard(
                                  value: s.newStreak,
                                  active: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Personal & crew streak (${s.crewStreak} days)',
                          style: heading(13, color: M.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Enter(
                  index: 2,
                  child: HairCard(
                    glow: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('RECEIPT', style: overline()),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _Stat(
                                value: '₹${s.moneySaved.round()}',
                                label: 'Saved today',
                                color: M.limeInk,
                              ),
                            ),
                            Container(width: 1, height: 56, color: M.border),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _Stat(
                                value: s.co2SavedKg.toStringAsFixed(1),
                                unit: 'kg',
                                label: 'CO₂ avoided',
                                color: M.info,
                              ),
                            ),
                          ],
                        ),
                        if (s.newBadges.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Container(height: 1, color: M.border),
                          const SizedBox(height: 14),
                          Text('NEW BADGES', style: overline()),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final b in s.newBadges)
                                SignalChip(b.title, color: M.streakOrange),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                LimeButton(
                  label: s.split == null
                      ? 'View payments'
                      : 'Pay your share ₹${s.myShare.round()}',
                  onPressed: () => s.split == null
                      ? context.go('/payments')
                      : context.go('/split/${s.split!.id}'),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: M.textMuted),
                    onPressed: () => context.go('/home'),
                    child: const Text('Back to Home'),
                  ),
                ),
              ],
            ),
          ),
          RepaintBoundary(
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [M.primaryGreen, M.streakOrange, M.danger],
            ),
          ),
        ],
      ),
    );
  }
}

/// 120px lime→orange coin: scale burst + two rotateY turns, then settles.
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
    duration: const Duration(milliseconds: 1800),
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
      width: 120,
      height: 120,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [M.primaryGreen, M.streakOrange],
        ),
        border: Border.all(color: M.textPrimary.withAlpha(60), width: 3),
        boxShadow: [
          BoxShadow(color: M.primaryGreen.withAlpha(90), blurRadius: 32),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            '+${widget.points}',
            style: displayStyle(38, color: M.onLime),
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final scale = Tween<double>(begin: 0.3, end: 1).transform(
          const Interval(0, 0.55, curve: Curves.elasticOut).transform(_c.value),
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

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.value, required this.active});
  final int value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? M.raised : M.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? M.streakOrange.withAlpha(140) : M.border,
        ),
        boxShadow: active
            ? [BoxShadow(color: M.streakOrange.withAlpha(60), blurRadius: 24)]
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: displayStyle(
                  active ? 64 : 40,
                  color: active ? M.streakOrange : M.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Text('DAYS', style: overline()),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              text: value,
              style: displayStyle(34, color: color),
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: heading(16, color: color),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label.toUpperCase(), style: overline()),
      ],
    );
  }
}
