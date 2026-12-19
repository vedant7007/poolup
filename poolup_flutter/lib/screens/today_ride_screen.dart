import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../data/repo.dart' show useMock;
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../design/metro.dart';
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
      duration: const Duration(milliseconds: 350),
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
      backgroundColor: M.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Complete Ride', style: heading(22)),
              const SizedBox(height: 6),
              Text(
                'Enter any extra toll or pickup detour km. The server computes the exact cost split.',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tollCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Toll ₹',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detourCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Detour km',
                  suffixText: 'km',
                ),
              ),
              const SizedBox(height: 20),
              LimeButton(
                label: 'Submit & Complete',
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
        backgroundColor: Colors.transparent,
        title: Text('Today\'s Ride', style: heading(18)),
        actions: [
          IconButton(
            tooltip: 'Crew Details',
            icon: const Icon(Icons.groups_outlined, color: M.textPrimary),
            onPressed: () => context.push('/crew/1'),
          ),
        ],
      ),
      bottomNavigationBar: showDriverBar
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: _ride!.status == RideStatus.scheduled
                  ? LimeButton(
                      label: 'Start Ride',
                      icon: Icons.play_arrow_rounded,
                      loading: _submitting,
                      onPressed: _startRide,
                    )
                  : LimeButton(
                      label: 'Complete Ride',
                      icon: Icons.flag_rounded,
                      loading: _submitting,
                      onPressed: _openCompleteSheet,
                    ),
            )
          : null,
      body: SafeArea(
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 140)
            : _error != null
            ? ErrorStateView(title: _error!, onRetry: _loadRide)
            : _ride == null
            ? EmptyStateView(
                icon: '🚗',
                title: 'No ride today',
                subtitle: 'Plan your commute to get matched.',
                actionLabel: 'Plan Commute',
                onAction: () => context.push('/plan/new'),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  if (useMock) ...[
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Rider View'),
                          icon: Icon(Icons.person_rounded),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Driver View'),
                          icon: Icon(Icons.two_wheeler_rounded),
                        ),
                      ],
                      selected: {_driverMode},
                      onSelectionChanged: (v) =>
                          setState(() => _driverMode = v.first),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Enter(
                    child: HairCard(
                      glow: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TODAY\'S CREW', style: overline()),
                          const SizedBox(height: 6),
                          Text(
                            _crew?.name ?? 'Today\'s ride',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: heading(22),
                          ),
                          const SizedBox(height: 16),
                          MetroLine(
                            stations: [_routeEnd(0), _routeEnd(1)],
                            lit: _ride!.status == RideStatus.completed ? 2 : 1,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.verified_user_rounded, size: 16, color: M.primaryGreen),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'PIN check-in, so every ride is verified (no fake rides).',
                                  style: heading(13, color: M.textMuted),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Enter(
                    index: 1,
                    child: HairCard(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('RIDE STATUS', style: overline()),
                          const SizedBox(height: 12),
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
                  const SizedBox(height: 20),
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

  Widget _buildDriverView(BuildContext context) {
    final ride = _ride!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HairCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'RIDE PIN',
                      style: overline(color: M.primaryGreen),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy PIN',
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 20,
                      color: M.primaryGreen,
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
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final (i, d) in ride.pin.split('').indexed)
                    Expanded(
                      child: _FlapTile(
                        index: i,
                        child: Text(
                          d,
                          style: displayStyle(44, color: M.primaryGreen),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Share this PIN with your crew to verify check-in',
                textAlign: TextAlign.center,
                style: heading(13, color: M.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('Crew check-ins', style: heading(17))),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: M.primaryGreen,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text('LIVE · 5S', style: overline()),
          ],
        ),
        const SizedBox(height: 12),
        HairCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              if (_members.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No crew members yet.',
                    style: heading(14, color: M.textMuted),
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

    return HairCard(
      glow: alreadyCheckedIn,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                alreadyCheckedIn
                    ? Icons.check_circle_rounded
                    : Icons.pin_rounded,
                color: M.primaryGreen,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  alreadyCheckedIn
                      ? 'You are checked in'
                      : 'Enter 4-digit Ride PIN',
                  style: heading(18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alreadyCheckedIn
                ? 'Enjoy your commute with Sai Teja! Wait for the driver to complete the ride.'
                : 'Ask your driver Sai Teja for today\'s Ride PIN (Demo PIN: ${_ride?.pin ?? '4829'}).',
            style: heading(14, color: M.textMuted).copyWith(
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          if (!alreadyCheckedIn) ...[
            AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final dx =
                    (_shakeController.value * 16 - 8) *
                    (1 - _shakeController.value);
                return Transform.translate(offset: Offset(dx, 0), child: child);
              },
              child: Row(
                children: List.generate(4, (i) {
                  return Expanded(
                    child: _FlapTile(
                      index: i,
                      borderColor: _pinError != null ? M.danger : null,
                      child: TextField(
                        controller: _pinControllers[i],
                        focusNode: _pinFocus[i],
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        keyboardType: TextInputType.number,
                        cursorColor: M.primaryGreen,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: displayStyle(36, color: M.primaryGreen),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: M.danger,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _pinError!,
                      style: heading(13, color: M.danger),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            LimeButton(
              label: _submitting ? 'Checking in...' : 'Check In',
              icon: Icons.how_to_reg_rounded,
              loading: _submitting,
              onPressed: _checkIn,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: M.textMuted),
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
            LimeButton(
              label: 'Simulate Ride Completion',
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
          const SizedBox(height: 8),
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
    );
  }
}

/// Split-flap board tile: raised face, hairline, a thin split across the
/// middle, flips in on rotateX once (staggered by [index]).
class _FlapTile extends StatelessWidget {
  const _FlapTile({required this.child, this.index = 0, this.borderColor});

  final Widget child;
  final int index;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      height: 84,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor ?? M.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(child: child),
          const IgnorePointer(
            child: Divider(height: 1, thickness: 1.5, color: M.background),
          ),
        ],
      ),
    );
    if (reduceMotion(context)) return tile;
    final total = 420 + 110 * index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: Duration(milliseconds: total),
      curve: Interval(110 * index / total, 1, curve: Curves.easeOutBack),
      builder: (_, t, c) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(t * math.pi / 2),
        child: c,
      ),
      child: tile,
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
      MemberStatus.checkedIn => ('Checked in', M.primaryGreen),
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
            width: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: 3,
                        color: isFirst ? Colors.transparent : M.border,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: 3,
                        color: isLast ? Colors.transparent : M.border,
                      ),
                    ),
                  ],
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? color : M.background,
                    border: Border.all(color: color, width: 3),
                    boxShadow: filled
                        ? [
                            BoxShadow(
                              color: color.withAlpha(110),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: heading(15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SignalChip(label, color: color),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
