import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:poolup_client/poolup_client.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/errors.dart';
import '../../data/hyderabad_places.dart';
import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../safety/speed_monitor.dart';
import 'driver_card_view.dart';

/// "Missed my bus": post a ride-now request valid for 20 minutes, see a
/// driver accept, or fall back to public transport. Drivers see riders
/// waiting on their route at the bottom.
class LiveScreen extends ConsumerStatefulWidget {
  const LiveScreen({super.key});

  @override
  ConsumerState<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends ConsumerState<LiveScreen> {
  HyderabadPlace _from = _place('Kompally');
  HyderabadPlace _to = _place('CMR Technical');
  p.LivePoolView? _view;
  p.LivePoolView? _drive;
  List<p.LivePoolView> _waiting = [];
  bool _busy = false;
  Timer? _poll;
  Timer? _driverPoll;
  bool _hasVehicle = false;
  bool _drivingNow = false;

  static HyderabadPlace _place(String prefix) =>
      hyderabadPlaces.firstWhere((x) => x.label.startsWith(prefix));

  int get _me => ref.read(sessionProvider).riderId ?? 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _driverPoll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    try {
      final cur = await repo.liveCurrent(_me);
      final waiting = await repo.liveOpenForDriver(_me);
      final me = await repo.getRider(_me);
      p.LivePoolView? drive;
      try {
        drive = await repo.liveDriving(_me);
      } catch (_) {}
      final hasVehicle = me.vehicle.name != 'none';
      final drivingNow = hasVehicle && await _restoreDrivingNow();
      if (!mounted) return;
      setState(() {
        _view = cur;
        _drive = drive;
        _waiting = waiting;
        _hasVehicle = hasVehicle;
        _drivingNow = drivingNow;
      });
      _schedule();
      _scheduleDriverPoll();
    } catch (e) {
      if (mounted) showError(e);
    }
  }

  void _schedule() {
    _poll?.cancel();
    if (_view?.request.status == 'searching') {
      _poll = Timer.periodic(const Duration(seconds: 4), (_) => _refresh());
    }
  }

  Future<void> _refresh() async {
    final v = _view;
    if (v == null) return;
    try {
      final next = await ref.read(repoProvider).liveStatus(_me, v.request.id!);
      if (!mounted) return;
      setState(() => _view = next);
      if (next.request.status != 'searching') _poll?.cancel();
    } catch (_) {}
  }

