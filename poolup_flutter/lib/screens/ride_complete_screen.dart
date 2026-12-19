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
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: PoolUpColors.primaryGreenSoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'RIDE COMPLETED',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 1,
                        color: PoolUpColors.primaryGreenDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Awesome pool!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 22),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 36)),
                        const SizedBox(height: 6),
                        AnimatedIntCounter(
                          value: s.pointsEarned,
                          prefix: '+',
                          suffix: ' PoolPoints',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(color: PoolUpColors.primaryGreenDark),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF7ED), Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: PoolUpColors.streakOrange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      const PulsingFlame(size: 46),
                      const SizedBox(height: 8),
                      AnimatedScale(
                        scale: _streakBumped ? 1.08 : 0.92,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.elasticOut,
                        child: Text(
                          '$prevStreak → ${s.newStreak}',
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(color: PoolUpColors.streakOrange),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Personal & Crew Streak (${s.crewStreak} days)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              'You saved ₹${s.moneySaved.round()} today',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: PoolUpColors.primaryGreenDark,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${s.co2SavedKg.toStringAsFixed(1)} kg CO₂ avoided',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => s.split == null
                      ? context.go('/payments')
                      : context.go('/split/${s.split!.id}'),
                  child: Text(
                    s.split == null
                        ? 'View payments'
                        : 'Pay your share ₹${s.myShare.round()}',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Back to Home'),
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
