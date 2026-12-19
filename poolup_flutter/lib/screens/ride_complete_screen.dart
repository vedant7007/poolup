import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart' as m;
import '../theme/app_theme.dart';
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

    Future.delayed(const Duration(milliseconds: 800), () {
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

    return Scaffold(
      backgroundColor: PoolUpColors.background,
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
              children: [
                _FadeSlideIn(
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              PoolUpColors.primaryGreen,
                              PoolUpColors.primaryGreenDark,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x4016A34A),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'RIDE COMPLETED',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1.4,
                          color: PoolUpColors.primaryGreenDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Awesome pool!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _FadeSlideIn(
                  delayMs: 100,
                  child: _PremiumCard(
                    child: Column(
                      children: [
                        const _TintedIcon(
                          icon: Icons.stars_rounded,
                          color: PoolUpColors.primaryGreen,
                          size: 52,
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedIntCounter(
                            value: s.pointsEarned,
                            prefix: '+',
                            suffix: ' PoolPoints',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: PoolUpColors.primaryGreenDark,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Earned for this ride',
                          style: TextStyle(fontSize: 13, color: _muted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _FadeSlideIn(
                  delayMs: 200,
                  child: _PremiumCard(
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [_flameStart, _flameEnd],
                            ),
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedScale(
                                scale: _streakBumped ? 1.0 : 0.85,
                                alignment: Alignment.centerLeft,
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.elasticOut,
                                child: ShaderMask(
                                  shaderCallback: (r) => const LinearGradient(
                                    colors: [_flameStart, _flameEnd],
                                  ).createShader(r),
                                  child: Text(
                                    '$prevStreak → ${s.newStreak} days',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Personal & crew streak (${s.crewStreak} days)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _FadeSlideIn(
                  delayMs: 300,
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          icon: Icons.savings_rounded,
                          color: PoolUpColors.primaryGreen,
                          value: '₹${s.moneySaved.round()}',
                          label: 'Saved today',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.eco_rounded,
                          color: const Color(0xFF0EA5E9),
                          value: '${s.co2SavedKg.toStringAsFixed(1)} kg',
                          label: 'CO₂ avoided',
                        ),
                      ),
                    ],
                  ),
                ),
                if (s.newBadges.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _FadeSlideIn(
                    delayMs: 400,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'New badges',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final b in s.newBadges)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: PoolUpColors.streakOrangeSoft,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.emoji_events_rounded,
                                      size: 16,
                                      color: _flameStart,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      b.title,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF9A3412),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PoolUpColors.primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => s.split == null
                        ? context.go('/payments')
                        : context.go('/split/${s.split!.id}'),
                    child: Text(
                      s.split == null
                          ? 'View payments'
                          : 'Pay your share ₹${s.myShare.round()}',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: PoolUpColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => context.go('/home'),
                    child: const Text('Back to Home'),
                  ),
                ),
              ],
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              PoolUpColors.primaryGreen,
              PoolUpColors.streakOrange,
              Colors.amber,
            ],
          ),
        ],
      ),
    );
  }
}

const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _flameStart = Color(0xFFF97316);
const _flameEnd = Color(0xFFEF4444);

class _PremiumCard extends StatelessWidget {
  final Widget child;

  const _PremiumCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const _FadeSlideIn({required this.child, this.delayMs = 0});

  @override
  Widget build(BuildContext context) {
    final total = 450 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _TintedIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _TintedIcon({required this.icon, required this.color, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return _PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TintedIcon(icon: icon, color: color),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 13, color: _muted)),
        ],
      ),
    );
  }
}
