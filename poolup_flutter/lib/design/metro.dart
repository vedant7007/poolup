import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Metro Night building blocks shared by every screen.
typedef M = PoolUpColors;

bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Huge display numerals (Unbounded).
TextStyle displayStyle(double size, {Color? color}) => GoogleFonts.unbounded(
  fontSize: size,
  fontWeight: FontWeight.w800,
  letterSpacing: -size * 0.04,
  height: 1,
  color: color ?? M.textPrimary,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Space Grotesk caps overline with wide tracking.
TextStyle overline({Color? color}) => GoogleFonts.spaceGrotesk(
  fontSize: 11,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.6,
  color: color ?? M.textMuted,
);

TextStyle heading(double size, {Color? color}) =>
    (M.isDark ? GoogleFonts.spaceGrotesk : GoogleFonts.plusJakartaSans)(
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: color ?? M.textPrimary,
    );

/// Dark card with a 1px hairline, radius 24. [glow] for the one hero
/// element per screen.
class HairCard extends StatelessWidget {
  const HairCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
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
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? M.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? (glow ? M.limeInk : M.border),
        ),
        boxShadow: glow ? M.limeGlow : M.softShadow,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PressScale(onTap: onTap, child: card);
  }
}

/// Magnetic press: scales to 0.96 while held.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

/// Lime primary action, 56 px, glow, spinner while [loading].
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
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final color = this.color ?? M.primaryGreen;
    return PressScale(
      onTap: enabled ? onPressed : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.5,
        duration: const Duration(milliseconds: 150),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: enabled
                ? [BoxShadow(color: color.withAlpha(90), blurRadius: 24)]
                : null,
          ),
          child: loading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: M.onLime,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: M.onLime, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(label, style: heading(16, color: M.onLime)),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Pill chip tinted by [color].
class SignalChip extends StatelessWidget {
  const SignalChip(this.label, {super.key, this.color});
  final String label;

  /// Defaults to lime ink. Text uses the colour as-is, so pass an ink-strength
  /// colour (limeInk, danger, info, streakOrange).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? M.limeInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Text(label.toUpperCase(), style: overline(color: color)),
    );
  }
}

/// Background with a dotted grid and 3-4% film grain.
class MetroBackground extends StatelessWidget {
  const MetroBackground({super.key, required this.child, this.dots = true});
  final Widget child;
  final bool dots;

  @override
  Widget build(BuildContext context) => CustomPaint(
    // Own layer so scrolling/animating children never repaint the grain.
    painter: _GrainPainter(
      dots: dots,
      bg: M.background,
      dot: M.dot,
      grain: M.grain,
    ),
    child: RepaintBoundary(child: child),
  );
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({
    required this.dots,
    required this.bg,
    required this.dot,
    required this.grain,
  });
  final bool dots;
  final Color bg, dot, grain;

  // Point lists for the last size, so a repaint is three draw calls.
  static Size? _size;
  static Float32List _dots = Float32List(0), _grain = Float32List(0);

