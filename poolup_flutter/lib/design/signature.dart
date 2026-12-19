// PoolUp signature components: "your commute is a metro line".
//
// CrewLine     the crew drawn as a metro line, with the shared streak.
// StationBoard the ride PIN as split-flap station-board tiles.
// BoardTile    one empty board tile (rider PIN entry).
// TicketStub   the fuel split as a perforated ticket with a UPI stub.
// TonightCall  the night-before voice reminder, styled as an incoming call.
// ImpactStrip  compact live Hyderabad impact ticker.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';
import 'metro.dart';

// ─────────────────────────────────────────────────────────────── CrewLine

enum StationState { waiting, confirmed, checkedIn, missed }

class CrewStation {
  const CrewStation({
    required this.name,
    this.state = StationState.waiting,
    this.isDriver = false,
  });
  final String name;
  final StationState state;
  final bool isDriver;

  bool get lit =>
      state == StationState.confirmed || state == StationState.checkedIn;
}

/// The crew as a metro line: driver pickup first, one station per rider,
/// the destination last. Stations fill as people confirm or check in. The
/// shared streak sits above it, the one rule under it.
class CrewLine extends ConsumerStatefulWidget {
  const CrewLine({
    super.key,
    required this.streak,
    required this.bestStreak,
    required this.stations,
    required this.destination,
    this.arrived = false,
    this.time,
    this.footer,
  });

  final int streak;
  final int bestStreak;
  final List<CrewStation> stations;
  final String destination;
  final bool arrived;
  final String? time;
  final Widget? footer;

  @override
  ConsumerState<CrewLine> createState() => _CrewLineState();
}

