import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import 'components.dart';

export 'components.dart';
export 'signature.dart';

/// Legacy Metro kit. New code: use components.dart + AppText/Gap; these
/// delegate to the same scale so old screens match.
typedef M = PoolUpColors;

/// Numbers/titles. Unbounded only for hero sizes (>= 40), else Inter w700.
TextStyle displayStyle(double size, {Color? color}) => size >= 40
    ? AppText.heroNumber(size: size, color: color)
    : GoogleFonts.inter(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: color ?? M.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

/// 11px w600 caps section label (+0.6), secondary colour.
TextStyle overline({Color? color}) => GoogleFonts.inter(
  fontSize: 11,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.6,
  height: 14 / 11,
  color: color ?? M.textSecondary,
);

/// Inter w600 heading at [size].
TextStyle heading(double size, {Color? color}) => GoogleFonts.inter(
  fontSize: size,
  fontWeight: FontWeight.w600,
  height: 1.3,
  color: color ?? M.textPrimary,
);

/// Legacy card. Delegates to [AppCard]; [glow] = highlighted hero card.
class HairCard extends StatelessWidget {
  const HairCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.s16),
    this.glow = false,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glow;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: padding,
    highlight: glow,
    color: color,
    borderColor: borderColor,
    onTap: onTap,
    child: child,
  );
}

/// Legacy primary button. Delegates to [PrimaryButton].
class LimeButton extends StatelessWidget {
  const LimeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final Color? color;

  @override
  Widget build(BuildContext context) => PrimaryButton(
    label: label,
    onPressed: onPressed,
    icon: icon,
    loading: loading,
    color: color,
  );
}

