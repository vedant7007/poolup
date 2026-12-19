import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/locale_provider.dart';

const _green = Color(0xFF16A34A);
const _lime = Color(0xFFC6FF3D);
const _orange = Color(0xFFF97316);
const _total = 12.0; // seconds

/// 12 s illustrated "intro video": route pickup → crew streak → fuel split.
/// Plays once, rests on the final frame; static final frame when the OS asks
/// for reduced motion.
class IntroVideo extends ConsumerStatefulWidget {
  const IntroVideo({super.key, required this.height});
  final double height;

  @override
  ConsumerState<IntroVideo> createState() => _IntroVideoState();
}

class _IntroVideoState extends ConsumerState<IntroVideo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 1;
    } else {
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
    final cs = Theme.of(context).colorScheme;
    final bg = Color.alphaBlend(_green.withAlpha(18), cs.surface);
    return Semantics(
      label: ref.t('a_video_label'),
      child: Container(
        height: widget.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cs.outline.withAlpha(60)),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * _total;
            return Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: _fade(t, -1, 0, 4.7, 5.1),
                    child: _RouteScene(t: t),
                  ),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: _fade(t, 4.9, 5.3, 8.2, 8.6),
                    child: _StreakScene(t: t),
                  ),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: _fade(t, 8.4, 8.8, 99, 100),
                    child: _SplitScene(t: t),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 64,
                  bottom: 20,
                  child: _Progress(t: t),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: IconButton(
                    iconSize: 22,
                    constraints:
                        const BoxConstraints(minWidth: 48, minHeight: 48),
                    tooltip: ref.t('a_replay'),
                    color: cs.onSurface,
                    icon: const Icon(Icons.replay_rounded),
                    onPressed: MediaQuery.of(context).disableAnimations
                        ? null
                        : () => _c.forward(from: 0),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Opacity ramp: 0 before [a], up to 1 at [b], back to 0 between [c] and [d].
double _fade(double t, double a, double b, double c, double d) {
  final i = ((t - a) / (b - a)).clamp(0.0, 1.0);
  final o = 1 - ((t - c) / (d - c)).clamp(0.0, 1.0);
  return Curves.easeOutCubic.transform(math.min(i, o));
}

/// 0→1 ease-out between seconds [a] and [b].
double _ease(double t, double a, double b) =>
    Curves.easeOutCubic.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

TextStyle? _caption(BuildContext context) => Theme.of(context)
    .textTheme
    .titleMedium
    ?.copyWith(color: Theme.of(context).colorScheme.onSurface);

// ───────────────────────── Scene 1: route ─────────────────────────

// (time s, progress along route). Car stops at each pin for 0.5 s.
const _keys = <(double, double)>[
  (0.0, 0.0),
  (0.9, 0.15),
  (1.4, 0.15),
  (2.4, 0.5),
  (2.9, 0.5),
  (3.9, 0.85),
  (4.4, 0.85),
  (5.0, 1.0),
];
const _pins = [0.15, 0.5, 0.85];
const _pickupAt = [0.9, 2.4, 3.9];

double _carProgress(double t) {
  for (var i = 0; i < _keys.length - 1; i++) {
    final (t0, p0) = _keys[i];
    final (t1, p1) = _keys[i + 1];
    if (t <= t1) {
      final k = ((t - t0) / (t1 - t0)).clamp(0.0, 1.0);
      return p0 + (p1 - p0) * Curves.easeInOutCubic.transform(k);
    }
  }
  return 1;
}

class _RouteScene extends ConsumerWidget {
  const _RouteScene({required this.t});
  final double t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final seats = _pickupAt.where((p) => t >= p).length;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _RoutePainter(
              t: t,
              ink: cs.onSurface,
              surface: cs.surface,
              outline: cs.outline,
            ),
          ),
        ),
        Positioned(
          left: 16,
          top: 14,
          right: 16,
          child: Text(ref.t('a_pick_up_crew'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _caption(context)),
        ),
        Positioned(
          left: 16,
          top: 44,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outline.withAlpha(60)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: i < seats ? _green : cs.outline.withAlpha(110),
                    ),
                  ),
                const SizedBox(width: 6),
                Text(ref.t('a_seats', {'n': seats}),
                    style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.t,
    required this.ink,
    required this.surface,
    required this.outline,
  });
  final double t;
  final Color ink, surface, outline;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Soft map: city blocks + a lake.
    final block = Paint()..color = outline.withAlpha(28);
    for (final r in [
      Rect.fromLTWH(w * .06, h * .3, w * .22, h * .16),
      Rect.fromLTWH(w * .62, h * .5, w * .26, h * .14),
      Rect.fromLTWH(w * .4, h * .7, w * .2, h * .1),
      Rect.fromLTWH(w * .7, h * .72, w * .2, h * .08),
    ]) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(10)), block);
    }
    canvas.drawOval(Rect.fromLTWH(w * .12, h * .55, w * .2, h * .12),
        Paint()..color = const Color(0xFF38BDF8).withAlpha(40));

    // Route.
    final path = Path()
      ..moveTo(w * .1, h * .8)
      ..cubicTo(w * .5, h * .98, w * .25, h * .24, w * .88, h * .3);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      path,
      Paint()
        ..color = surface
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 16,
    );
    final p = _carProgress(t);
    canvas.drawPath(
      metric.extractPath(0, metric.length * p),
      Paint()
        ..color = _green.withAlpha(150)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6,
    );

    // Destination.
    final end = metric.getTangentForOffset(metric.length)!.position;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: end + const Offset(0, -16), width: 22, height: 22),
          const Radius.circular(6)),
      Paint()..color = _green,
    );
    canvas.drawCircle(end + const Offset(0, -16), 4, Paint()..color = _lime);

    // Pins + waiting riders.
    for (var i = 0; i < _pins.length; i++) {
      final at = _pos(metric, _pins[i]);
      final picked = t >= _pickupAt[i];
      _pin(canvas, at, picked ? _green : _orange);
      final riderAlpha = 1 - _ease(t, _pickupAt[i] - 0.1, _pickupAt[i] + 0.3);
      if (riderAlpha > 0) {
        final c = at + const Offset(16, -26);
        canvas.drawCircle(
            c, 9, Paint()..color = _orange.withAlpha((riderAlpha * 255).round()));
        canvas.drawCircle(c + const Offset(0, -2), 3,
            Paint()..color = surface.withAlpha((riderAlpha * 255).round()));
      }
    }

    // Car, oriented along the route.
    final tan = metric.getTangentForOffset(metric.length * p)!;
    canvas.save();
    canvas.translate(tan.position.dx, tan.position.dy);
    canvas.rotate(-tan.angle);
    _car(canvas);
    canvas.restore();
  }

  Offset _pos(PathMetric m, double f) =>
      m.getTangentForOffset(m.length * f)!.position;

  void _pin(Canvas canvas, Offset at, Color color) {
    final head = at + const Offset(0, -14);
    final tail = Path()
      ..moveTo(head.dx - 7, head.dy + 3)
      ..lineTo(at.dx, at.dy)
      ..lineTo(head.dx + 7, head.dy + 3)
      ..close();
    final paint = Paint()..color = color;
    canvas.drawPath(tail, paint);
    canvas.drawCircle(head, 9, paint);
    canvas.drawCircle(head, 3.5, Paint()..color = surface);
  }

  void _car(Canvas canvas) {
    final wheel = Paint()..color = ink;
    for (final dx in [-9.0, 9.0]) {
      for (final dy in [-10.0, 10.0]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(dx, dy), width: 8, height: 4),
                const Radius.circular(2)),
            wheel);
      }
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 34, height: 20),
            const Radius.circular(7)),
        Paint()..color = _green);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(-1, 0), width: 16, height: 14),
            const Radius.circular(4)),
        Paint()..color = const Color(0xFFDCFCE7));
    canvas.drawCircle(const Offset(15, -6), 2, Paint()..color = _lime);
    canvas.drawCircle(const Offset(15, 6), 2, Paint()..color = _lime);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.t != t || old.ink != ink || old.surface != surface;
}