class _CrewLineState extends ConsumerState<CrewLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _train = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _train.stop();
      _train.value = 0.5;
    } else if (!_train.isAnimating) {
      _train.repeat();
    }
  }

  @override
  void dispose() {
    _train.dispose();
    super.dispose();
  }

  /// Stations lit from the left without a gap; the line is drawn to there.
  int get _litRun {
    var i = 0;
    while (i < widget.stations.length && widget.stations[i].lit) {
      i++;
    }
    if (i == widget.stations.length && widget.arrived) i++;
    return i;
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.stations.length;
    final broken = widget.stations.any((s) => s.state == StationState.missed);
    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LineBullet(color: M.primary),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Text(
                  ref.t('crew_line_caps'),
                  style: AppText.sectionLabel(context),
                ),
              ),
              if (widget.time != null)
                Text(
                  widget.time!,
                  style: AppText.label(context).copyWith(
                    color: M.ink,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _CountUp(
                value: widget.streak,
                builder: (v) => ExtrudedNumber('$v', size: 64),
              ),
              const SizedBox(width: Gap.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.t('day_crew_streak_l'),
                      style: AppText.headline(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ref.t('best_shared', {
                        'best': widget.bestStreak,
                        'n': n,
                      }),
                      maxLines: 2,
                      style: AppText.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s16),
          _LineTrack(
            stations: widget.stations,
            destination: widget.destination,
            arrived: widget.arrived,
            litRun: _litRun,
            train: _train,
          ),
          const SizedBox(height: Gap.s12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.s12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: broken ? M.dangerSoft : M.streakOrangeSoft,
              borderRadius: BorderRadius.circular(Gap.s12),
            ),
            child: Row(
              children: [
                CustomPaint(
                  size: const Size(22, 14),
                  painter: _BrokenLinePainter(
                    broken ? M.danger : M.streakOrange,
                  ),
                ),
                const SizedBox(width: Gap.s8),
                Expanded(
                  child: Text(
                    ref.t('line_rule', {'n': n}),
                    style: AppText.label(context).copyWith(
                      color: M.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.footer != null) ...[
            const SizedBox(height: Gap.s16),
            widget.footer!,
          ],
        ],
      ),
    );
  }
}

/// Small rounded square in the line colour, like a metro line bullet.
class _LineBullet extends StatelessWidget {
  const _LineBullet({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

/// Glyph for the rule: a line with a gap in it.
class _BrokenLinePainter extends CustomPainter {
  _BrokenLinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final y = s.height / 2;
    canvas.drawLine(Offset(1.5, y), Offset(s.width * 0.38, y), p);
    canvas.drawLine(Offset(s.width * 0.62, y), Offset(s.width - 1.5, y), p);
    canvas.drawLine(
      Offset(s.width * 0.44, y + 4),
      Offset(s.width * 0.56, y - 4),
      p..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_BrokenLinePainter o) => o.color != color;
}

class _LineTrack extends ConsumerWidget {
  const _LineTrack({
    required this.stations,
    required this.destination,
    required this.arrived,
    required this.litRun,
    required this.train,
  });

  final List<CrewStation> stations;
  final String destination;
  final bool arrived;
  final int litRun;
  final Animation<double> train;

  static const _d = 36.0; // station diameter
  static const _y = _d / 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = stations.length + 1;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final slot = w / total;
        double xOf(int i) => slot * i + slot / 2;
        final litTo = litRun <= 0 ? 0 : (litRun - 1).clamp(0, total - 1);
        return SizedBox(
          height: _d + 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: xOf(litTo)),
                  duration: Motion.slow,
                  curve: Motion.curve,
                  builder: (_, litX, _) => AnimatedBuilder(
                    animation: train,
                    builder: (_, _) => CustomPaint(
                      painter: _TrackPainter(
                        x0: xOf(0),
                        x1: xOf(total - 1),
                        litX: litX,
                        y: _y,
                        t: train.value,
                        track: M.isDark ? M.raised : M.border,
                        lit: M.primary,
                        trainColor: M.ink,
                        trainWindow: M.card,
                      ),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < total; i++)
                Positioned(
                  left: xOf(i) - slot / 2,
                  width: slot,
                  top: 0,
                  child: i < stations.length
                      ? _StationView(station: stations[i], d: _d)
                      : _TerminalView(
                          name: destination,
                          reached: arrived,
                          d: _d,
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.x0,
    required this.x1,
    required this.litX,
    required this.y,
    required this.t,
    required this.track,
    required this.lit,
    required this.trainColor,
    required this.trainWindow,
  });
  final double x0, x1, litX, y, t;
  final Color track, lit, trainColor, trainWindow;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x0, y), Offset(x1, y), p..color = track);
    if (litX > x0) {
      canvas.drawLine(Offset(x0, y), Offset(litX, y), p..color = lit);
    }
    // Train: eases between pickup and drop, rests a moment at each end.
    final phase = (t * 2) % 2;
    final leg = phase < 1 ? phase : 2 - phase;
    final eased = Curves.easeInOutCubic.transform(
      ((leg - 0.08) / 0.84).clamp(0.0, 1.0),
    );
    final cx = x0 + (x1 - x0) * eased;
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, y), width: 22, height: 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(r.inflate(2), Paint()..color = trainWindow);
    canvas.drawRRect(r, Paint()..color = trainColor);
    final win = Paint()..color = trainWindow;
    for (final dx in [-5.0, 0.0, 5.0]) {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cx + dx, y), width: 2.5, height: 3),
        win,
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter o) =>
      o.t != t || o.litX != litX || o.lit != lit || o.track != track;
}

class _StationView extends ConsumerWidget {
  const _StationView({required this.station, required this.d});
  final CrewStation station;
  final double d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = station;
    final missed = s.state == StationState.missed;
    final fill = missed
        ? M.dangerSoft
        : s.lit
        ? M.primary
        : M.card;
    final ring = missed
        ? M.danger
        : s.lit
        ? M.primary
        : M.isDark
        ? M.muted
        : M.border;
    final fg = missed
        ? M.danger
        : s.lit
        ? M.onPrimary
        : M.secondary;
    final sub = s.isDriver
        ? ref.t('st_driver')
        : switch (s.state) {
            StationState.checkedIn => ref.t('st_checked'),
            StationState.confirmed => ref.t('st_in'),
            StationState.missed => ref.t('st_missed'),
            StationState.waiting => ref.t('st_waiting'),
          };
    return Column(
      children: [
        AnimatedContainer(
          duration: Motion.slow,
          curve: Motion.curve,
          width: d,
          height: d,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: ring, width: 2.5),
          ),
          child: s.isDriver
              ? Icon(Icons.directions_car_filled_rounded, size: 18, color: fg)
              : Text(
                  AvatarInitials.initialsOf(s.name),
                  style: AppText.label(context).copyWith(
                    fontSize: 12,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          s.name.split(' ').first,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption(context).copyWith(
            color: M.ink,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption(context).copyWith(
            fontSize: 11,
            height: 1.2,
            color: missed
                ? M.danger
                : s.lit
                ? M.primaryInk
                : M.muted,
          ),
        ),
      ],
    );
  }
}

class _TerminalView extends ConsumerWidget {
  const _TerminalView({
    required this.name,
    required this.reached,
    required this.d,
  });
  final String name;
  final bool reached;
  final double d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        AnimatedContainer(
          duration: Motion.slow,
          curve: Motion.curve,
          width: d,
          height: d,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: reached ? M.primary : M.ink,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.flag_rounded,
            size: 18,
            color: reached ? M.onPrimary : M.card,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption(context).copyWith(
            color: M.ink,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        Text(
          ref.t('st_drop'),
          maxLines: 1,
          style: AppText.caption(context).copyWith(fontSize: 11, height: 1.2),
        ),
      ],
    );
  }
}