/// Legacy chip. Delegates to [StatusChip].
class SignalChip extends StatelessWidget {
  const SignalChip(this.label, {super.key, this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => StatusChip(label, color: color);
}

/// Screen background. Light: plain. Dark: a very faint dot grid.
class MetroBackground extends StatelessWidget {
  const MetroBackground({super.key, required this.child, this.dots = true});
  final Widget child;
  final bool dots;

  @override
  Widget build(BuildContext context) {
    if (!M.isDark || !dots) {
      return ColoredBox(color: M.background, child: child);
    }
    return CustomPaint(
      painter: _DotPainter(bg: M.background, dot: M.dot),
      child: RepaintBoundary(child: child),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter({required this.bg, required this.dot});
  final Color bg, dot;

  static Size? _size;
  static Float32List _dots = Float32List(0);

  @override
  void paint(Canvas canvas, Size size) {
    if (_size != size) {
      _size = size;
      final d = <double>[];
      for (double y = 12; y < size.height; y += 24) {
        for (double x = 12; x < size.width; x += 24) {
          d
            ..add(x)
            ..add(y);
        }
      }
      _dots = Float32List.fromList(d);
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    canvas.drawRawPoints(
      ui.PointMode.points,
      _dots,
      Paint()
        ..color = dot
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.bg != bg || old.dot != dot;
}

/// Horizontal metro line: static track, station dots and labels. The lit
/// segment draws in once (600 ms). [glyph]/[moving] are kept for API
/// compatibility; nothing animates continuously.
class MetroLine extends StatelessWidget {
  const MetroLine({
    super.key,
    required this.stations,
    this.lit = 0,
    this.color,
    this.glyph = Icons.two_wheeler_rounded,
    this.moving = true,
    this.subtitles,
  });

  /// Station names, left to right.
  final List<String> stations;

  /// How many stations from the left are lit (reached).
  final int lit;
  final Color? color;
  final IconData glyph;
  final bool moving;
  final List<String>? subtitles;

  @override
  Widget build(BuildContext context) {
    final n = stations.length;
    final color = this.color ?? M.limeInk;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        const pad = 14.0;
        double xOf(int i) =>
            n == 1 ? w / 2 : pad + (w - 2 * pad) * i / (n - 1);
        return SizedBox(
          height: 68,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Motion.curve,
                  builder: (_, t, _) => CustomPaint(
                    painter: _LinePainter(
                      t: t,
                      n: n,
                      lit: lit,
                      color: color,
                      track: M.border,
                      bg: M.card,
                      muted: M.textMuted,
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < n; i++)
                Positioned(
                  left: (xOf(i) - 60).clamp(0, w - 120),
                  width: 120,
                  top: 30,
                  child: Column(
                    crossAxisAlignment: i == 0
                        ? CrossAxisAlignment.start
                        : i == n - 1
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.center,
                    children: [
                      Text(
                        stations[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: i == 0
                            ? TextAlign.left
                            : i == n - 1
                            ? TextAlign.right
                            : TextAlign.center,
                        style: heading(
                          13,
                          color: i < lit ? M.textPrimary : M.textSecondary,
                        ),
                      ),
                      if (subtitles != null)
                        Text(
                          subtitles![i],
                          style: AppText.caption(context),
                          maxLines: 1,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.t,
    required this.n,
    required this.lit,
    required this.color,
    required this.track,
    required this.bg,
    required this.muted,
  });
  final double t;
  final int n;
  final int lit;
  final Color color, track, bg, muted;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 14.0;
    const y = 10.0;
    final x0 = pad, x1 = size.width - pad;
    double xOf(int i) => n == 1 ? size.width / 2 : x0 + (x1 - x0) * i / (n - 1);
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x0, y), Offset(x1, y), line..color = track);
    if (lit > 1 && n > 1) {
      final end = xOf((lit - 1).clamp(0, n - 1));
      canvas.drawLine(
        Offset(x0, y),
        Offset(x0 + (end - x0) * t, y),
        line..color = color,
      );
    }
    for (var i = 0; i < n; i++) {
      final c = Offset(xOf(i), y);
      final on = i < lit;
      canvas.drawCircle(c, 7, Paint()..color = bg);
      canvas.drawCircle(
        c,
        6,
        Paint()
          ..color = on ? color : muted
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      if (on) canvas.drawCircle(c, 3, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_LinePainter o) =>
      o.t != t || o.n != n || o.lit != lit || o.color != color || o.bg != bg;
}

/// Static hero number in streak orange. Dark: one subtle depth layer.
/// Light: flat.
class ExtrudedNumber extends StatelessWidget {
  const ExtrudedNumber(this.text, {super.key, this.size = 110});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final face = displayStyle(size, color: M.streakOrange);
    final number = Text(text, style: face);
    if (!M.isDark) return number;
    final d = (size * 0.025).clamp(1.5, 3.0);
    return Stack(
      children: [
        Transform.translate(
          offset: Offset(d, d),
          child: Text(text, style: face.copyWith(color: M.extrudeDeep)),
        ),
        number,
      ],
    );
  }
}

/// Fade + 8px slide-up entrance (250 ms), staggered 40 ms by [index].
class Enter extends StatelessWidget {
  const Enter({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = 40 * index.clamp(0, 6);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 250 + delay),
      curve: Interval(delay / (250 + delay), 1, curve: Motion.curve),
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 8), child: c),
      ),
      child: child,
    );
  }
}

/// PoolUp mark: a lime metro line bending through two station dots.
class PoolUpMark extends StatelessWidget {
  const PoolUpMark({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _MarkPainter()),
  );
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & s,
      Radius.circular(s.width * 0.28),
    );
    canvas.drawRRect(r, Paint()..color = M.raised);
    canvas.drawRRect(
      r,
      Paint()
        ..color = M.border
        ..style = PaintingStyle.stroke,
    );
    final a = Offset(s.width * 0.26, s.height * 0.72);
    final b = Offset(s.width * 0.74, s.height * 0.28);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(s.width * 0.5, a.dy)
      ..lineTo(b.dx, b.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = M.limeInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * 0.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in [a, b]) {
      canvas.drawCircle(p, s.width * 0.1, Paint()..color = M.background);
      canvas.drawCircle(
        p,
        s.width * 0.09,
        Paint()
          ..color = M.limeInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * 0.05,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
