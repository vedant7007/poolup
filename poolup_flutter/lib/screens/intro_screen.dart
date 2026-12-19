import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _showSplash = true;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _showSplash ? _buildSplash(context) : _buildOnboarding(context),
      ),
    );
  }

  Widget _buildSplash(BuildContext context) {
    return Container(
      key: const ValueKey('splash'),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PoolUpColors.primaryGreen, PoolUpColors.primaryGreenDark],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: PoolUpColors.raised,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text('🚗🔥', style: TextStyle(fontSize: 38)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'PoolUp',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: PoolUpColors.onLime,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pool daily. Keep the streak.',
            style: TextStyle(color: Color(0xCC0A0D14), fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboarding(BuildContext context) {
    final slides = [
      _IntroSlide(
        title: 'Pool daily. Save ₹3,000/month.',
        subtitle:
            'Match with verified Hyderabad commuters on your exact daily route and split fuel fairly.',
        visual: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: PoolUpColors.primaryGreenSoft.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            children: [
              Text('🚗  💨', style: TextStyle(fontSize: 48)),
              SizedBox(height: 16),
              AnimatedRouteLine(
                pickup: 'Kompally',
                drop: 'CMR Technical Campus',
                isBike: false,
              ),
              SizedBox(height: 14),
              Text(
                '≈ ₹48/ride · Cost-sharing only',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
            ],
          ),
        ),
      ),
      _IntroSlide(
        title: 'Keep the streak with your crew 🔥',
        subtitle:
            'Join a recurring Commute Crew. Show up on time with your 4-digit ride PIN and build your streak together.',
        visual: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: PoolUpColors.streakOrangeSoft.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            children: [
              PulsingFlame(size: 56),
              SizedBox(height: 10),
              Text(
                '6 Day Crew Streak',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: PoolUpColors.textPrimary,
                ),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(child: Text('ST')),
                  SizedBox(width: 8),
                  CircleAvatar(child: Text('RK')),
                  SizedBox(width: 8),
                  CircleAvatar(child: Text('AR')),
                ],
              ),
            ],
          ),
        ),
      ),
      _IntroSlide(
        title: 'Earn rewards for every ride',
        subtitle:
            'Collect PoolPoints, unlock badges, climb your college or office leaderboard, and redeem real vouchers.',
        visual: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: PoolUpColors.raised,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: PoolUpColors.border),
          ),
          child: const Column(
            children: [
              Text('🪙  🏆  ☕', style: TextStyle(fontSize: 44)),
              SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Chip(label: Text('⛽ ₹100 Fuel')),
                  Chip(label: Text('☕ Chai on Us')),
                  Chip(label: Text('🚇 Metro ₹50')),
                ],
              ),
            ],
          ),
        ),
      ),
    ];

    return SafeArea(
      key: const ValueKey('onboarding'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: PoolUpColors.primaryGreenSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('🚗', style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'PoolUp',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Skip'),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final s = slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        s.visual,
                        const SizedBox(height: 28),
                        Text(
                          s.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.subtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                slides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == i ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? PoolUpColors.primaryGreen
                        : PoolUpColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (_currentPage < slides.length - 1) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                  );
                } else {
                  context.go('/login');
                }
              },
              child: Text(
                _currentPage < slides.length - 1 ? 'Next' : 'Get started',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/login'),
              child: const Text('I have an account'),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroSlide {
  final String title;
  final String subtitle;
  final Widget visual;

  const _IntroSlide({
    required this.title,
    required this.subtitle,
    required this.visual,
  });
}