/// Counts an int up once from 0 (800 ms), then follows changes.
class _CountUp extends StatelessWidget {
  const _CountUp({required this.value, required this.builder});
  final int value;
  final Widget Function(int v) builder;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return builder(value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Motion.curve,
      builder: (_, v, _) => builder(v.round()),
    );
  }
}

// ─────────────────────────────────────────────────────────── StationBoard

Color get _boardTop =>
    M.isDark ? const Color(0xFF0E121A) : const Color(0xFF1C2029);
Color get _boardBottom =>
    M.isDark ? const Color(0xFF0A0D14) : const Color(0xFF15181F);
const _boardInk = Color(0xFFF4F1EA);

TextStyle _boardDigit(double h) =>
    AppText.heroNumber(size: h * 0.5, color: _boardInk).copyWith(height: 1);

/// The ride PIN as split-flap station-board tiles. Flips into place once.
class StationBoard extends StatefulWidget {
  const StationBoard({super.key, required this.pin, this.height = 76});
  final String pin;
  final double height;

  @override
  State<StationBoard> createState() => _StationBoardState();
}

class _StationBoardState extends State<StationBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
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
  void didUpdateWidget(StationBoard old) {
    super.didUpdateWidget(old);
    if (old.pin != widget.pin && !reduceMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final digits = widget.pin.padRight(4).split('').take(4).toList();
    return Semantics(
      label: 'Ride PIN ${widget.pin.split('').join(' ')}',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: Gap.s8),
                Expanded(child: _flapFor(i, digits[i])),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _flapFor(int i, String ch) {
    final target = int.tryParse(ch);
    if (target == null) return _Flap(a: ch, b: ch, f: 1, h: widget.height);
    const flips = 5;
    final start = i * 0.1;
    final p = ((_c.value - start) / 0.7).clamp(0.0, 1.0);
    final s = Curves.easeOut.transform(p) * flips;
    final k = s.floor();
    if (k >= flips) {
      return _Flap(a: ch, b: ch, f: 1, h: widget.height);
    }
    String dig(int j) => '${(target + j - flips + 10) % 10}';
    return _Flap(a: dig(k), b: dig(k + 1), f: s - k, h: widget.height);
  }
}

/// One split-flap tile showing a flip from [a] to [b] at fraction [f].
class _Flap extends StatelessWidget {
  const _Flap({
    required this.a,
    required this.b,
    required this.f,
    required this.h,
  });
  final String a, b;
  final double f, h;

  Widget _half(String ch, bool top) => ClipRect(
    child: Align(
      alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
      heightFactor: 0.5,
      child: _face(ch),
    ),
  );

  Widget _face(String ch) => Container(
    height: h,
    alignment: Alignment.center,
    child: Text(ch, style: _boardDigit(h)),
  );

  @override
  Widget build(BuildContext context) {
    final settled = f >= 1 || a == b;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: h,
        child: Stack(
          children: [
            Column(
              children: [
                Container(color: _boardTop, height: h / 2),
                Container(color: _boardBottom, height: h / 2),
              ],
            ),
            Column(
              children: [
                _half(settled ? b : b, true),
                _half(settled ? b : a, false),
              ],
            ),
            if (!settled && f < 0.5)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: h / 2,
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.004)
                    ..rotateX(-f * math.pi),
                  child: Container(
                    color: _boardTop,
                    child: _half(a, true),
                  ),
                ),
              ),
            if (!settled && f >= 0.5)
              Positioned(
                top: h / 2,
                left: 0,
                right: 0,
                height: h / 2,
                child: Transform(
                  alignment: Alignment.topCenter,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.004)
                    ..rotateX((1 - f) * math.pi),
                  child: Container(
                    color: _boardBottom,
                    child: _half(b, false),
                  ),
                ),
              ),
            const _BoardSeam(),
          ],
        ),
      ),
    );
  }
}