  Future<void> _request() async {
    if (_from.label == _to.label) return;
    setState(() => _busy = true);
    try {
      final v = await ref
          .read(repoProvider)
          .liveRequestNow(
            _me,
            _from.label,
            _from.lat,
            _from.lng,
            _to.label,
            _to.lat,
            _to.lng,
          );
      if (!mounted) return;
      setState(() => _view = v);
      _schedule();
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final v = _view;
    if (v == null) return;
    setState(() => _busy = true);
    try {
      final next = await ref.read(repoProvider).liveCancel(_me, v.request.id!);
      if (mounted) setState(() => _view = next);
      _poll?.cancel();
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _accept(p.LivePoolView v) async {
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).liveAccept(_me, v.request.id!);
      await _load();
    } catch (e) {
      showError(e);
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _drivingKey => 'poolup_driving_now_until_$_me';

  /// The server keeps "driving now" for an hour but has no getter for it,
  /// so the expiry the server returned is kept on the device.
  Future<bool> _restoreDrivingNow() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_drivingKey);
    if (ms == null) return false;
    if (DateTime.fromMillisecondsSinceEpoch(ms).isAfter(DateTime.now())) {
      return true;
    }
    await prefs.remove(_drivingKey);
    return false;
  }

  Future<void> _saveDrivingNow(DateTime? until) async {
    final prefs = await SharedPreferences.getInstance();
    if (until == null) {
      await prefs.remove(_drivingKey);
    } else {
      await prefs.setInt(_drivingKey, until.millisecondsSinceEpoch);
    }
  }

  void _scheduleDriverPoll() {
    _driverPoll?.cancel();
    if (_drivingNow) {
      _driverPoll = Timer.periodic(
        const Duration(seconds: 6),
        (_) => _refreshWaiting(),
      );
    }
  }

  /// Driver: "driving now" for 60 minutes shows riders waiting on any of
  /// the driver's routes, not only in the 30 minutes before departure.
  Future<void> _setDrivingNow(bool on) async {
    HapticFeedback.selectionClick();
    setState(() => _drivingNow = on);
    try {
      final profile = await ref.read(repoProvider).liveSetDrivingNow(_me, on);
      await _saveDrivingNow(
        on
            ? (profile.drivingNowUntil?.toLocal() ??
                  DateTime.now().add(const Duration(hours: 1)))
            : null,
      );
      _scheduleDriverPoll();
      await _refreshWaiting();
    } catch (e) {
      if (mounted) setState(() => _drivingNow = !on);
      showError(e);
    }
  }

  Future<void> _refreshWaiting() async {
    try {
      final w = await ref.read(repoProvider).liveOpenForDriver(_me);
      if (mounted) setState(() => _waiting = w);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final v = _view;
    final status = v?.request.status;
    final active = status == 'searching' || status == 'accepted';
    return AppScaffold(
      title: ref.t('f_ride_now'),
      onRefresh: _load,
      children: [
        Text(ref.t('f_missed_bus'), style: AppText.body(context)),
        const SizedBox(height: Gap.s16),
        if (!active) ..._form(context),
        if (v != null) ..._status(context, v),
        if (v != null && v.nightRule) ...[
          const SizedBox(height: Gap.s12),
          Text(ref.t('f_night_rule'), style: AppText.caption(context)),
        ],
        if (_hasVehicle) ...[
          const SizedBox(height: Gap.s24),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: Gap.s16),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _drivingNow,
              onChanged: _setDrivingNow,
              title: Text(ref.t('i_driving_now')),
              subtitle: Text(ref.t('i_driving_now_sub')),
            ),
          ),
          if (_drivingNow && _waiting.isEmpty) ...[
            const SizedBox(height: Gap.s8),
            Text(ref.t('i_no_waiting'), style: AppText.caption(context)),
          ],
        ],
        if (_drive != null) ..._driving(context, _drive!),
        if (_waiting.isNotEmpty) ..._driverList(context),
      ],
    );
  }

  Future<void> _completeDrive(p.LivePoolView d) async {
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).liveComplete(_me, d.request.id!);
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(ref.t('j_completed'))),
      );
      await _load();
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Driver side after accepting: who to pick up, the rider's card, the
  /// speed monitor and a button to finish the trip.
  List<Widget> _driving(BuildContext context, p.LivePoolView d) {
    final r = d.request;
    final name = d.rider?.name ?? '';
    return [
      const SizedBox(height: Gap.s24),
      AppCard(
        highlight: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(ref.t('j_rider_waiting'), icon: Icons.check_rounded),
            const SizedBox(height: Gap.s12),
            Text(
              ref.t('j_pickup_title', {'n': name}),
              style: AppText.title(context),
            ),
            const SizedBox(height: Gap.s4),
            Text(
              '${r.fromLabel}  to  ${r.toLabel}',
              style: AppText.caption(context),
            ),
            const SizedBox(height: Gap.s8),
            Text(ref.t('j_pickup_sub'), style: AppText.caption(context)),
            if (r.estShare > 0) ...[
              const SizedBox(height: Gap.s8),
              Text(
                ref.t('f_share_est', {'x': r.estShare.toStringAsFixed(0)}),
                style: AppText.label(context),
              ),
            ],
          ],
        ),
      ),
      if (d.rider != null) ...[
        const SizedBox(height: Gap.s12),
        DriverCardView(card: d.rider!),
      ],
      const SizedBox(height: Gap.s12),
      SpeedMonitor(tripKey: 'live:${r.id}'),
      const SizedBox(height: Gap.s12),
      PrimaryButton(
        label: ref.t('j_complete'),
        icon: Icons.flag_rounded,
        loading: _busy,
        onPressed: () => _completeDrive(d),
      ),
    ];
  }

  List<Widget> _form(BuildContext context) => [
    AppCard(
      child: Column(
        children: [
          _picker(ref.t('f_from'), _from, (x) => setState(() => _from = x)),
          const SizedBox(height: Gap.s12),
          _picker(ref.t('f_to'), _to, (x) => setState(() => _to = x)),
        ],
      ),
    ),
    const SizedBox(height: Gap.s16),
    PrimaryButton(
      label: ref.t('f_find_now'),
      icon: Icons.directions_car_outlined,
      loading: _busy,
      onPressed: _from.label == _to.label ? null : _request,
    ),
    const SizedBox(height: Gap.s12),
    ListRow(
      title: ref.t('i_schedule_tile'),
      subtitle: ref.t('i_schedule_tile_sub'),
      icon: Icons.event_outlined,
      onTap: () => context.push('/schedule'),
    ),
    const SizedBox(height: Gap.s16),
  ];

  Widget _picker(
    String label,
    HyderabadPlace value,
    ValueChanged<HyderabadPlace> onChanged,
  ) => DropdownButtonFormField<HyderabadPlace>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final x in hyderabadPlaces)
        DropdownMenuItem(value: x, child: Text(x.label)),
    ],
    onChanged: (x) {
      if (x != null) onChanged(x);
    },
  );

  List<Widget> _status(BuildContext context, p.LivePoolView v) {
    final r = v.request;
    final route = '${r.fromLabel}  to  ${r.toLabel}';
    switch (r.status) {
      case 'searching':
        final mins = (v.secondsLeft / 60).ceil();
        return [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusChip(ref.t('f_time_left', {'m': mins})),
                    const Spacer(),
                    const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.s12),
                Text(ref.t('f_searching'), style: AppText.headline(context)),
                const SizedBox(height: Gap.s4),
                Text(route, style: AppText.caption(context)),
                const SizedBox(height: Gap.s8),
                Text(
                  ref.t('f_nearby', {'n': v.driversNearby}),
                  style: AppText.label(context),
                ),
                const SizedBox(height: Gap.s12),
                ProgressBar(value: v.secondsLeft / 1200),
              ],
            ),
          ),
          const SizedBox(height: Gap.s12),
          SecondaryButton(
            label: ref.t('f_cancel'),
            onPressed: _busy ? null : _cancel,
          ),
          ..._transit(context, v),
        ];
      case 'accepted':
        return [
          AppCard(
            highlight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(ref.t('f_accepted'), icon: Icons.check_rounded),
                const SizedBox(height: Gap.s12),
                Text(
                  ref.t('f_eta', {'m': r.etaMinutes ?? 5}),
                  style: AppText.title(context),
                ),
                const SizedBox(height: Gap.s4),
                Text(route, style: AppText.caption(context)),
                if (r.estShare > 0) ...[
                  const SizedBox(height: Gap.s8),
                  Text(
                    ref.t('f_share_est', {
                      'x': r.estShare.toStringAsFixed(0),
                    }),
                    style: AppText.label(context),
                  ),
                ],
              ],
            ),
          ),
          if (v.driver != null) ...[
            const SizedBox(height: Gap.s12),
            DriverCardView(card: v.driver!),
          ],
          const SizedBox(height: Gap.s12),
          SecondaryButton(
            label: ref.t('f_safety'),
            icon: Icons.shield_outlined,
            onPressed: () => context.push('/safety?trip=live:${r.id}'),
          ),
          const SizedBox(height: Gap.s12),
          TextLink(
            ref.t('f_cancel'),
            icon: Icons.close_rounded,
            onTap: _busy ? null : _cancel,
          ),
        ];
      default:
        return [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(
                  r.status == 'cancelled'
                      ? ref.t('f_cancelled')
                      : ref.t('f_expired'),
                  color: M.secondary,
                ),
                const SizedBox(height: Gap.s8),
                Text(route, style: AppText.caption(context)),
              ],
            ),
          ),
          const SizedBox(height: Gap.s16),
          ..._transit(context, v),
        ];
    }
  }

  List<Widget> _transit(BuildContext context, p.LivePoolView v) {
    if (v.transit.isEmpty) return const [];
    return [
      const SizedBox(height: Gap.s24),
      Text(ref.t('f_transit'), style: AppText.sectionLabel(context)),
      const SizedBox(height: Gap.s8),
      for (final t in v.transit) ...[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.title, style: AppText.headline(context)),
              const SizedBox(height: Gap.s4),
              Text(
                ref.t('f_transit_mins', {
                  'm': t.approxMinutes,
                  'x': t.approxFare.toStringAsFixed(0),
                }),
                style: AppText.label(context),
              ),
              const SizedBox(height: Gap.s4),
              Text(t.detail, style: AppText.caption(context)),
            ],
          ),
        ),
        const SizedBox(height: Gap.s12),
      ],
    ];
  }

  List<Widget> _driverList(BuildContext context) => [
    const SizedBox(height: Gap.s24),
    Text(ref.t('f_driver_requests'), style: AppText.sectionLabel(context)),
    const SizedBox(height: Gap.s8),
    for (final w in _waiting) ...[
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              w.rider?.name ?? '',
              style: AppText.headline(context),
            ),
            Text(
              '${w.request.fromLabel}  to  ${w.request.toLabel}',
              style: AppText.caption(context),
            ),
            const SizedBox(height: Gap.s4),
            Text(
              ref.t('f_pickup_km', {'km': w.pickupKm.toStringAsFixed(1)}),
              style: AppText.label(context),
            ),
            const SizedBox(height: Gap.s12),
            PrimaryButton(
              label: ref.t('f_accept'),
              loading: _busy,
              onPressed: () => _accept(w),
            ),
          ],
        ),
      ),
      const SizedBox(height: Gap.s12),
    ],
  ];
}