// ───────────────────────── Scene 2: streak ─────────────────────────

class _StreakScene extends ConsumerWidget {
  const _StreakScene({required this.t});
  final double t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final day = (1 + ((t - 5.4) / 2.4 * 6).floor()).clamp(1, 7);
    final days = ref.t('a_weekdays').split(',');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 44),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: _orange.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.local_fire_department_rounded,
                    color: _orange, size: 40),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$day',
                      style: tt.displaySmall?.copyWith(
                          color: cs.onSurface, fontWeight: FontWeight.w800)),
                  Text(ref.t('a_day_crew_streak'),
                      style: tt.bodySmall
                          ?.copyWith(color: cs.onSurface.withAlpha(170))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 7; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < day ? _green : Colors.transparent,
                          border: Border.all(
                              color: i < day
                                  ? _green
                                  : cs.outline.withAlpha(120),
                              width: 2),
                        ),
                        child: i < day
                            ? const Icon(Icons.check_rounded,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(height: 4),
                      Text(days[i],
                          style: tt.bodySmall
                              ?.copyWith(color: cs.onSurface.withAlpha(150))),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(ref.t('a_ride_daily'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _caption(context)),
        ],
      ),
    );
  }
}

// ───────────────────────── Scene 3: fuel split ─────────────────────────

class _SplitScene extends ConsumerWidget {
  const _SplitScene({required this.t});
  final double t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    const crew = ['R', 'S', 'A', 'M'];
    final paid = _ease(t, 10.4, 10.9);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 44),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outline.withAlpha(60)),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_gas_station_rounded,
                        color: _orange, size: 22),
                    const SizedBox(width: 6),
                    Text(ref.t('a_fuel'), style: tt.titleMedium),
                    Opacity(
                      opacity: _ease(t, 9.0, 9.5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.arrow_forward_rounded,
                                size: 18, color: cs.onSurface.withAlpha(150)),
                          ),
                          Text(ref.t('a_each'),
                              style: tt.titleMedium?.copyWith(
                                  color: _green, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < crew.length; i++)
                      Opacity(
                        opacity: _ease(t, 9.3 + i * .2, 9.7 + i * .2),
                        child: Transform.translate(
                          offset: Offset(
                              0, 8 * (1 - _ease(t, 9.3 + i * .2, 9.7 + i * .2))),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _Chip(initial: crew[i], paid: paid),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Opacity(
                  opacity: paid,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_rounded,
                          color: _green, size: 18),
                      const SizedBox(width: 6),
                      Text(ref.t('a_settled_upi'),
                          style: tt.labelLarge?.copyWith(color: _green)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(ref.t('a_split_fairly'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _caption(context)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.initial, required this.paid});
  final String initial;
  final double paid;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      decoration: BoxDecoration(
        color: Color.lerp(cs.surface, _green.withAlpha(30), paid),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outline.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: _green,
            child: Text(initial,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 4),
          Text('₹30', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ───────────────────────── progress ─────────────────────────

class _Progress extends StatelessWidget {
  const _Progress({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const bounds = [(0.0, 5.0), (5.0, 8.5), (8.5, 12.0)];
    return Row(
      children: [
        for (final (a, b) in bounds)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: ((t - a) / (b - a)).clamp(0.0, 1.0),
                  minHeight: 4,
                  color: _green,
                  backgroundColor: cs.outline.withAlpha(50),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