/// The split line across the middle of a board tile, with two hinge pins.
class _BoardSeam extends StatelessWidget {
  const _BoardSeam();

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Center(
      child: Row(
        children: [
          Container(width: 4, height: 10, color: const Color(0xFF3A404D)),
          Expanded(
            child: Container(height: 1.5, color: const Color(0xFF05070B)),
          ),
          Container(width: 4, height: 10, color: const Color(0xFF3A404D)),
        ],
      ),
    ),
  );
}

/// One board tile for entering a digit (wrap a TextField). Same look as
/// [StationBoard]; an outline marks focus or an error.
class BoardTile extends StatelessWidget {
  const BoardTile({
    super.key,
    required this.child,
    this.height = 72,
    this.outline,
  });
  final Widget child;
  final double height;
  final Color? outline;

  /// Style for the digit inside a tile.
  static TextStyle digitStyle(double height) => _boardDigit(height);

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.medium,
    curve: Motion.curve,
    height: height,
    padding: const EdgeInsets.all(1.5),
    decoration: BoxDecoration(
      color: outline ?? Colors.transparent,
      borderRadius: BorderRadius.circular(11.5),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(child: Container(color: _boardTop)),
              Expanded(child: Container(color: _boardBottom)),
            ],
          ),
          const _BoardSeam(),
          Positioned.fill(child: Center(child: child)),
        ],
      ),
    ),
  );
}

// ───────────────────────────────────────────────────────────── TicketStub

/// Rounded rectangle with half-circle punches cut into the left and right
/// edges at the top and/or bottom, so two parts meet at a tear line.
class _TicketShape extends ShapeBorder {
  const _TicketShape({
    this.notchTop = false,
    this.notchBottom = false,
    this.color = Colors.transparent,
  });
  final bool notchTop, notchBottom;
  final Color color;

  static const _r = 18.0;
  static const _notch = 11.0;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  Path _path(Rect rect) {
    final rr = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(notchTop ? 0 : _r),
      topRight: Radius.circular(notchTop ? 0 : _r),
      bottomLeft: Radius.circular(notchBottom ? 0 : _r),
      bottomRight: Radius.circular(notchBottom ? 0 : _r),
    );
    var p = Path()..addRRect(rr);
    final cut = Path();
    if (notchTop) {
      cut
        ..addOval(Rect.fromCircle(center: rect.topLeft, radius: _notch))
        ..addOval(Rect.fromCircle(center: rect.topRight, radius: _notch));
    }
    if (notchBottom) {
      cut
        ..addOval(Rect.fromCircle(center: rect.bottomLeft, radius: _notch))
        ..addOval(Rect.fromCircle(center: rect.bottomRight, radius: _notch));
    }
    if (notchTop || notchBottom) {
      p = Path.combine(PathOperation.difference, p, cut);
    }
    return p;
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      _path(rect.deflate(0.5)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

class _TearLine extends StatelessWidget {
  const _TearLine();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: CustomPaint(painter: _DashPainter(M.isDark ? M.muted : M.border)),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (double x = 16; x < size.width - 16; x += 9) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 4, 0.5), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter o) => o.color != color;
}

