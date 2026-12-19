import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../design/glyphs.dart';
import '../models/models.dart' as m;
import '../theme/app_theme.dart';

class AnimatedIntCounter extends StatelessWidget {
  final int value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  const AnimatedIntCounter({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return Text('$prefix${val.round()}$suffix', style: style);
      },
    );
  }
}

class AnimatedDoubleCounter extends StatelessWidget {
  final double value;
  final String prefix;
  final String suffix;
  final int decimals;
  final TextStyle? style;
  final Duration duration;

  const AnimatedDoubleCounter({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.decimals = 0,
    this.style,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        final formatted =
            decimals == 0 ? val.round().toString() : val.toStringAsFixed(decimals);
        return Text('$prefix$formatted$suffix', style: style);
      },
    );
  }
}

class PulsingFlame extends StatefulWidget {
  final double size;
  final bool active;

  const PulsingFlame({super.key, this.size = 32, this.active = true});

  @override
  State<PulsingFlame> createState() => _PulsingFlameState();
}

class _PulsingFlameState extends State<PulsingFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return Icon(Icons.local_fire_department_rounded,
          color: PoolUpColors.streakOrange, size: widget.size);
    }
    return ScaleTransition(
      scale: Tween<double>(begin: 0.94, end: 1.12).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Icon(Icons.local_fire_department_rounded,
          color: PoolUpColors.streakOrange, size: widget.size),
    );
  }
}

/// Lightweight animated route line: Pickup ●──── car ────● Destination
class AnimatedRouteLine extends StatefulWidget {
  final String pickup;
  final String drop;
  final bool isBike;

  const AnimatedRouteLine({
    super.key,
    required this.pickup,
    required this.drop,
    this.isBike = true,
  });

  @override
  State<AnimatedRouteLine> createState() => _AnimatedRouteLineState();
}

class _AnimatedRouteLineState extends State<AnimatedRouteLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                widget.pickup,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: PoolUpColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                widget.drop,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: PoolUpColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 26,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final x = 8 + (w - 36) * _controller.value;
                  return Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: PoolUpColors.primaryGreenSoft,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        child: Icon(
                          Icons.circle,
                          size: 10,
                          color: PoolUpColors.limeInk,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: PoolUpColors.streakOrange,
                        ),
                      ),
                      Positioned(
                        left: x,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: PoolUpColors.raised,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.isBike
                                ? Icons.two_wheeler_rounded
                                : Icons.directions_car_rounded,
                            size: 16,
                            color: PoolUpColors.primaryGreenDark,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class BadgeUnlockDialog extends StatefulWidget {
  final m.Badge badge;

  const BadgeUnlockDialog({super.key, required this.badge});

  @override
  State<BadgeUnlockDialog> createState() => _BadgeUnlockDialogState();
}

class _BadgeUnlockDialogState extends State<BadgeUnlockDialog> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2))
      ..play();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: PoolUpColors.streakOrangeSoft,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: PoolUpColors.streakOrange.withValues(alpha: 0.3),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: GlyphBadge(widget.badge.icon, size: 72),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: PoolUpColors.primaryGreenSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'BADGE UNLOCKED',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: PoolUpColors.primaryGreenDark,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.badge.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.badge.description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Awesome!'),
                ),
              ],
            ),
          ),
          RepaintBoundary(
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                PoolUpColors.primaryGreen,
                PoolUpColors.streakOrange,
                Colors.amber,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
