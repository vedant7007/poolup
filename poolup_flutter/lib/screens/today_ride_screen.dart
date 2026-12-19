import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../data/repo.dart' show useMock;
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../design/metro.dart';
import '../features/tour/tour_target.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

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
        _error = errorText(e, 'Couldn\'t load today\'s ride.');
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
      setState(() => _pinError = 'Enter all 4 PIN digits.');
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
        const SnackBar(content: Text('Checked in · +5 PoolPoints')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _pinError = errorText(e, 'Check-in failed');
      });
      _shakeController.forward(from: 0);
    }
  }

  Future<void> _cancelRide() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Can\'t make it today?'),
        content: const Text(
          'Cancelling close to departure affects your reliability score and notifies backup commuters.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay in ride'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: M.danger,
              foregroundColor: M.onPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancel ride'),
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
              Text('Complete ride', style: AppText.title(ctx)),
              const SizedBox(height: Gap.s4),
              Text(
                'Enter any extra toll or pickup detour km. The server computes the exact cost split.',
                style: AppText.body(ctx).copyWith(color: M.secondary),
              ),
              const SizedBox(height: Gap.s16),
              TextField(
                controller: tollCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Toll',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: Gap.s12),
              TextField(
                controller: detourCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Detour',
                  suffixText: 'km',
                ),
              ),
              const SizedBox(height: Gap.s24),
              PrimaryButton(
                label: 'Submit and complete',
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
            summaries.first,
      );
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
        title: const Text('Today\'s ride'),
        actions: [
          IconButton(
            tooltip: 'Crew details',
            icon: Icon(Icons.groups_outlined, color: M.ink),
            onPressed: () => context.push('/crew/1'),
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
                        label: 'Start ride',
                        icon: Icons.play_arrow_rounded,
                        loading: _submitting,
                        onPressed: _startRide,
                      )
                    : PrimaryButton(
                        label: 'Complete ride',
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
                title: 'No ride today',
                subtitle: 'Plan your commute to get matched.',
                actionLabel: 'Plan commute',
                onAction: () => context.push('/plan/new'),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  Gap.s8,
                  Gap.screen,
                  Gap.s32,
                ),
                children: [
                  if (useMock) ...[
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Rider view'),
                          icon: Icon(Icons.person_rounded),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Driver view'),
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
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ride status', style: AppText.headline(context)),
                          const SizedBox(height: Gap.s8),
                          MetroLine(
                            stations: const [
                              'Booked',
                              'Checked in',
                              'On the way',
                              'Arrived',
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
                ],
              ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Today\'s crew', style: AppText.caption(context)),
          const SizedBox(height: Gap.s4),
          Text(
            _crew?.name ?? 'Today\'s ride',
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
                  'PIN check-in, so every ride is verified (no fake rides).',
                  style: AppText.label(context).copyWith(color: M.secondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
                      child: Text('Ride PIN', style: AppText.headline(context)),
                    ),
                    IconButton(
                      tooltip: 'Copy PIN',
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 20,
                        color: M.primaryInk,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: ride.pin));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('PIN copied')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: Gap.s8),
                Row(
                  children: [
                    for (final d in ride.pin.split(''))
                      Expanded(
                        child: _PinTile(
                          child: Text(
                            d,
                            style: AppText.display(context).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.s12),
                Text(
                  'Share this PIN with your crew to verify check-in',
                  textAlign: TextAlign.center,
                  style: AppText.caption(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.s24),
        Row(
          children: [
            Expanded(
              child: Text('Crew check-ins', style: AppText.headline(context)),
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
            Text('Live, updates every 5s', style: AppText.caption(context)),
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
                    'No crew members yet.',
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

  /// "Kondapur → HITEC 8:30" → Kondapur / HITEC.
  String _routeEnd(int i) {
    final parts = (_crew?.name ?? '').split('→');
    if (parts.length < 2) return i == 0 ? 'Pickup' : 'Drop';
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
                        ? 'You are checked in'
                        : 'Enter the 4-digit ride PIN',
                    style: AppText.headline(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.s8),
            Text(
              alreadyCheckedIn
                  ? 'Enjoy your commute with Sai Teja. Wait for the driver to complete the ride.'
                  : 'Ask your driver Sai Teja for today\'s ride PIN (demo PIN: ${_ride?.pin ?? '4829'}).',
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
                      child: _PinTile(
                        borderColor: _pinError != null ? M.danger : null,
                        child: TextField(
                          controller: _pinControllers[i],
                          focusNode: _pinFocus[i],
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          keyboardType: TextInputType.number,
                          cursorColor: M.primaryInk,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: AppText.display(context),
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
                label: _submitting ? 'Checking in...' : 'Check in',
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
                  child: Text('Fill demo PIN (${_ride?.pin ?? '4829'})'),
                ),
              ),
            ] else if (useMock) ...[
              PrimaryButton(
                label: 'Simulate ride completion',
                icon: Icons.flag_rounded,
                onPressed: () async {
                  final summaries = await ref
                      .read(repoProvider)
                      .completeRide(_rideId, 2, 0, 0.5);
                  ref.invalidate(dashboardProvider);
                  if (!context.mounted) return;
                  context.go('/ride/$_rideId/done', extra: summaries.first);
                },
              ),
            ],
            const SizedBox(height: Gap.s4),
            Center(
              child: TextButton.icon(
                onPressed: _submitting ? null : _cancelRide,
                style: TextButton.styleFrom(foregroundColor: M.danger),
                icon: const Icon(Icons.event_busy_rounded, size: 18),
                label: const Text('Can\'t make it today?'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// PIN digit tile: inset fill with a hairline border.
class _PinTile extends StatelessWidget {
  const _PinTile({required this.child, this.borderColor});

  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.curve,
      height: 64,
      margin: const EdgeInsets.symmetric(horizontal: Gap.s4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(Gap.buttonRadius),
        border: Border.all(color: borderColor ?? M.cardBorder),
      ),
      child: child,
    );
  }
}

/// Crew member as a station on a vertical line.
class _MemberStation extends StatelessWidget {
  const _MemberStation({
    required this.member,
    required this.isFirst,
    required this.isLast,
  });

  final RideMember member;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final name = member.rider?.name ?? 'Rider ${member.riderId}';
    final (label, color) = switch (member.status) {
      MemberStatus.checkedIn => ('Checked in', M.primaryInk),
      MemberStatus.noShow => ('No-show', M.danger),
      MemberStatus.cancelled => ('Cancelled', M.danger),
      _ => ('Pending', M.streakOrange),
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