enum TicketState { preview, unpaid, pending, settled, disputed }

/// The fuel split as a perforated ticket: route, breakdown and the rider's
/// fuel share on top; the UPI stub below the tear line.
class TicketStub extends ConsumerWidget {
  const TicketStub({
    super.key,
    required this.share,
    required this.payee,
    required this.from,
    required this.to,
    required this.people,
    required this.rows,
    this.state = TicketState.unpaid,
    this.upiLink,
    this.dateLabel,
    this.shareLabel,
    this.topTarget,
  });

  final double share;
  final String payee;
  final String from, to;
  final int people;
  final List<(String, String)> rows;
  final TicketState state;
  final String? upiLink;
  final String? dateLabel;

  /// Overrides "Your fuel share" (e.g. "Each rider pays").
  final String? shareLabel;

  /// Wraps the top half (used to mark it for the guided tour).
  final Widget Function(Widget child)? topTarget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final border = M.isDark ? M.border : M.cardBorder;
    final shadows = M.isDark ? <BoxShadow>[] : M.cardShadow;
    final top = Container(
      decoration: ShapeDecoration(
        color: M.card,
        shadows: shadows,
        shape: _TicketShape(notchBottom: true, color: border),
      ),
      padding: const EdgeInsets.fromLTRB(Gap.s16, Gap.s16, Gap.s16, Gap.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PoolUpMark(size: 28),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.t('fuel_share_caps'),
                      style: AppText.sectionLabel(context),
                    ),
                    if (dateLabel != null)
                      Text(dateLabel!, style: AppText.caption(context)),
                  ],
                ),
              ),
              _stateChip(ref),
            ],
          ),
          const SizedBox(height: Gap.s16),
          Row(
            children: [
              Expanded(
                child: _Stop(caps: ref.t('f_from_caps'), name: from),
              ),
              const SizedBox(
                width: 56,
                height: 14,
                child: CustomPaint(painter: _MiniLinePainter()),
              ),
              Expanded(
                child: _Stop(caps: ref.t('f_to_caps'), name: to, end: true),
              ),
            ],
          ),
          const SizedBox(height: Gap.s16),
          for (final (k, v) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      k,
                      style: AppText.label(context).copyWith(
                        color: M.secondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    v,
                    style: AppText.label(context).copyWith(
                      color: M.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Gap.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shareLabel ?? ref.t('your_fuel_share'),
                      style: AppText.label(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ref.t('split_ways', {'n': people}),
                      style: AppText.caption(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.s12),
              Text(
                '₹${share.round()}',
                style: AppText.heroNumber(size: 40, color: M.ink),
              ),
            ],
          ),
        ],
      ),
    );
    final stub = Container(
      decoration: ShapeDecoration(
        color: M.card,
        shadows: shadows,
        shape: _TicketShape(notchTop: true, color: border),
      ),
      padding: const EdgeInsets.all(Gap.s16),
      child: _stubBody(context, ref),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        topTarget == null ? top : topTarget!(top),
        Stack(
          children: [
            stub,
            const Positioned(left: 0, right: 0, top: 0, child: _TearLine()),
          ],
        ),
      ],
    );
  }

  Widget _stateChip(WidgetRef ref) => switch (state) {
    TicketState.preview => StatusChip(ref.t('f_after_drop'), color: M.secondary),
    TicketState.unpaid => StatusChip(ref.t('unpaid'), color: M.streakOrange),
    TicketState.pending => StatusChip(ref.t('awaiting_driver'), color: M.info),
    TicketState.settled => StatusChip(
      ref.t('settled'),
      color: M.primaryInk,
      icon: Icons.check_rounded,
    ),
    TicketState.disputed => StatusChip(ref.t('disputed'), color: M.danger),
  };

  Widget _stubBody(BuildContext context, WidgetRef ref) {
    final amount = '₹${share.toStringAsFixed(2)}';
    final Widget left;
    final String title, body;
    if (state == TicketState.settled) {
      left = const _SettledStamp();
      title = ref.t('settled_upi');
      body = ref.t('f_body_settled', {'amount': amount, 'name': payee});
    } else if (upiLink != null && upiLink!.isNotEmpty) {
      left = Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFECECE6)),
        ),
        child: QrImageView(
          data: upiLink!,
          size: 92,
          padding: EdgeInsets.zero,
          backgroundColor: Colors.white,
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Color(0xFF0B0D12),
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Color(0xFF0B0D12),
          ),
        ),
      );
      title = ref.t('scan_upi');
      body = ref.t('f_body_scan', {'amount': amount, 'name': payee});
    } else {
      left = Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: M.raised,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.qr_code_2_rounded, color: M.muted, size: 34),
      );
      title = ref.t('qr_at_drop');
      body = ref.t('f_body_drop', {'name': payee});
    }
    return Row(
      children: [
        left,
        const SizedBox(width: Gap.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.headline(context)),
              const SizedBox(height: Gap.s4),
              Text(body, style: AppText.caption(context)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({required this.caps, required this.name, this.end = false});
  final String caps, name;
  final bool end;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(caps, style: AppText.sectionLabel(context)),
      const SizedBox(height: 2),
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.headline(context),
      ),
    ],
  );
}

