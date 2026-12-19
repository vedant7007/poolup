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
      backgroundColor: PoolUpColors.background,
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                  _FadeSlideIn(
                    child: _PremiumCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const _TintedIcon(
                                icon: Icons.route_rounded,
                                color: PoolUpColors.primaryGreen,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'TODAY\'S CREW',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                        color: _muted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _crew?.name ?? 'Today\'s ride',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AnimatedRouteLine(
                            pickup: _routeEnd(0),
                            drop: _routeEnd(1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _FadeSlideIn(
                    delayMs: 120,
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
        _PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'RIDE PIN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: PoolUpColors.primaryGreenDark,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy PIN',
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 20,
                      color: PoolUpColors.primaryGreenDark,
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
                  for (final d in ride.pin.split(''))
                    Expanded(
                      child: Container(
                        height: 76,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: PoolUpColors.primaryGreenSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: PoolUpColors.primaryGreen.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color: PoolUpColors.primaryGreenDark,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Share this PIN with your crew to verify check-in',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: _muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Crew check-ins',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: PoolUpColors.primaryGreen,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Live · 5s',
              style: TextStyle(fontSize: 12, color: _muted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _PremiumCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              if (_members.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No crew members yet.',
                    style: TextStyle(color: _muted),
                  ),
                ),
              for (var i = 0; i < _members.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 68,
                    color: PoolUpColors.border,
                  ),
                _MemberRow(member: _members[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (ride.status == RideStatus.scheduled)
          _PrimaryButton(
            label: 'Start Ride',
            icon: Icons.play_arrow_rounded,
            onPressed: _submitting ? null : _startRide,
          )
        else
          _PrimaryButton(
            label: 'Complete Ride',
            icon: Icons.flag_rounded,
            onPressed: _submitting ? null : _openCompleteSheet,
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

    return _PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _TintedIcon(
                icon: alreadyCheckedIn
                    ? Icons.check_circle_rounded
                    : Icons.pin_rounded,
                color: PoolUpColors.primaryGreen,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  alreadyCheckedIn
                      ? 'You are checked in'
                      : 'Enter 4-digit Ride PIN',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alreadyCheckedIn
                ? 'Enjoy your commute with Sai Teja! Wait for the driver to complete the ride.'
                : 'Ask your driver Sai Teja for today\'s Ride PIN (Demo PIN: ${_ride?.pin ?? '4829'}).',
            style: const TextStyle(fontSize: 14, height: 1.4, color: _body),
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: TextField(
                        controller: _pinControllers[i],
                        focusNode: _pinFocus[i],
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: PoolUpColors.background,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 18,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: _pinError != null
                                  ? PoolUpColors.danger
                                  : PoolUpColors.border,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: PoolUpColors.primaryGreen,
                              width: 2,
                            ),
                          ),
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
                    color: PoolUpColors.danger,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _pinError!,
                      style: const TextStyle(
                        color: PoolUpColors.danger,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            _PrimaryButton(
              label: _submitting ? 'Checking in...' : 'Check In',
              icon: Icons.how_to_reg_rounded,
              onPressed: _submitting ? null : _checkIn,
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
            _PrimaryButton(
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
              style: TextButton.styleFrom(
                foregroundColor: PoolUpColors.danger,
              ),
              icon: const Icon(Icons.event_busy_rounded, size: 18),
              label: const Text('Can\'t make it today?'),
            ),
          ),
        ],
      ),
    );
  }
}

const _ink = Color(0xFF0F172A);
const _body = Color(0xFF334155);
const _muted = Color(0xFF64748B);

class _PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _PremiumCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const _FadeSlideIn({required this.child, this.delayMs = 0});

  @override
  Widget build(BuildContext context) {
    final total = 450 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _TintedIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _TintedIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  final RideMember member;

  const _MemberRow({required this.member});

  @override
  Widget build(BuildContext context) {
    final name = member.rider?.name ?? 'Rider ${member.riderId}';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final (label, color, icon) = switch (member.status) {
      MemberStatus.checkedIn => (
        'Checked in',
        PoolUpColors.primaryGreenDark,
        Icons.check_circle_rounded,
      ),
      MemberStatus.noShow => (
        'No-show',
        PoolUpColors.danger,
        Icons.cancel_rounded,
      ),
      MemberStatus.cancelled => (
        'Cancelled',
        PoolUpColors.danger,
        Icons.cancel_rounded,
      ),
      _ => ('Pending', const Color(0xFFF59E0B), Icons.schedule_rounded),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: PoolUpColors.primaryGreenSoft,
            child: Text(
              initials.isEmpty ? 'R' : initials,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: PoolUpColors.primaryGreenDark,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
