import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../data/repo.dart' show useMock;
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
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
        const SnackBar(content: Text('Checked in ✓ +5 PoolPoints!')),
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
              backgroundColor: PoolUpColors.danger,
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
              Text(
                'Complete Ride',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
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
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Submit & Complete'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today\'s Ride'),
        actions: [
          IconButton(
            tooltip: 'Crew Details',
            icon: const Icon(Icons.groups_outlined),
            onPressed: () => context.push('/crew/1'),
          ),
        ],
      ),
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
                padding: const EdgeInsets.all(16),
                children: [
                  if (useMock)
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
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _crew?.name ?? 'Today\'s ride',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          AnimatedRouteLine(
                            pickup: _routeEnd(0),
                            drop: _routeEnd(1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_driverMode)
                    _buildDriverView(context)
                  else
                    _buildRiderView(context),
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
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: PoolUpColors.primaryGreenSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: PoolUpColors.primaryGreen.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children: [
              const Text(
                '4-DIGIT RIDE PIN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ride.pin.split('').join('  '),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 38,
                  color: PoolUpColors.primaryGreenDark,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Share this PIN with your crew to verify check-in',
                style: TextStyle(
                  fontSize: 12,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Crew Check-ins',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text(
              'Live polling · 5s',
              style: TextStyle(fontSize: 12, color: PoolUpColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._members.map((m) {
          final statusText = switch (m.status) {
            MemberStatus.checkedIn => 'Checked in ✓',
            MemberStatus.noShow => 'No-show',
            MemberStatus.cancelled => 'Cancelled',
            _ => 'Pending',
          };
          final statusColor = switch (m.status) {
            MemberStatus.checkedIn => PoolUpColors.primaryGreenDark,
            MemberStatus.noShow ||
            MemberStatus.cancelled => PoolUpColors.danger,
            _ => PoolUpColors.streakOrange,
          };
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                child: Text((m.rider?.name ?? 'R').substring(0, 1)),
              ),
              title: Text(m.rider?.name ?? 'Rider ${m.riderId}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        if (ride.status == RideStatus.scheduled)
          ElevatedButton(
            onPressed: _submitting ? null : _startRide,
            child: const Text('Start Ride'),
          )
        else
          ElevatedButton(
            onPressed: _submitting ? null : _openCompleteSheet,
            child: const Text('Complete Ride'),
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              alreadyCheckedIn
                  ? 'You are checked in ✓'
                  : 'Enter 4-digit Ride PIN',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              alreadyCheckedIn
                  ? 'Enjoy your commute with Sai Teja! Wait for the driver to complete the ride.'
                  : 'Ask your driver Sai Teja for today\'s Ride PIN (Demo PIN: ${_ride?.pin ?? '4829'}).',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(4, (i) {
                    return SizedBox(
                      width: 64,
                      child: TextField(
                        controller: _pinControllers[i],
                        focusNode: _pinFocus[i],
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: Theme.of(context).textTheme.headlineMedium,
                        decoration: const InputDecoration(counterText: ''),
                        onChanged: (v) {
                          if (v.isNotEmpty && i < 3) {
                            _pinFocus[i + 1].requestFocus();
                          } else if (v.isEmpty && i > 0) {
                            _pinFocus[i - 1].requestFocus();
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
              if (_pinError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _pinError!,
                  style: const TextStyle(
                    color: PoolUpColors.danger,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submitting ? null : _checkIn,
                child: Text(_submitting ? 'Checking in...' : 'Check In'),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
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
              ElevatedButton(
                onPressed: () async {
                  final summaries = await ref
                      .read(repoProvider)
                      .completeRide(_rideId, 2, 0, 0.5);
                  ref.invalidate(dashboardProvider);
                  if (!context.mounted) return;
                  context.go('/ride/$_rideId/done', extra: summaries.first);
                },
                child: const Text('Simulate Ride Completion'),
              ),
            ],
            const Divider(height: 28),
            OutlinedButton(
              onPressed: _submitting ? null : _cancelRide,
              style: OutlinedButton.styleFrom(
                foregroundColor: PoolUpColors.danger,
                side: const BorderSide(color: PoolUpColors.danger),
              ),
              child: const Text('Can\'t make it'),
            ),
          ],
        ),
      ),
    );
  }
}