class _MiniLinePainter extends CustomPainter {
  const _MiniLinePainter();

  @override
  void paint(Canvas canvas, Size s) {
    final y = s.height / 2;
    final p = Paint()
      ..color = M.primary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(6, y), Offset(s.width - 6, y), p);
    for (final x in [6.0, s.width / 2, s.width - 6]) {
      canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = M.card);
      canvas.drawCircle(
        Offset(x, y),
        4,
        Paint()
          ..color = M.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_MiniLinePainter o) => true;
}

class _SettledStamp extends StatelessWidget {
  const _SettledStamp();

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.14,
    child: Container(
      width: 76,
      height: 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: M.primaryInk, width: 2),
      ),
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: M.primaryInk, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, color: M.primaryInk, size: 20),
            Text(
              'UPI PAID',
              style: AppText.sectionLabel(
                context,
              ).copyWith(color: M.primaryInk, fontSize: 9),
            ),
          ],
        ),
      ),
    ),
  );
}

// ──────────────────────────────────────────────────────────── TonightCall

/// The night-before voice reminder, styled as an incoming call.
/// Presentational: the caller owns the language, playback and transcript.
class TonightCall extends ConsumerWidget {
  const TonightCall({
    super.key,
    required this.lang,
    required this.onLang,
    required this.onPlay,
    this.busy = false,
    this.transcript,
  });

  final String lang;
  final ValueChanged<String> onLang;
  final VoidCallback? onPlay;
  final bool busy;
  final String? transcript;

