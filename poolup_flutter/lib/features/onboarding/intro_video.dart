import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../theme/app_theme.dart';

const _total = 10.0; // seconds

/// 10 s illustrated intro that tells the metro-line story:
/// four cars drive the same road alone, one line picks up the whole crew,
/// and the shared streak lights. Plays once, rests on the final frame;
/// shows the final frame straight away when the OS asks for reduced motion.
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
    duration: const Duration(seconds: 10),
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

  List<(String, String)> get _captions => [
    ('01', ref.t('f_vid_1')),
    ('02', ref.t('f_vid_2')),
    ('03', ref.t('f_vid_3')),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: ref.t('f_vid_label'),
      child: Container(
        height: widget.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: M.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: M.cardBorder),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * _total;
            final scene = t < 3.6
                ? 0
                : t < 7.4
                ? 1
                : 2;
            final (step, text) = _captions[scene];
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _StoryPainter(
                      t: t,
                      block: M.isDark ? M.raised : const Color(0xFFF3F3EF),
                      road: M.isDark ? M.border : const Color(0xFFE6E6DF),
                      solo: M.muted,
                      line: M.primary,
                      ink: M.ink,
                      card: M.card,
                      onLine: M.onPrimary,
                      streak: M.streakOrange,
                      streakSoft: M.streakOrangeSoft,
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  top: 18,
                  child: AnimatedSwitcher(
                    duration: Motion.slow,
                    switchInCurve: Motion.curve,
                    transitionBuilder: (c, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(a),
                        child: c,
                      ),
                    ),
                    layoutBuilder: (cur, prev) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...prev, ?cur],
                    ),
                    child: Row(
                      key: ValueKey(scene),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step,
                          style: AppText.sectionLabel(
                            context,
                          ).copyWith(color: M.primaryInk, height: 1.9),
                        ),
                        const SizedBox(width: Gap.s12),
                        Expanded(
                          child: Text(
                            text,
                            style: AppText.headline(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 64,
                  bottom: 22,
                  child: _Progress(t: t),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: IconButton(
                    iconSize: 20,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    tooltip: ref.t('a_replay'),
                    color: M.secondary,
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

/// 0→1 ease-out between seconds [a] and [b].
double _ease(double t, double a, double b) =>
    Curves.easeOutCubic.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

double _inOut(double t, double a, double b) =>
    Curves.easeInOutCubic.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

class _StoryPainter extends CustomPainter {
  _StoryPainter({
    required this.t,
    required this.block,
    required this.road,
    required this.solo,
    required this.line,
    required this.ink,
    required this.card,
    required this.onLine,
    required this.streak,
    required this.streakSoft,
  });

  final double t;
  final Color block, road, solo, line, ink, card, onLine, streak, streakSoft;

  // Homes (stations) and the campus, in map units (0..1).
  static const _homes = [
    Offset(0.10, 0.86),
    Offset(0.32, 0.86),
    Offset(0.50, 0.56),
    Offset(0.70, 0.56),
  ];
  static const _dest = Offset(0.90, 0.20);
  static const _names = ['ST', 'RK', 'AM', 'PS'];
  // Line: homes in order, two 45-degree style bends, then the campus.
  static const _route = [
    Offset(0.10, 0.86),
    Offset(0.32, 0.86),
    Offset(0.42, 0.56),
    Offset(0.50, 0.56),
    Offset(0.70, 0.56),
    Offset(0.80, 0.20),
    Offset(0.90, 0.20),
  ];
  static const _stationIdx = [0, 1, 3, 4, 6]; // route index of each station

  @override
  void paint(Canvas canvas, Size size) {
    // Map area below the caption, above the progress bar.
    final map = Rect.fromLTRB(16, 86, size.width - 16, size.height - 48);
    Offset at(Offset u) =>
        Offset(map.left + u.dx * map.width, map.top + u.dy * map.height);

    _paintCity(canvas, size, map);

    // Scene A: four solo cars, each on its own grey road to the campus.
    final soloFade = 1 - _ease(t, 3.4, 4.2);
    if (soloFade > 0) {
      final dash = Paint()
        ..color = solo.withValues(alpha: 0.55 * soloFade)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final a = at(_homes[i]), b = at(_dest);
        _dashed(canvas, a, b, dash);
        final p = _inOut(t, 0.5 + i * 0.25, 3.0 + i * 0.12);
        final pos = Offset.lerp(a, b, p)!;
        _car(canvas, pos, math.atan2(b.dy - a.dy, b.dx - a.dx), solo, soloFade);
      }
      _counter(canvas, map, soloFade);
    }

    // Scene B: the line draws in, then a train picks everyone up.
    final pts = [for (final u in _route) at(u)];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final metric = path.computeMetrics().first;
    final len = metric.length;
    final cum = <double>[0];
    for (var i = 1; i < pts.length; i++) {
      cum.add(cum.last + (pts[i] - pts[i - 1]).distance);
    }
    final draw = _ease(t, 3.7, 4.9);
    final trainP = _inOut(t, 5.0, 7.3);
    final trainD = len * trainP;
    if (draw > 0) {
      final track = Paint()
        ..color = road
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(metric.extractPath(0, len * draw), track);
      if (trainD > 0) {
        canvas.drawPath(
          metric.extractPath(0, trainD),
          track..color = line,
        );
      }
    }

    // Stations (homes before the line exists).
    for (var s = 0; s < 5; s++) {
      final c = pts[_stationIdx[s]];
      final isDest = s == 4;
      final lit = draw > 0 && trainD >= cum[_stationIdx[s]] - 1;
      if (isDest) {
        _terminal(canvas, c, lit, t);
        continue;
      }
      final r = 13.0;
      final asStation = _ease(t, 3.9 + s * 0.15, 4.4 + s * 0.15);
      canvas.drawCircle(c, r + 2, Paint()..color = card);
      canvas.drawCircle(
        c,
        r,
        Paint()..color = lit ? line : Color.lerp(block, card, asStation)!,
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = lit ? line : Color.lerp(solo, road, asStation)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      {
        _text(
          canvas,
          _names[s],
          c,
          11,
          lit ? onLine : ink,
          FontWeight.w700,
        );
      }
    }

    // Train.
    if (t > 4.9 && t < 7.6) {
      final tan = metric.getTangentForOffset(math.max(0.1, trainD));
      if (tan != null) {
        canvas.save();
        canvas.translate(tan.position.dx, tan.position.dy);
        canvas.rotate(-tan.angle);
        final body = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 26, height: 12),
          const Radius.circular(6),
        );
        canvas.drawRRect(body.inflate(2), Paint()..color = card);
        canvas.drawRRect(body, Paint()..color = ink);
        for (final dx in [-6.0, 0.0, 6.0]) {
          canvas.drawRect(
            Rect.fromCenter(center: Offset(dx, 0), width: 3, height: 4),
            Paint()..color = card,
          );
        }
        canvas.restore();
      }
    }

    // Scene C: the shared streak lights.
    final s = _ease(t, 7.5, 8.3);
    if (s > 0) _streakBadge(canvas, map, s);
  }

  void _paintCity(Canvas canvas, Size size, Rect map) {
    final p = Paint()..color = block;
    final rnd = math.Random(7);
    for (var gy = 0; gy < 5; gy++) {
      for (var gx = 0; gx < 6; gx++) {
        if (rnd.nextDouble() < 0.35) continue;
        final cw = map.width / 6, ch = map.height / 5;
        final r = Rect.fromLTWH(
          map.left + gx * cw + 6,
          map.top + gy * ch + 6,
          cw - 12 - rnd.nextDouble() * 14,
          ch - 12 - rnd.nextDouble() * 10,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(6)),
          p,
        );
      }
    }
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final d = (b - a).distance;
    final dir = (b - a) / d;
    for (double x = 0; x < d; x += 9) {
      canvas.drawLine(a + dir * x, a + dir * math.min(x + 4, d), p);
    }
  }

  void _car(Canvas canvas, Offset c, double angle, Color color, double a) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 16, height: 9),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      r.inflate(1.5),
      Paint()..color = card.withValues(alpha: a),
    );
    canvas.drawRRect(
      r,
      Paint()..color = Color.lerp(color, ink, 0.4)!.withValues(alpha: a),
    );
    canvas.restore();
  }

  void _carGlyph(Canvas canvas, Offset c, Color color) {
    final p = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c + const Offset(0, 1), width: 13, height: 6),
        const Radius.circular(2),
      ),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c + const Offset(0, -3), width: 8, height: 5),
        const Radius.circular(2),
      ),
      p,
    );
  }

  void _terminal(Canvas canvas, Offset c, bool lit, double t) {
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: 30, height: 30),
      const Radius.circular(8),
    );
    canvas.drawRRect(r.inflate(2), Paint()..color = card);
    canvas.drawRRect(r, Paint()..color = lit ? line : ink);
    final flag = Paint()..color = lit ? onLine : card;
    canvas.drawRect(
      Rect.fromLTWH(c.dx - 5, c.dy - 7, 2, 14),
      flag,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 3, c.dy - 7)
        ..lineTo(c.dx + 7, c.dy - 3.5)
        ..lineTo(c.dx - 3, c.dy)
        ..close(),
      flag,
    );
    _text(canvas, 'CMRTC', c + const Offset(0, 26), 11, ink, FontWeight.w600);
  }

  void _counter(Canvas canvas, Rect map, double a) {
    final c = Offset(map.right - 52, map.bottom - 8);
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: 92, height: 26),
      const Radius.circular(13),
    );
    canvas.drawRRect(r, Paint()..color = card.withValues(alpha: a));
    canvas.drawRRect(
      r,
      Paint()
        ..color = road.withValues(alpha: a)
        ..style = PaintingStyle.stroke,
    );
    _text(
      canvas,
      '4 cars, 4 drivers',
      c,
      11,
      ink.withValues(alpha: a),
      FontWeight.w600,
    );
  }

  void _streakBadge(Canvas canvas, Rect map, double s) {
    final c = Offset(map.left + map.width * 0.24, map.top + map.height * 0.30);
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: 128, height: 64),
      const Radius.circular(14),
    );
    canvas.save();
    canvas.translate(0, (1 - s) * 8);
    canvas.drawRRect(r, Paint()..color = streakSoft.withValues(alpha: s));
    final n = (s * 6).round().clamp(1, 6);
    _text(
      canvas,
      '$n',
      Offset(r.left + 28, c.dy),
      34,
      streak.withValues(alpha: s),
      FontWeight.w800,
    );
    _text(
      canvas,
      'day crew',
      Offset(r.left + 84, c.dy - 8),
      12,
      ink.withValues(alpha: s),
      FontWeight.w600,
    );
    _text(
      canvas,
      'streak',
      Offset(r.left + 84, c.dy + 8),
      12,
      ink.withValues(alpha: s),
      FontWeight.w600,
    );
    canvas.restore();
  }

  void _text(
    Canvas canvas,
    String s,
    Offset center,
    double size,
    Color color,
    FontWeight w,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: size >= 30
            ? AppText.heroNumber(size: size, color: color).copyWith(height: 1)
            : GoogleFonts.inter(
                fontSize: size,
                fontWeight: w,
                color: color,
                height: 1,
              ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_StoryPainter o) =>
      o.t != t || o.line != line || o.ink != ink;
}

class _Progress extends StatelessWidget {
  const _Progress({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    // Three segments, one per scene.
    const bounds = [(0.0, 3.6), (3.6, 7.4), (7.4, 9.0)];
    return Row(
      children: [
        for (final (i, (a, b)) in bounds.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 3,
                child: Stack(
                  children: [
                    Container(color: M.isDark ? M.raised : M.cardBorder),
                    FractionallySizedBox(
                      widthFactor: ((t - a) / (b - a)).clamp(0.0, 1.0),
                      child: Container(color: M.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
