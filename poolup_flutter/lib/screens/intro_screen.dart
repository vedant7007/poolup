import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';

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
      backgroundColor: Colors.transparent,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _showSplash ? _buildSplash(context) : _buildOnboarding(context),
      ),
    );
  }

  Widget _buildSplash(BuildContext context) {
    return SizedBox(
      key: const ValueKey('splash'),
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: const PoolUpMark(size: 92),
          ),
          const SizedBox(height: 24),
          Text('PoolUp', style: displayStyle(36)),
          const SizedBox(height: 10),
          Text('POOL DAILY. KEEP THE STREAK.', style: overline()),
        ],
      ),
    );
  }

  Widget _buildOnboarding(BuildContext context) {
    final slides = [
      _IntroSlide(
        caption: 'DAILY ROUTE',
        lead: 'Pool daily. Save ',
        keyword: '₹3,000',
        tail: '/month.',
        subtitle:
            'Match with verified Hyderabad commuters on your exact daily route and split fuel fairly.',
        visual: HairCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          child: Column(
            children: [
              const MetroLine(
                stations: ['Kompally', 'Suchitra', 'CMR Campus'],
                lit: 1,
                glyph: Icons.directions_car_rounded,
              ),
              const SizedBox(height: 14),
              Text('≈ ₹48/RIDE · COST-SHARING ONLY',
                  style: overline(color: M.primaryGreen)),
            ],
          ),
        ),
      ),
      _IntroSlide(
        caption: 'COMMUTE CREW',
        lead: 'Keep the ',
        keyword: 'streak',
        tail: ' with your crew.',
        subtitle:
            'Join a recurring Commute Crew. Show up on time with your 4-digit ride PIN and build your streak together.',
        visual: Column(
          children: [
            _TintCircle(
              icon: Icons.local_fire_department_rounded,
              color: M.streakOrange,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('6', style: displayStyle(56, color: M.streakOrange)),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('DAY CREW\nSTREAK', style: overline()),
                ),
              ],
            ),
          ],
        ),
      ),
      _IntroSlide(
        caption: 'POOLPOINTS',
        lead: 'Earn ',
        keyword: 'rewards',
        tail: ' for every ride.',
        subtitle:
            'Collect PoolPoints, unlock badges, climb your college or office leaderboard, and redeem real vouchers.',
        visual: Column(
          children: [
            Text('+120', style: displayStyle(56, color: M.primaryGreen)),
            const SizedBox(height: 6),
            Text('POOLPOINTS THIS WEEK', style: overline()),
            const SizedBox(height: 16),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                SignalChip('₹100 Fuel', color: M.streakOrange),
                SignalChip('Chai on us', color: M.warning),
                SignalChip('Metro ₹50', color: M.info),
              ],
            ),
          ],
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
                    const PoolUpMark(size: 56),
                    const SizedBox(width: 12),
                    Text('PoolUp', style: heading(22)),
                  ],
                ),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text('Skip', style: heading(15, color: M.textMuted)),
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
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 420),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(child: s.visual),
                          const SizedBox(height: 32),
                          Text(s.caption,
                              style: overline(color: M.primaryGreen)),
                          const SizedBox(height: 10),
                          Text.rich(
                            TextSpan(
                              style: displayStyle(34)
                                  .copyWith(height: 1.12),
                              children: [
                                TextSpan(text: s.lead),
                                TextSpan(
                                  text: s.keyword,
                                  style: const TextStyle(
                                      color: M.primaryGreen),
                                ),
                                TextSpan(text: s.tail),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            s.subtitle,
                            style: const TextStyle(
                              color: M.textSecondary,
                              fontSize: 15,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(slides.length, (i) {
                final active = _currentPage == i;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: active ? 14 : 10,
                  height: active ? 14 : 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? M.primaryGreen.withAlpha(40) : null,
                    border: Border.all(
                      color: active ? M.primaryGreen : M.border,
                      width: 2.5,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: LimeButton(
                label: _currentPage < slides.length - 1
                    ? 'Next'
                    : 'Get started',
                icon: Icons.arrow_forward_rounded,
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
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go('/login'),
              child: Text('I have an account',
                  style: heading(15, color: M.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TintCircle extends StatelessWidget {
  const _TintCircle({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha(28),
          border: Border.all(color: color.withAlpha(110)),
        ),
        child: Icon(icon, color: color, size: 56),
      );
}

class _IntroSlide {
  final String caption;
  final String lead;
  final String keyword;
  final String tail;
  final String subtitle;
  final Widget visual;

  const _IntroSlide({
    required this.caption,
    required this.lead,
    required this.keyword,
    required this.tail,
    required this.subtitle,
    required this.visual,
  });
}