  static void _build(Size size) {
    if (_size == size) return;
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
    final r = math.Random(7);
    final n = (size.width * size.height / 90).clamp(0, 9000).toInt();
    _grain = Float32List(n * 2);
    for (var i = 0; i < n; i++) {
      _grain[2 * i] = r.nextDouble() * size.width;
      _grain[2 * i + 1] = r.nextDouble() * size.height;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _build(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    if (dots) {
      canvas.drawRawPoints(
        ui.PointMode.points,
        _dots,
        Paint()
          ..color = dot
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      _grain,
      Paint()
        ..color = grain
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_GrainPainter old) =>
      old.dots != dots || old.bg != bg || old.dot != dot;
}

/// Horizontal metro line: stations with labels, an animated dash flow and
/// a glyph travelling from the first to the last station.
class MetroLine extends StatefulWidget {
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
  State<MetroLine> createState() => _MetroLineState();
}

class _MetroLineState extends State<MetroLine>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context) || !widget.moving) {
      _c.value = 0.5;
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.stations.length;
    // Lime lines/rings use ink; the moving glyph is a lime fill.
    final color = widget.color ?? M.limeInk;
    final fill = widget.color ?? M.primaryGreen;
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          const pad = 14.0;
          double xOf(int i) =>
              n == 1 ? w / 2 : pad + (w - 2 * pad) * i / (n - 1);
          return SizedBox(
            height: 86,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Painter listens to the controller directly: no widget rebuilds.
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LinePainter(
                      anim: _c,
                      n: n,
                      lit: widget.lit,
                      color: color,
                      track: M.border,
                      bg: M.background,
                      muted: M.textMuted,
                    ),
                  ),
                ),
                if (widget.moving)
                  AnimatedBuilder(
                    animation: _c,
                    builder: (_, _) {
                      final t = Curves.easeInOut.transform(_c.value);
                      return Positioned(
                        left: pad + (w - 2 * pad) * t - 14,
                        top: 0,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: fill,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: fill.withAlpha(110),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: Icon(widget.glyph, size: 16, color: M.onLime),
                        ),
                      );
                    },
                  ),
                for (var i = 0; i < n; i++)
                  Positioned(
                    left: (xOf(i) - 60).clamp(0, w - 120),
                    width: 120,
                    top: 46,
                    child: Column(
                      crossAxisAlignment: i == 0
                          ? CrossAxisAlignment.start
                          : i == n - 1
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.center,
                      children: [
                        Text(
                          widget.stations[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: i == 0
                              ? TextAlign.left
                              : i == n - 1
                              ? TextAlign.right
                              : TextAlign.center,
                          style: heading(
                            13,
                            color: i < widget.lit ? M.textPrimary : M.textMuted,
                          ),
                        ),
                        if (widget.subtitles != null)
                          Text(
                            widget.subtitles![i],
                            style: overline(),
                            maxLines: 1,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.anim,
    required this.n,
    required this.lit,
    required this.color,
    required this.track,
    required this.bg,
    required this.muted,
  }) : super(repaint: anim);
  final Animation<double> anim;
  final int n;
  final int lit;
  final Color color, track, bg, muted;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    const pad = 14.0;
    const y = 14.0;
    final x0 = pad, x1 = size.width - pad;
    canvas.drawLine(
      Offset(x0, y),
      Offset(x1, y),
      Paint()
        ..color = track
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // Flowing dashes.
    final dash = Paint()
      ..color = color.withAlpha(200)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const len = 10.0, gap = 10.0;
    var x = x0 - (len + gap) + (len + gap) * t * 4 % (len + gap);
    while (x < x1) {
      final a = x.clamp(x0, x1), b = (x + len).clamp(x0, x1);
      if (b > a) canvas.drawLine(Offset(a, y), Offset(b, y), dash);
      x += len + gap;
    }
    for (var i = 0; i < n; i++) {
      final cx = n == 1 ? size.width / 2 : x0 + (x1 - x0) * i / (n - 1);
      final on = i < lit;
      canvas.drawCircle(Offset(cx, y), 9, Paint()..color = bg);
      canvas.drawCircle(
        Offset(cx, y),
        8,
        Paint()
          ..color = on ? color : muted
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      if (on) canvas.drawCircle(Offset(cx, y), 3.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_LinePainter o) =>
      o.n != n || o.lit != lit || o.color != color || o.bg != bg;
}

/// 3D-feeling extruded number: stacked offset layers orange → dark, tilts
/// with the pointer and breathes.
class ExtrudedNumber extends StatefulWidget {
  const ExtrudedNumber(this.text, {super.key, this.size = 110});
  final String text;
  final double size;

  @override
  State<ExtrudedNumber> createState() => _ExtrudedNumberState();
}

class _ExtrudedNumberState extends State<ExtrudedNumber>
    with SingleTickerProviderStateMixin {
  Offset _tilt = Offset.zero;
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!reduceMotion(context) && !_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const layers = 7;
    final face = displayStyle(widget.size, color: M.streakOrange);
    return RepaintBoundary(
      child: MouseRegion(
        onHover: (e) {
          // Tilt follows a mouse only; touch/stylus never tilt.
          if (e.kind != PointerDeviceKind.mouse) return;
          final box = context.findRenderObject() as RenderBox?;
          if (box == null || reduceMotion(context)) return;
          final s = box.size;
          setState(
            () => _tilt = Offset(
              (e.localPosition.dx / s.width - 0.5) * 2,
              (e.localPosition.dy / s.height - 0.5) * 2,
            ),
          );
        },
        onExit: (_) {
          if (_tilt != Offset.zero) setState(() => _tilt = Offset.zero);
        },
        child: TweenAnimationBuilder<Offset>(
          tween: Tween(end: _tilt),
          duration: const Duration(milliseconds: 200),
          builder: (context, t, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(-t.dy * 10 * math.pi / 180)
              ..rotateY(t.dx * 10 * math.pi / 180),
            child: child,
          ),
          child: Stack(
            children: [
              // Static extrusion; only the glowing face below animates.
              for (var i = layers; i >= 1; i--)
                Transform.translate(
                  offset: Offset(i * 1.6, i * 1.6),
                  child: Text(
                    widget.text,
                    style: face.copyWith(
                      color: Color.lerp(
                        M.extrudeDeep,
                        M.background,
                        i / layers,
                      ),
                    ),
                  ),
                ),
              AnimatedBuilder(
                animation: _breath,
                builder: (_, _) => Text(
                  widget.text,
                  style: face.copyWith(
                    shadows: [
                      Shadow(
                        color: M.streakOrange.withAlpha(
                          (90 + 80 * _breath.value).round(),
                        ),
                        blurRadius: 18 + 14 * _breath.value,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fade + slide-up entrance, staggered by [index].
class Enter extends StatelessWidget {
  const Enter({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + 60 * index),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c),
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
