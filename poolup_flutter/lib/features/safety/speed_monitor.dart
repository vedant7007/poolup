import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';

/// Driver-side speed monitor for one trip. Sends position and speed to
/// the server every 3 s; the server decides overspeed (over 80 km/h for
/// 10 s) and lowers the driver's safety score. A demo slider lets judges
/// see an alert indoors, where GPS speed is zero.
class SpeedMonitor extends ConsumerStatefulWidget {
  const SpeedMonitor({super.key, required this.tripKey});
  final String tripKey;

  @override
  ConsumerState<SpeedMonitor> createState() => _SpeedMonitorState();
}

class _SpeedMonitorState extends ConsumerState<SpeedMonitor> {
  StreamSubscription<Position>? _gps;
  Timer? _tick;
  double _speed = 0;
  double _lat = 17.45, _lng = 78.38;
  bool _gpsOn = false;
  bool _demo = false;
  bool _gpsDenied = false;
  p.TripSafety? _state;

  @override
  void dispose() {
    _gps?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  void _startTicking() {
    _tick ??= Timer.periodic(const Duration(seconds: 3), (_) => _send());
    _send();
  }

  void _stopTicking() {
    if (_gpsOn || _demo) return;
    _tick?.cancel();
    _tick = null;
  }

  Future<void> _send() async {
    final me = ref.read(sessionProvider).riderId ?? 1;
    try {
      final s = await ref
          .read(repoProvider)
          .safetyPing(me, widget.tripKey, _lat, _lng, _speed);
      if (mounted) setState(() => _state = s);
    } catch (_) {
      // A failed ping is retried on the next tick.
    }
  }

  Future<void> _startGps() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        setState(() => _gpsDenied = true);
        return;
      }
      _gps = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
        ),
      ).listen((pos) {
        if (!mounted || _demo) return;
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
          _speed = pos.speed < 0 ? 0 : pos.speed * 3.6;
        });
      });
      setState(() {
        _gpsOn = true;
        _gpsDenied = false;
      });
      _startTicking();
    } catch (_) {
      setState(() => _gpsDenied = true);
    }
  }

  void _stopGps() {
    _gps?.cancel();
    _gps = null;
    setState(() => _gpsOn = false);
    _stopTicking();
  }

  @override
  Widget build(BuildContext context) {
    final over = _speed > 80 || (_state?.overspeedActive ?? false);
    final events = _state?.overspeedEvents ?? 0;
    final maxKmh = (_state?.maxSpeedKmh ?? 0).toStringAsFixed(0);
    return AppCard(
      highlight: over,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.speed_rounded, color: over ? M.danger : M.ink),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Text(
                  ref.t('j_speed_title'),
                  style: AppText.headline(context),
                ),
              ),
              Text(
                '${_speed.toStringAsFixed(0)} km/h',
                style: AppText.title(
                  context,
                ).copyWith(color: over ? M.danger : M.ink),
              ),
            ],
          ),
          const SizedBox(height: Gap.s8),
          Text(ref.t('j_speed_sub'), style: AppText.caption(context)),
          const SizedBox(height: Gap.s12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.s12,
              vertical: Gap.s8,
            ),
            decoration: BoxDecoration(
              color: over ? M.dangerSoft : M.primaryGreenSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              over ? ref.t('j_speed_alert') : ref.t('j_speed_ok'),
              style: AppText.label(
                context,
              ).copyWith(color: over ? M.danger : M.ink),
            ),
          ),
          const SizedBox(height: Gap.s8),
          Text(
            ref.t('j_speed_events', {'n': events, 'm': maxKmh}),
            style: AppText.caption(context),
          ),
          if (_gpsDenied) ...[
            const SizedBox(height: Gap.s8),
            Text(ref.t('j_gps_off'), style: AppText.caption(context)),
          ],
          const SizedBox(height: Gap.s12),
          SecondaryButton(
            label: _gpsOn ? ref.t('j_speed_stop') : ref.t('j_speed_start'),
            icon: _gpsOn ? Icons.stop_rounded : Icons.my_location_rounded,
            onPressed: _gpsOn ? _stopGps : _startGps,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _demo,
            title: Text(ref.t('j_speed_demo')),
            onChanged: (on) {
              setState(() {
                _demo = on;
                if (!on) _speed = 0;
              });
              if (on) {
                _startTicking();
              } else {
                _stopTicking();
              }
            },
          ),
          if (_demo)
            Slider(
              value: _speed.clamp(0, 140),
              max: 140,
              divisions: 28,
              label: '${_speed.toStringAsFixed(0)} km/h',
              onChanged: (v) => setState(() => _speed = v),
            ),
        ],
      ),
    );
  }
}