  static const _langs = [
    ('te', 'తెలుగు'),
    ('hi', 'हिंदी'),
    ('en', 'English'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: M.raised,
                  border: Border.all(color: M.cardBorder),
                ),
                child: const PoolUpMark(size: 30),
              ),
              const SizedBox(width: Gap.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.t('tonight_caps'),
                      style: AppText.sectionLabel(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ref.t('poolup_calls'),
                      style: AppText.headline(context),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: ref.t('f_play_tonight'),
                child: PressScale(
                  onTap: busy ? null : onPlay,
                  child: AnimatedContainer(
                    duration: Motion.medium,
                    curve: Motion.curve,
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: M.primary,
                      shape: BoxShape.circle,
                    ),
                    child: busy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: M.onPrimary,
                            ),
                          )
                        : Icon(
                            Icons.call_rounded,
                            color: M.onPrimary,
                            size: 24,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s8),
          Text(ref.t('call_body'), style: AppText.caption(context)),
          const SizedBox(height: Gap.s12),
          Row(
            children: [
              for (final (code, label) in _langs) ...[
                Expanded(
                  child: _LangPill(
                    label: label,
                    code: code.toUpperCase(),
                    selected: lang == code,
                    onTap: () => onLang(code),
                  ),
                ),
                if (code != 'en') const SizedBox(width: Gap.s8),
              ],
            ],
          ),
          AnimatedSize(
            duration: Motion.slow,
            curve: Motion.curve,
            alignment: Alignment.topCenter,
            child: transcript == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: Gap.s12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(Gap.s12),
                      decoration: BoxDecoration(
                        color: M.raised,
                        borderRadius: BorderRadius.circular(Gap.s12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _Waveform(),
                          const SizedBox(width: Gap.s12),
                          Expanded(
                            child: Text(
                              transcript!,
                              style: AppText.label(
                                context,
                              ).copyWith(color: M.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });
  final String label, code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.curve,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? M.ink : M.card,
          borderRadius: BorderRadius.circular(Gap.s12),
          border: Border.all(color: selected ? M.ink : M.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              style: AppText.label(context).copyWith(
                color: selected ? M.card : M.ink,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            Text(
              code,
              style: AppText.caption(context).copyWith(
                fontSize: 10,
                height: 1.1,
                color: selected ? M.card.withValues(alpha: 0.7) : M.muted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Waveform extends StatelessWidget {
  const _Waveform();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 22,
    height: 18,
    child: CustomPaint(painter: _WavePainter(M.primaryInk)),
  );
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    const hs = [0.35, 0.75, 1.0, 0.55, 0.8];
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < hs.length; i++) {
      final x = 2 + i * (s.width - 4) / (hs.length - 1);
      final h = s.height * hs[i] / 2;
      canvas.drawLine(
        Offset(x, s.height / 2 - h),
        Offset(x, s.height / 2 + h),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter o) => o.color != color;
}

// ──────────────────────────────────────────────────────────── ImpactStrip

String groupDigits(num n) => n.round().toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => ',',
);

/// Compact live Hyderabad impact ticker. Numbers count up once.
class ImpactStrip extends ConsumerWidget {
  const ImpactStrip({
    super.key,
    required this.rupees,
    required this.co2Kg,
    required this.carsOff,
    this.rides,
    this.onTap,
  });

  final double rupees, co2Kg, carsOff;
  final int? rides;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget cell(double v, String Function(double) fmt, String label) =>
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: reduceMotion(context)
                    ? Text(fmt(v), style: _num(context))
                    : TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: v),
                        duration: const Duration(milliseconds: 1200),
                        curve: Motion.curve,
                        builder: (_, x, _) =>
                            Text(fmt(x), style: _num(context)),
                      ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                style: AppText.caption(context).copyWith(height: 1.25),
              ),
            ],
          ),
        );
    Widget rule() => Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: Gap.s12),
      color: M.cardBorder,
    );
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(Gap.s16, Gap.s12, Gap.s12, Gap.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: M.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Text(
                  ref.t('live_impact_caps'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sectionLabel(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: M.cardBorder),
                ),
                child: Text(
                  'SDG 11',
                  style: AppText.sectionLabel(
                    context,
                  ).copyWith(color: M.ink, fontSize: 10),
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: M.muted, size: 20),
            ],
          ),
          const SizedBox(height: Gap.s12),
          Row(
            children: [
              cell(rupees, (x) => '₹${groupDigits(x)}', ref.t('imp_saved')),
              rule(),
              cell(co2Kg, (x) => groupDigits(x), ref.t('imp_co2')),
              rule(),
              cell(carsOff, (x) => x.toStringAsFixed(1), ref.t('imp_cars')),
            ],
          ),
        ],
      ),
    );
  }

  static TextStyle _num(BuildContext context) =>
      AppText.title(context).copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
