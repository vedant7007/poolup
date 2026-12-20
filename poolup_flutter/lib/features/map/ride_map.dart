import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../../theme/app_theme.dart';
import '../../l10n/locale_provider.dart';

/// Map base style. Satellite is the default and the most "real" look.
enum RideMapStyle { satellite, streets }

enum RideMapStopKind { pickup, start, destination }

/// A stop on the route: pickup (initials), start or destination.
class RideMapStop {
  const RideMapStop({
    required this.point,
    required this.label,
    this.kind = RideMapStopKind.pickup,
  });

  final LatLng point;

  /// Initials for pickups (2 letters), short tag for start/destination.
  final String label;
  final RideMapStopKind kind;
}

const Color _lime = Color(0xFFC6FF3D);
const Color _night = Color(0xFF0A0D14);
const String _esri = 'https://server.arcgisonline.com/ArcGIS/rest/services';

/// Photoreal live ride map: Esri satellite imagery with road and place labels,
/// lime route (done part solid, ahead part dashed), stop discs, a painted
/// top-down car rotated to heading, optional pulsing live user dot,
/// smooth camera follow and an ETA chip.
///
/// Sizes to its parent; clip radius defaults to 20 so it sits inside cards.
class RideMap extends StatefulWidget {
  const RideMap({
    super.key,
    required this.route,
    this.stops = const [],
    this.progress,
    this.carPosition,
    this.userPosition,
    this.follow = false,
    this.live = false,
    this.liveLoop = const Duration(seconds: 40),
    this.totalDuration,
    this.showEta = true,
    this.showStyleToggle = true,
    this.interactive = true,
    this.initialStyle = RideMapStyle.satellite,
    this.followZoom = 16.2,
    this.borderRadius = 20,
  });

  /// Route polyline, start to destination.
  final List<LatLng> route;
  final List<RideMapStop> stops;

  /// Car progress along [route], 0..1. Ignored when [live] is true.
  final double? progress;

  /// Explicit car position (for example a GPS fix). Takes priority over
  /// [progress]; it is snapped to the route to split done / ahead.
  final LatLng? carPosition;

  /// Optional pulsing "you are here" dot.
  final LatLng? userPosition;

  /// Keep the camera centred on the car.
  final bool follow;

  /// Demo mode: the car drives the route in [liveLoop] and loops.
  final bool live;
  final Duration liveLoop;

  /// Real trip duration, used for the ETA chip. Defaults to 30 km/h average.
  final Duration? totalDuration;
  final bool showEta;
  final bool showStyleToggle;
  final bool interactive;
  final RideMapStyle initialStyle;
  final double followZoom;
  final double borderRadius;

  @override
  State<RideMap> createState() => _RideMapState();
}

class _RideMapState extends State<RideMap> with TickerProviderStateMixin {
  final MapController _map = MapController();
  late final AnimationController _drive;
  late final AnimationController _pulse;
  AnimationController? _camAnim;
  final ValueNotifier<double> _p = ValueNotifier(0);
  late List<double> _cum; // cumulative metres per route point
  late RideMapStyle _style = widget.initialStyle;
  bool _ready = false;
  bool _userMoved = false;

  @override
  void initState() {
    super.initState();
    _computeCum();
    _drive = AnimationController(vsync: this, duration: widget.liveLoop)
      ..addListener(_onDriveTick);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _p.value = _targetProgress();
    if (widget.live) _drive.repeat();
  }

  @override
  void didUpdateWidget(covariant RideMap old) {
    super.didUpdateWidget(old);
    if (!identical(old.route, widget.route)) _computeCum();
    if (widget.liveLoop != old.liveLoop) _drive.duration = widget.liveLoop;
    if (widget.live && !_drive.isAnimating) _drive.repeat();
    if (!widget.live && _drive.isAnimating) _drive.stop();
    if (!widget.live) {
      final t = _targetProgress();
      if (t != _p.value) {
        _p.value = t;
        if (widget.follow && !_userMoved) _animateCamera(_pointAt(t));
      }
    }
  }

  @override
  void dispose() {
    _drive.dispose();
    _pulse.dispose();
    _camAnim?.dispose();
    _p.dispose();
    super.dispose();
  }

  // ---------- geometry ----------

  static const Distance _dist = Distance();

  void _computeCum() {
    _cum = List<double>.filled(widget.route.length, 0);
    for (var i = 1; i < widget.route.length; i++) {
      _cum[i] = _cum[i - 1] +
          _dist.as(LengthUnit.Meter, widget.route[i - 1], widget.route[i]);
    }
  }

  double get _totalM => _cum.isEmpty ? 0 : _cum.last;

  double _targetProgress() {
    if (widget.carPosition != null) return _snap(widget.carPosition!);
    return (widget.progress ?? 0).clamp(0.0, 1.0);
  }

