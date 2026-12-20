import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/safety/speed_monitor.dart';
import '../data/errors.dart';
import '../data/repo.dart' show useMock;
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../design/metro.dart';
import '../features/map/demo_route.dart';
import '../features/map/ride_map.dart';
import '../features/tour/tour_target.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/whatsapp.dart';

class TodayRideScreen extends ConsumerStatefulWidget {
  final int rideId;

  const TodayRideScreen({super.key, required this.rideId});

  @override
  ConsumerState<TodayRideScreen> createState() => _TodayRideScreenState();
}

class _TodayRideScreenState extends ConsumerState<TodayRideScreen>
    with SingleTickerProviderStateMixin {
  Ride? _ride;
  Crew? _crew;
  late int _rideId = widget.rideId;
  List<RideMember> _members = [];
  bool _loading = true;
  String? _error;
  bool _driverMode = false; // Toggleable for live hackathon demo
  bool _submitting = false;
  Timer? _pollTimer;

  final List<TextEditingController> _pinControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _pinFocus = List.generate(4, (_) => FocusNode());
  late final AnimationController _shakeController;
  String? _pinError;

  /// For callbacks (outside build): reads, doesn't watch.
  String _t(String k, [Map<String, Object> a = const {}]) =>
      tr(k, ref.read(langProvider), a);

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: Motion.slow,
    );
    _loadRide();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _refreshMembersOnly();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _shakeController.dispose();
    for (final c in _pinControllers) {
      c.dispose();
    }
    for (final f in _pinFocus) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _loadRide() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(repoProvider);
      final me = ref.read(sessionProvider).riderId ?? 1;
      Crew? crew;
      Ride? ride;
      if (widget.rideId == 0) {
        crew = await repo.myCrew(me);
        if (crew != null) ride = await repo.todayRide(crew.id);
      } else {
        ride = await repo.getRide(widget.rideId);
        crew = await repo.getCrew(ride.crewId);
      }
      final members = ride == null
          ? <RideMember>[]
          : await repo.rideMembers(ride.id);
      if (!mounted) return;
      setState(() {
        _ride = ride;
        _crew = crew;
        if (ride != null) _rideId = ride.id;
        _driverMode = crew?.driverId == me;
        _members = members;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorText(e, _t('err_today_ride'));
      });
    }
  }

  Future<void> _refreshMembersOnly() async {
    if (!mounted || _ride == null) return;
    try {
      final members = await ref.read(repoProvider).rideMembers(_rideId);
      if (mounted) setState(() => _members = members);
    } catch (_) {}
  }

  Future<void> _checkIn() async {
    final pin = _pinControllers.map((c) => c.text.trim()).join();
    if (pin.length != 4) {
      setState(() => _pinError = _t('enter_pin_digits'));
      _shakeController.forward(from: 0);
      return;
    }
    setState(() {
      _submitting = true;
      _pinError = null;
    });
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      await ref.read(repoProvider).checkIn(_rideId, riderId, pin);
      await _refreshMembersOnly();
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('checked_in_points'))),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _pinError = errorText(e, _t('err_checkin'));
      });
      _shakeController.forward(from: 0);
    }
  }

  Future<void> _cancelRide() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('cant_make_it')),
        content: Text(_t('cancel_warning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_t('stay_in_ride')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: M.danger,
              foregroundColor: M.onPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(_t('cancel_ride')),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _submitting = true);
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final res = await ref.read(repoProvider).cancelRide(_rideId, riderId);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      context.go('/ride/$_rideId/backup', extra: res);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _startRide() async {
    setState(() => _submitting = true);
    try {
      final updated = await ref
          .read(repoProvider)
          .startRide(_rideId, _crew!.driverId);
      if (!mounted) return;
      setState(() {
        _ride = updated;
        _submitting = false;
      });
    } catch (_) {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openCompleteSheet() async {
    final tollCtrl = TextEditingController(text: '0');
    final detourCtrl = TextEditingController(text: '0.5');
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s24,
            Gap.screen,
            MediaQuery.of(ctx).viewInsets.bottom + Gap.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_t('b_complete_ride'), style: AppText.title(ctx)),
              const SizedBox(height: Gap.s4),
              Text(
                _t('complete_ride_body'),
                style: AppText.body(ctx).copyWith(color: M.secondary),
              ),
              const SizedBox(height: Gap.s16),
              TextField(
                controller: tollCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: _t('toll'),
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: Gap.s12),
              TextField(
                controller: detourCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: _t('detour'),
                  suffixText: _t('km'),
                ),
              ),
              const SizedBox(height: Gap.s24),
              PrimaryButton(
                label: _t('b_submit_complete'),
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        );
      },
    );

    if (submitted != true || !mounted) return;
    setState(() => _submitting = true);
    try {
      final toll = double.tryParse(tollCtrl.text.trim()) ?? 0.0;
      final detour = double.tryParse(detourCtrl.text.trim()) ?? 0.0;
      final summaries = await ref
          .read(repoProvider)
          .completeRide(_rideId, _crew!.driverId, toll, detour);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      // The driver completes, so show the driver's own summary (no split).
      context.go(
        '/ride/$_rideId/done',
        extra:
            summaries.where((x) => x.split == null).firstOrNull ??
            summaries.firstOrNull,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('mq_err_complete'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// How many timeline stations are lit for the current ride status.
  int get _litStations => switch (_ride?.status) {
    RideStatus.completed => 4,
    RideStatus.inProgress => 3,
    RideStatus.scheduled
        when _members.any((m) => m.status == MemberStatus.checkedIn) =>
      2,
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    final showDriverBar =
        !_loading && _error == null && _ride != null && _driverMode;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(ref.t('b_todays_ride')),
        actions: [
          IconButton(
            tooltip: ref.t('b_crew_details'),
            icon: Icon(Icons.groups_outlined, color: M.ink),
            onPressed: () =>
                context.push('/crew/${_crew?.id ?? _ride?.crewId ?? 1}'),
          ),
        ],
      ),
      bottomNavigationBar: showDriverBar
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s8,
                Gap.screen,
                Gap.s16,
              ),
              child: TourTarget(
                id: 'ride_actions',
                child: _ride!.status == RideStatus.scheduled
                    ? PrimaryButton(
                        label: ref.t('b_start_ride'),
                        icon: Icons.play_arrow_rounded,
                        loading: _submitting,
                        onPressed: _startRide,
                      )
                    : PrimaryButton(
                        label: ref.t('b_complete_ride'),
                        icon: Icons.flag_rounded,
                        loading: _submitting,
                        onPressed: _openCompleteSheet,
                      ),
              ),
            )
          : null,
      body: SafeArea(
        top: false,
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 140)
            : _error != null
            ? ErrorStateView(title: _error!, onRetry: _loadRide)
            : _ride == null
            ? EmptyStateView(
                icon: '🚗',
                title: ref.t('no_ride_today'),
                subtitle: ref.t('no_ride_today_body'),
                actionLabel: ref.t('b_plan_commute'),
                onAction: () => context.push('/plan/new'),
              )
            : RefreshIndicator(
                onRefresh: _loadRideQuietly,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    Gap.screen,
                    Gap.s8,
                    Gap.screen,
                    Gap.s32,
                  ),
                  children: [
                    if (useMock) ...[
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(
                              ref.t('b_rider_view'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            icon: Icon(Icons.person_rounded),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(
                              ref.t('b_driver_view'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            icon: Icon(Icons.two_wheeler_rounded),
                          ),
                        ],
                        selected: {_driverMode},
                        onSelectionChanged: (v) =>
                            setState(() => _driverMode = v.first),
                      ),
                      const SizedBox(height: Gap.s16),
                    ],
                    Enter(
                      child: TourTarget(
                        id: _driverMode ? 'driver_ride' : 'today_ride',
                        child: _buildHeader(context),
                      ),
                    ),
                    const SizedBox(height: Gap.s12),
                    Enter(
                      index: 1,
                      child: _buildRouteMap(context),
                    ),
                    const SizedBox(height: Gap.s12),
                    Enter(
                      index: 1,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ref.t('b_ride_status'),
                              style: AppText.headline(context),
                            ),
                            const SizedBox(height: Gap.s8),
                            MetroLine(
                              stations: [
                                ref.t('booked'),
                                ref.t('checked_in'),
                                ref.t('on_the_way'),
                                ref.t('arrived'),
                              ],
                              lit: _litStations,
                              moving: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.s24),
                    Enter(
                      index: 2,
                      child: _driverMode
                          ? _buildDriverView(context)
                          : _buildRiderView(context),
                    ),
                    if (_driverMode &&
                        _ride!.status == RideStatus.inProgress) ...[
                      const SizedBox(height: Gap.s24),
                      SpeedMonitor(tripKey: 'ride:$_rideId'),
                    ],
                    const SizedBox(height: Gap.s24),
                    Enter(
                      index: 3,
                      child: TourTarget(
                        id: _driverMode ? 'fuel_split' : 'split',
                        child: _buildTicket(context),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  /// Satellite map of today's route with the car at the ride's progress.
  Widget _buildRouteMap(BuildContext context) {
    final status = _ride!.status;
    final moving = status == RideStatus.inProgress;
    final progress = status == RideStatus.completed
        ? 1.0
        : moving
        ? null
        : 0.0;
    return SizedBox(
      height: 220,
      child: RideMap(
        route: kDemoRoute,
        stops: kDemoStops,
        progress: progress,
        live: moving,
        totalDuration: kDemoRouteDuration,
        showStyleToggle: false,
        interactive: false,
        follow: true,
        followZoom: 14.6,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ref.t('b_todays_crew'), style: AppText.caption(context)),
          const SizedBox(height: Gap.s4),
          Text(
            _crew?.name ?? ref.t('b_todays_ride'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.title(context),
          ),
          const SizedBox(height: Gap.s12),
          MetroLine(
            stations: [_routeEnd(0), _routeEnd(1)],
            lit: _ride!.status == RideStatus.completed ? 2 : 1,
          ),
          const SizedBox(height: Gap.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_user_rounded,
                size: 18,
                color: M.primaryInk,
              ),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Text(
                  ref.t('b_pin_verified_note'),
                  style: AppText.label(context).copyWith(color: M.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s12),
          SecondaryButton(
            label: ref.t('m_whatsapp_trip'),
            icon: Icons.chat_rounded,
            color: M.primaryInk,
            onPressed: _shareTrip,
          ),
        ],
      ),
    );
  }

  /// Trip details for family or crewmates, sent through WhatsApp.
  void _shareTrip() {
    final crew = _crew;
    final riders = crew == null
        ? const <Rider>[]
        : ref.read(crewMembersProvider(crew.id)).value ?? const <Rider>[];
    final driver = riders.where((r) => r.id == crew?.driverId).firstOrNull;
    final names = riders
        .where((r) => r.id != crew?.driverId)
        .map((r) => r.name)
        .join(', ');
    shareOnWhatsApp(
      _t('m_trip_msg', {
        'crew': crew?.name ?? _t('b_todays_ride'),
        'from': _routeEnd(0),
        'to': _routeEnd(1),
        'driver': driver?.name ?? _t('f_your_driver'),
        'names': names.isEmpty ? '-' : names,
        'link': appLink(),
      }),
      fallbackMessage: _t('m_whatsapp_failed'),
    );
  }

  /// Pull to refresh: reload without swapping the list for a skeleton.
  Future<void> _loadRideQuietly() async {
    try {
      final repo = ref.read(repoProvider);
      final ride = await repo.getRide(_rideId);
      final members = await repo.rideMembers(ride.id);
      if (!mounted) return;
      setState(() {
        _ride = ride;
        _members = members;
      });
    } catch (e) {
      showError(e);
    }
  }

  Widget _buildDriverView(BuildContext context) {
    final ride = _ride!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TourTarget(
          id: 'driver_pin',
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ref.t('f_todays_pin'),
                        style: AppText.sectionLabel(context),
                      ),
                    ),
                    IconButton(
                      tooltip: ref.t('copy_pin'),
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 20,
                        color: M.primaryInk,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: ride.pin));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(_t('pin_copied'))),
                        );
                      },
                    ),
                  ],
                ),
                StationBoard(pin: ride.pin),
                const SizedBox(height: Gap.s12),
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      size: 18,
                      color: M.primaryInk,
                    ),
                    const SizedBox(width: Gap.s8),
                    Expanded(
                      child: Text(
                        ref.t('f_pin_rule'),
                        style: AppText.label(context).copyWith(
                          color: M.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.s24),
        Row(
          children: [
            Expanded(
              child: Text(
                ref.t('crew_checkins'),
                style: AppText.headline(context),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: M.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: Gap.s8),
            Flexible(
              child: Text(
                ref.t('b_live_5s'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.s12),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Gap.s8),
          child: Column(
            children: [
              if (_members.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Gap.s16),
                  child: Text(
                    ref.t('no_crew_members'),
                    style: AppText.body(context).copyWith(color: M.secondary),
                  ),
                ),
              for (var i = 0; i < _members.length; i++)
                _MemberStation(
                  member: _members[i],
                  isFirst: i == 0,
                  isLast: i == _members.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Fuel share preview: what each rider will pay at the drop.
  Widget _buildTicket(BuildContext context) {
    final ride = _ride!;
    final crew = _crew;
    final people = crew == null
        ? (_members.length + 1).clamp(2, 9)
        : crew.memberIds.length.clamp(2, 9);
    const mileage = 45.0;
    final fuel = ride.distanceKm / mileage * ride.petrolPrice;
    final total = ride.totalCost > 0 ? ride.totalCost : fuel + ride.tollCost;
    final share = ride.perHead > 0 ? ride.perHead : total / people;
    final riders = crew == null
        ? const <Rider>[]
        : ref.watch(crewMembersProvider(crew.id)).value ?? const <Rider>[];
    final driver = riders
        .where((r) => r.id == crew?.driverId)
        .firstOrNull
        ?.name;
    final to = _routeEnd(1);
    return TicketStub(
      share: share,
      payee: _driverMode ? ref.t('f_you') : (driver ?? ref.t('f_your_driver')),
      from: _routeEnd(0),
      to: to.toLowerCase().contains('cmr technical') ? 'CMRTC' : to,
      people: people,
      state: ride.status == RideStatus.completed
          ? TicketState.unpaid
          : TicketState.preview,
      shareLabel: _driverMode ? ref.t('f_each_pays_you') : null,
      dateLabel: ref.t('f_today_estimate'),
      rows: [
        (
          ref.t('distance'),
          '${ride.distanceKm.toStringAsFixed(1)} ${ref.t('km')}',
        ),
        (
          ref.t('petrol_rate'),
          ref.t('b_per_l', {'n': ride.petrolPrice.toStringAsFixed(2)}),
        ),
        (ref.t('toll'), '₹${ride.tollCost.toStringAsFixed(0)}'),
        (ref.t('fuel_cost'), '₹${total.toStringAsFixed(2)}'),
      ],
    );
  }

  /// "Kondapur → HITEC 8:30" → Kondapur / HITEC.
  String _routeEnd(int i) {
    final parts = (_crew?.name ?? '').split('→');
    if (parts.length < 2) return i == 0 ? _t('pickup') : _t('drop');
    final end = parts[i].trim();
    return i == 1 ? end.replaceFirst(RegExp(r'\s+\d{1,2}:\d{2}.*$'), '') : end;
  }

  Widget _buildRiderView(BuildContext context) {
    final riderId = ref.read(sessionProvider).riderId ?? 1;
    final me = _members.where((m) => m.riderId == riderId).firstOrNull;
    final alreadyCheckedIn = me?.status == MemberStatus.checkedIn;

    return TourTarget(
      id: 'pin_checkin',
      child: AppCard(
        highlight: alreadyCheckedIn,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  alreadyCheckedIn
                      ? Icons.check_circle_rounded
                      : Icons.pin_rounded,
                  color: M.primaryInk,
                ),
                const SizedBox(width: Gap.s12),
                Expanded(
                  child: Text(
                    alreadyCheckedIn
                        ? ref.t('you_checked_in')
                        : ref.t('b_enter_ride_pin'),
                    style: AppText.headline(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.s8),
            Text(
              alreadyCheckedIn
                  ? ref.t('b_enjoy_commute', {'driver': 'Sai Teja'})
                  : ref.t('b_ask_driver_pin', {
                      'driver': 'Sai Teja',
                      'pin': _ride?.pin ?? '4829',
                    }),
              style: AppText.body(context).copyWith(color: M.secondary),
            ),
            const SizedBox(height: Gap.s16),
            if (!alreadyCheckedIn) ...[
              AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final dx =
                      (_shakeController.value * 16 - 8) *
                      (1 - _shakeController.value);
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: Row(
                  children: List.generate(4, (i) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: BoardTile(
                          outline: _pinError != null ? M.danger : null,
                          child: TextField(
                            controller: _pinControllers[i],
                            focusNode: _pinFocus[i],
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            keyboardType: TextInputType.number,
                            cursorColor: const Color(0xFFC6FF3D),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: BoardTile.digitStyle(72),
                            decoration: const InputDecoration(
                              counterText: '',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isCollapsed: true,
                            ),
                            onChanged: (v) {
                              if (v.isNotEmpty && i < 3) {
                                _pinFocus[i + 1].requestFocus();
                              } else if (v.isEmpty && i > 0) {
                                _pinFocus[i - 1].requestFocus();
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (_pinError != null) ...[
                const SizedBox(height: Gap.s12),
                Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: M.danger,
                    ),
                    const SizedBox(width: Gap.s8),
                    Expanded(
                      child: Text(
                        _pinError!,
                        style: AppText.label(context).copyWith(
                          color: M.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Gap.s16),
              PrimaryButton(
                label: _submitting ? ref.t('checking_in') : ref.t('b_check_in'),
                icon: Icons.how_to_reg_rounded,
                loading: _submitting,
                onPressed: _checkIn,
              ),
              const SizedBox(height: Gap.s4),
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: M.secondary),
                  onPressed: () {
                    final pin = _ride?.pin ?? '4829';
                    for (var i = 0; i < 4; i++) {
                      _pinControllers[i].text = pin[i];
                    }
                  },
                  child: Text(
                    ref.t('fill_demo_pin', {'pin': _ride?.pin ?? '4829'}),
                  ),
                ),
              ),
            ] else if (useMock) ...[
              PrimaryButton(
                label: ref.t('b_simulate_completion'),
                icon: Icons.flag_rounded,
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final failed = _t('mq_err_complete');
                  try {
                    final summaries = await ref
                        .read(repoProvider)
                        .completeRide(_rideId, 2, 0, 0.5);
                    ref.invalidate(dashboardProvider);
                    if (!context.mounted) return;
                    context.go(
                      '/ride/$_rideId/done',
                      extra: summaries.firstOrNull,
                    );
                  } catch (_) {
                    messenger.showSnackBar(SnackBar(content: Text(failed)));
                  }
                },
              ),
            ],
            const SizedBox(height: Gap.s4),
            Center(
              child: TextButton.icon(
                onPressed: _submitting ? null : _cancelRide,
                style: TextButton.styleFrom(foregroundColor: M.danger),
                icon: const Icon(Icons.event_busy_rounded, size: 18),
                label: Text(ref.t('cant_make_it')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Crew member as a station on a vertical line.
class _MemberStation extends ConsumerWidget {
  const _MemberStation({
    required this.member,
    required this.isFirst,
    required this.isLast,
  });

  final RideMember member;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = member.rider?.name ?? ref.t('rider_n', {'n': member.riderId});
    final (label, color) = switch (member.status) {
      MemberStatus.checkedIn => (ref.t('checked_in'), M.primaryInk),
      MemberStatus.noShow => (ref.t('no_show'), M.danger),
      MemberStatus.cancelled => (ref.t('cancelled'), M.danger),
      _ => (ref.t('pending'), M.streakOrange),
    };
    final filled = member.status == MemberStatus.checkedIn;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isFirst ? Colors.transparent : M.cardBorder,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isLast ? Colors.transparent : M.cardBorder,
                      ),
                    ),
                  ],
                ),
                AnimatedContainer(
                  duration: Motion.slow,
                  curve: Motion.curve,
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? color : M.card,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, Gap.s12, Gap.s16, Gap.s12),
              child: Row(
                children: [
                  AvatarInitials(name, size: 32),
                  const SizedBox(width: Gap.s12),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(context).copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  StatusChip(label, color: color),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