  /// Closest route vertex to [p], as progress 0..1.
  double _snap(LatLng p) {
    if (widget.route.length < 2 || _totalM == 0) return 0;
    var best = 0;
    var bestD = double.infinity;
    for (var i = 0; i < widget.route.length; i++) {
      final d = _dist.as(LengthUnit.Meter, p, widget.route[i]);
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return _cum[best] / _totalM;
  }

  int _segIndex(double m) {
    var lo = 0, hi = _cum.length - 1;
    while (lo < hi - 1) {
      final mid = (lo + hi) >> 1;
      if (_cum[mid] <= m) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  LatLng _pointAt(double t) {
    final r = widget.route;
    if (r.isEmpty) return const LatLng(17.385, 78.4867);
    if (r.length == 1 || _totalM == 0) return r.first;
    final m = t.clamp(0.0, 1.0) * _totalM;
    final i = _segIndex(m);
    final segLen = _cum[i + 1] - _cum[i];
    final f = segLen == 0 ? 0.0 : (m - _cum[i]) / segLen;
    return LatLng(
      r[i].latitude + (r[i + 1].latitude - r[i].latitude) * f,
      r[i].longitude + (r[i + 1].longitude - r[i].longitude) * f,
    );
  }

  /// Heading in radians (0 = north, clockwise), smoothed by looking
  /// 25 m behind and ahead of the car.
  double _headingAt(double t) {
    if (_totalM == 0) return 0;
    final dt = 25 / _totalM;
    var a = _pointAt(t - dt), b = _pointAt(t + dt);
    if (a == b) {
      a = _pointAt(t - 2 * dt);
      b = _pointAt(t + 2 * dt);
    }
    final dLat = b.latitude - a.latitude;
    final dLng =
        (b.longitude - a.longitude) * math.cos(a.latitude * math.pi / 180);
    return math.atan2(dLng, dLat);
  }

  // ---------- camera ----------

  void _onDriveTick() {
    _p.value = _drive.value;
    if (!_ready || !widget.follow || _userMoved) return;
    // Per-frame critically damped follow: smooth, no jitter.
    final car = _pointAt(_p.value);
    final cam = _map.camera;
    const k = 0.12;
    _map.move(
      LatLng(
        cam.center.latitude + (car.latitude - cam.center.latitude) * k,
        cam.center.longitude + (car.longitude - cam.center.longitude) * k,
      ),
      cam.zoom + (widget.followZoom - cam.zoom) * k,
    );
  }

  void _animateCamera(LatLng to, {double? zoom}) {
    if (!_ready) return;
    _camAnim?.dispose();
    final from = _map.camera.center;
    final z0 = _map.camera.zoom;
    final z1 = zoom ?? (widget.follow ? widget.followZoom : z0);
    final c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    final curve = CurvedAnimation(parent: c, curve: Curves.easeOutCubic);
    c.addListener(() {
      final v = curve.value;
      _map.move(
        LatLng(
          from.latitude + (to.latitude - from.latitude) * v,
          from.longitude + (to.longitude - from.longitude) * v,
        ),
        z0 + (z1 - z0) * v,
      );
    });
    _camAnim = c;
    c.forward();
  }

  void _recenter() {
    setState(() => _userMoved = false);
    if (widget.follow) {
      _animateCamera(_pointAt(_p.value), zoom: widget.followZoom);
    } else {
      _map.fitCamera(_fit());
    }
  }

  CameraFit _fit() => CameraFit.bounds(
        maxZoom: 16,
        bounds: LatLngBounds.fromPoints(
          widget.route.length >= 2
              ? widget.route
              : [const LatLng(17.38, 78.48), const LatLng(17.39, 78.49)],
        ),
        padding: widget.showEta
            ? const EdgeInsets.fromLTRB(28, 60, 28, 28)
            : const EdgeInsets.all(24),
      );

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final follow = widget.follow;
    final start = _pointAt(_p.value);
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: start,
                initialZoom: widget.followZoom,
                initialCameraFit: follow ? null : _fit(),
                minZoom: 10,
                maxZoom: 19,
                backgroundColor: const Color(0xFF2A3326),
                backgroundGridOptions: null,
                onMapReady: () => _ready = true,
                onPositionChanged: (_, hasGesture) {
                  if (hasGesture && !_userMoved) {
                    setState(() => _userMoved = true);
                  }
                },
                interactionOptions: InteractionOptions(
                  flags: widget.interactive
                      ? InteractiveFlag.all & ~InteractiveFlag.rotate
                      : InteractiveFlag.none,
                ),
              ),
              children: [
                ..._baseLayers(),
                ValueListenableBuilder<double>(
                  valueListenable: _p,
                  builder: (_, t, _) => _routeLayer(t),
                ),
                MarkerLayer(markers: [
                  for (final s in widget.stops)
                    Marker(
                      point: s.point,
                      width: 48,
                      height: 34,
                      child: _StopDisc(stop: s),
                    ),
                  if (widget.userPosition != null)
                    Marker(
                      point: widget.userPosition!,
                      width: 64,
                      height: 64,
                      child: _PulseDot(anim: _pulse),
                    ),
                ]),
                ValueListenableBuilder<double>(
                  valueListenable: _p,
                  builder: (_, t, _) => MarkerLayer(markers: [
                    Marker(
                      point: _pointAt(t),
                      width: 56,
                      height: 56,
                      child: Transform.rotate(
                        angle: _headingAt(t),
                        child: const CustomPaint(painter: _CarPainter()),
                      ),
                    ),
                  ]),
                ),
                SimpleAttributionWidget(
                  alignment: Alignment.bottomLeft,
                  backgroundColor: Colors.black.withValues(alpha: 0.35),
                  source: Text(
                    _style == RideMapStyle.satellite
                        ? 'Imagery: Esri, Maxar, Earthstar Geographics'
                        : 'Map: Esri, HERE, Garmin, OpenStreetMap',
                    style: const TextStyle(fontSize: 9, color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          if (widget.showEta)
            Positioned(
              top: 12,
              left: 12,
              child: ValueListenableBuilder<double>(
                valueListenable: _p,
                builder: (_, t, _) => _EtaChip(
                  metersLeft: _totalM * (1 - t),
                  secondsLeft: (widget.totalDuration?.inSeconds ??
                          (_totalM / 8.33)) *
                      (1 - t),
                  live: widget.live || widget.carPosition != null,
                ),
              ),
            ),
          Positioned(
            top: 12,
            right: 12,
            child: Column(
              children: [
                if (widget.showStyleToggle)
                  _GlassButton(
                    icon: _style == RideMapStyle.satellite
                        ? Icons.map_outlined
                        : Icons.satellite_alt_outlined,
                    tooltip: _style == RideMapStyle.satellite
                        ? 'Map view'
                        : 'Satellite view',
                    onTap: () => setState(() => _style =
                        _style == RideMapStyle.satellite
                            ? RideMapStyle.streets
                            : RideMapStyle.satellite),
                  ),
                if (_userMoved) ...[
                  const SizedBox(height: 8),
                  _GlassButton(
                    icon: Icons.my_location_rounded,
                    tooltip: tr('mq_recenter', ProviderScope.containerOf(context).read(langProvider)),
                    onTap: _recenter,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _baseLayers() {
    const ua = 'app.poolup';
    if (_style == RideMapStyle.streets) {
      return [
        TileLayer(
          key: const ValueKey('streets'),
          urlTemplate: '$_esri/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: ua,
          maxNativeZoom: 19,
        ),
      ];
    }
    return [
      TileLayer(
        key: const ValueKey('sat'),
        urlTemplate: '$_esri/World_Imagery/MapServer/tile/{z}/{y}/{x}',
        userAgentPackageName: ua,
        maxNativeZoom: 18,
      ),
      TileLayer(
        key: const ValueKey('roads'),
        urlTemplate:
            '$_esri/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
        userAgentPackageName: ua,
        maxNativeZoom: 18,
      ),
      TileLayer(
        key: const ValueKey('places'),
        urlTemplate:
            '$_esri/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
        userAgentPackageName: ua,
        maxNativeZoom: 18,
      ),
    ];
  }

  Widget _routeLayer(double t) {
    final r = widget.route;
    if (r.length < 2) return const SizedBox.shrink();
    final m = t * _totalM;
    final i = _segIndex(m);
    final car = _pointAt(t);
    final done = [...r.sublist(0, i + 1), car];
    final ahead = [car, ...r.sublist(i + 1)];
    return PolylineLayer(
      polylines: [
        // Ahead: casing + lighter dashed lime.
        Polyline(
          points: ahead,
          strokeWidth: 7,
          color: _night.withValues(alpha: 0.55),
        ),
        Polyline(
          points: ahead,
          strokeWidth: 4,
          color: _lime.withValues(alpha: 0.85),
          pattern: StrokePattern.dashed(segments: [10, 7]),
        ),
        // Done: solid lime with dark casing.
        if (done.length >= 2)
          Polyline(
            points: done,
            strokeWidth: 6,
            color: _lime,
            borderColor: _night.withValues(alpha: 0.8),
            borderStrokeWidth: 2.5,
          ),
      ],
    );
  }
}

// ---------- overlay widgets ----------

class _EtaChip extends StatelessWidget {
  const _EtaChip({
    required this.metersLeft,
    required this.secondsLeft,
    required this.live,
  });

  final double metersLeft;
  final double secondsLeft;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final km = (metersLeft / 1000).toStringAsFixed(1);
    final min = math.max(1, (secondsLeft / 60).ceil());
    final arrived = metersLeft < 30;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _night.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: _lime, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            arrived ? 'Arrived' : '$km km left, $min min',
            style: AppText.label(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _night.withValues(alpha: 0.78),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _StopDisc extends StatelessWidget {
  const _StopDisc({required this.stop});
  final RideMapStop stop;

  @override
  Widget build(BuildContext context) {
    final dest = stop.kind == RideMapStopKind.destination;
    final start = stop.kind == RideMapStopKind.start;
    final fill = dest ? _lime : (start ? _night : Colors.white);
    final ink = start ? Colors.white : _night;
    return Center(
      child: Container(
        constraints: const BoxConstraints(minWidth: 28),
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: dest ? _night : _lime, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          stop.label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: ink,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot({required this.anim});
  final Animation<double> anim;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, _) {
        final v = Curves.easeOut.transform(anim.value);
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 16 + 46 * v,
              height: 16 + 46 * v,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF38BDF8).withValues(alpha: 0.35 * (1 - v)),
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0284C7),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Top-down car, nose pointing up (north). Drawn in a 56x56 box.
class _CarPainter extends CustomPainter {
  const _CarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    const w = 20.0, h = 38.0;
    final body = RRect.fromRectAndCorners(
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
      topLeft: const Radius.circular(9),
      topRight: const Radius.circular(9),
      bottomLeft: const Radius.circular(7),
      bottomRight: const Radius.circular(7),
    );

    // Soft ground shadow, offset down-right.
    canvas.drawRRect(
      body.shift(const Offset(2.5, 3.5)).inflate(1.5),
      Paint()
        ..color = const Color(0x8C000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Lime halo so the car pops on busy imagery.
    canvas.drawRRect(
      body.inflate(2.2),
      Paint()..color = _lime,
    );

    // Wheels peeking out.
    final wheel = Paint()..color = const Color(0xFF111111);
    for (final dy in [-11.0, 11.0]) {
      for (final dx in [-w / 2 - 1.2, w / 2 + 1.2]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx + dx, cy + dy), width: 3, height: 7),
            const Radius.circular(1.5),
          ),
          wheel,
        );
      }
    }

    // Body with a subtle side-lit gradient.
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE9ECF1), Color(0xFFFFFFFF), Color(0xFFD5DAE2)],
          stops: [0, 0.45, 1],
        ).createShader(body.outerRect),
    );

    final glass = Paint()..color = const Color(0xFF1A2233);
    // Windshield.
    final ws = Path()
      ..moveTo(cx - 7.5, cy - 6)
      ..quadraticBezierTo(cx, cy - 10.5, cx + 7.5, cy - 6)
      ..lineTo(cx + 6.5, cy - 1.5)
      ..lineTo(cx - 6.5, cy - 1.5)
      ..close();
    canvas.drawPath(ws, glass);
    // Rear window.
    final rw = Path()
      ..moveTo(cx - 6.5, cy + 9)
      ..lineTo(cx + 6.5, cy + 9)
      ..lineTo(cx + 7, cy + 12.5)
      ..quadraticBezierTo(cx, cy + 14.5, cx - 7, cy + 12.5)
      ..close();
    canvas.drawPath(rw, glass);
    // Roof.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - 6.5, cy - 1, cx + 6.5, cy + 8.5),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFF7F8FA),
    );
    // Roof accent stripe in brand lime.
    canvas.drawRect(
      Rect.fromLTRB(cx - 1.2, cy - 1, cx + 1.2, cy + 8.5),
      Paint()..color = const Color(0xFF8BC34A),
    );
    // Headlights.
    final head = Paint()..color = const Color(0xFFFFF6C2);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - 6, cy - h / 2 + 2.2), width: 4.5, height: 2.4), head);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + 6, cy - h / 2 + 2.2), width: 4.5, height: 2.4), head);
    // Tail lights.
    final tail = Paint()..color = const Color(0xFFE53935);
    canvas.drawRect(Rect.fromLTWH(cx - 8.5, cy + h / 2 - 2.2, 4.5, 1.6), tail);
    canvas.drawRect(Rect.fromLTWH(cx + 4, cy + h / 2 - 2.2, 4.5, 1.6), tail);
    // Mirrors.
    final mirror = Paint()..color = const Color(0xFFD5DAE2);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - w / 2 - 1.5, cy - 4), width: 3.5, height: 2.4), mirror);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + w / 2 + 1.5, cy - 4), width: 3.5, height: 2.4), mirror);
  }

  @override
  bool shouldRepaint(covariant _CarPainter oldDelegate) => false;
}
