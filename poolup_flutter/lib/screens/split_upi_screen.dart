import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Split;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/state_views.dart';

class SplitUpiScreen extends ConsumerStatefulWidget {
  final int splitId;

  const SplitUpiScreen({super.key, required this.splitId});

  @override
  ConsumerState<SplitUpiScreen> createState() => _SplitUpiScreenState();
}

class _SplitUpiScreenState extends ConsumerState<SplitUpiScreen> {
  Split? _split;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final s = await ref.read(repoProvider).getSplit(widget.splitId);
      if (!mounted) return;
      setState(() {
        _split = s;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Couldn\'t load fare split.';
      });
    }
  }

  Future<void> _payWithUpi() async {
    final s = _split;
    if (s == null) return;
    if (kIsWeb) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: M.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: M.border),
          ),
          title: Text('Scan with any UPI app', style: heading(18)),
          content: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LimeQr(data: s.upiLink, size: 200),
                const SizedBox(height: 12),
                Text(
                  '₹${s.amount.toStringAsFixed(2)} to ${s.counterpartyName ?? 'Driver'}',
                  style: heading(14, color: M.textMuted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: M.limeInk),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    final uri = Uri.parse(s.upiLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No UPI app found on this device.')),
      );
    }
  }

  Future<void> _markPaid() async {
    if (_split == null) return;
    setState(() => _busy = true);
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final updated = await ref
          .read(repoProvider)
          .markPaid(_split!.id, riderId);
      ref.invalidate(mySplitsProvider);
      if (!mounted) return;
      setState(() {
        _split = updated;
        _busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marked as paid! Waiting for driver.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmReceived() async {
    if (_split == null) return;
    setState(() => _busy = true);
    try {
      final updated = await ref
          .read(repoProvider)
          .confirmReceived(
            _split!.id,
            ref.read(sessionProvider).riderId ?? 1,
          );
      ref.invalidate(mySplitsProvider);
      if (!mounted) return;
      setState(() {
        _split = updated;
        _busy = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment settled ✓')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openDisputeSheet() async {
    if (_split == null) return;
    String reason = 'wrongDistance';
    final noteCtrl = TextEditingController();
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: M.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: M.border),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('RAISE DISPUTE', style: overline(color: M.danger)),
              const SizedBox(height: 6),
              Text('What went wrong?', style: heading(22)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: reason,
                dropdownColor: M.raised,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: const [
                  DropdownMenuItem(
                    value: 'wrongDistance',
                    child: Text('Wrong distance'),
                  ),
                  DropdownMenuItem(
                    value: 'tollNotTaken',
                    child: Text('Toll not taken'),
                  ),
                  DropdownMenuItem(
                    value: 'didNotRide',
                    child: Text('Did not ride'),
                  ),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (v) =>
                    setModalState(() => reason = v ?? 'wrongDistance'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  hintText: 'Add details for the driver...',
                ),
              ),
              const SizedBox(height: 18),
              LimeButton(
                label: 'Submit dispute',
                icon: Icons.flag_rounded,
                color: M.danger,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      ),
    );

    if (submitted != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      await ref
          .read(repoProvider)
          .raiseDispute(
            _split!.id,
            riderId,
            reason,
            noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
          );
      ref.invalidate(myDisputesProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Dispute submitted.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: M.textPrimary,
        title: Text('Fare split', style: heading(18)),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: M.limeInk),
            onPressed: () => context.push('/payments'),
            child: const Text('All Payments'),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 130)
            : _error != null
            ? ErrorStateView(title: _error!, onRetry: _load)
            : _split == null
            ? const EmptyStateView(
                icon: '🧾',
                title: 'Split not found',
                subtitle: 'You\'re all settled up ✓',
              )
            : _buildContent(_split!),
      ),
    );
  }

  Widget _buildContent(Split s) {
    final ride = s.ride;
    final dist = ride?.distanceKm ?? 18.6;
    final mileage = s.vehicleMileage ?? 45.0;
    final petrol = ride?.petrolPrice ?? 115.69;
    final toll = ride?.tollCost ?? 0.0;
    final detour = ride?.detourKm ?? 0.5;
    final total = ride?.totalCost ?? 96.0;
    final people = s.participantCount ?? 2;
    final fuelCost = (total - toll).clamp(0.0, 9999.0);
    final payee = s.counterpartyName ?? 'Sai Teja';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Enter(
              child: _Receipt(
                split: s,
                payee: payee,
                rows: [
                  _Row('Distance', '${dist.toStringAsFixed(1)} km'),
                  _Row(
                    'Vehicle mileage',
                    '${mileage.toStringAsFixed(0)} km/l',
                  ),
                  _Row('Petrol rate', '₹${petrol.toStringAsFixed(2)}/l'),
                  _Row('Fuel cost', '₹${fuelCost.toStringAsFixed(2)}'),
                  _Row('Toll', '₹${toll.toStringAsFixed(2)}'),
                  _Row('Detour', '${detour.toStringAsFixed(1)} km'),
                  const _DashedDivider(),
                  _Row(
                    'Total ride cost',
                    '₹${total.toStringAsFixed(2)}',
                    bold: true,
                  ),
                  _Row('Shared among', '$people people (driver pays own share)'),
                  _Row(
                    'Your share',
                    '₹${s.amount.toStringAsFixed(2)}',
                    bold: true,
                    accent: true,
                  ),
                ],
              ),
            ),
            if (kIsWeb) ...[
              const SizedBox(height: 16),
              Enter(
                index: 1,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: M.primaryGreen,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: M.limeGlow,
                  ),
                  child: Column(
                    children: [
                      _LimeQr(data: s.upiLink, size: 168),
                      const SizedBox(height: 12),
                      Text(
                        'SCAN WITH ANY UPI APP',
                        style: overline(color: M.onLime),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${s.amount.toStringAsFixed(2)} to $payee',
                        textAlign: TextAlign.center,
                        style: heading(15, color: M.onLime),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Enter(
              index: 2,
              child: LimeButton(
                onPressed: _payWithUpi,
                icon: Icons.qr_code_2_rounded,
                label: 'Pay with UPI',
              ),
            ),
            const SizedBox(height: 12),
            if (s.status == SplitStatus.unpaid)
              Enter(
                index: 3,
                child: LimeButton(
                  onPressed: _markPaid,
                  loading: _busy,
                  icon: Icons.check_circle_outline_rounded,
                  label: 'I\'ve Paid',
                ),
              )
            else if (s.status == SplitStatus.paidClaimed)
              Enter(
                index: 3,
                child: LimeButton(
                  onPressed: _confirmReceived,
                  loading: _busy,
                  icon: Icons.task_alt_rounded,
                  label: 'Confirm Received (Driver)',
                ),
              ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: M.danger),
                onPressed: _busy ? null : _openDisputeSheet,
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: const Text('Raise dispute'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// QR in dark modules on a lime ground.
class _LimeQr extends StatelessWidget {
  const _LimeQr({required this.data, required this.size});
  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => QrImageView(
    data: data,
    version: QrVersions.auto,
    size: size,
    // Light: classic dark-on-white so every scanner reads it.
    backgroundColor: M.isDark ? M.primaryGreen : Colors.white,
    eyeStyle: QrEyeStyle(
      eyeShape: QrEyeShape.square,
      color: M.isDark ? M.onLime : M.textPrimary,
    ),
    dataModuleStyle: QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.square,
      color: M.isDark ? M.onLime : M.textPrimary,
    ),
  );
}

/// Ticket-style receipt: share header, perforation, breakdown body.
class _Receipt extends StatelessWidget {
  final Split split;
  final String payee;
  final List<Widget> rows;

  const _Receipt({
    required this.split,
    required this.payee,
    required this.rows,
  });

  (String, Color) get _status => switch (split.status) {
    SplitStatus.unpaid => ('Unpaid', M.streakOrange),
    SplitStatus.paidClaimed => ('Awaiting driver', M.info),
    SplitStatus.settled => ('Settled', M.limeInk),
    SplitStatus.disputed => ('Disputed', M.danger),
  };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _status;
    return Container(
      decoration: BoxDecoration(
        color: M.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: M.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('YOUR SHARE', style: overline())),
                    SignalChip(label, color: color),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.balance_rounded, size: 16, color: M.primaryGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Fair fuel cost-split, not a fare. Legal cost-sharing via UPI.',
                        style: heading(13, color: M.textMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '₹${split.amount.toStringAsFixed(0)}',
                    style: displayStyle(56, color: M.limeInk),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Payable to $payee',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: heading(16),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 20,
            child: CustomPaint(painter: _Perforation()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TRANSPARENT BREAKDOWN', style: overline()),
                const SizedBox(height: 10),
                ...rows,
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      size: 16,
                      color: M.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Cost-sharing only. PoolUp never adds a profit fare.',
                        style: heading(12, color: M.textMuted).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal tear line with half-circle notches bitten out of both edges.
class _Perforation extends CustomPainter {
  const _Perforation();

  @override
  void paint(Canvas canvas, Size size) {
    const r = 10.0;
    final y = size.height / 2;
    final dash = Paint()
      ..color = M.border
      ..strokeWidth = 1.5;
    for (var x = r + 6; x < size.width - r - 6; x += 9) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 5, size.width - r - 6), y),
        dash,
      );
    }
    final hole = Paint()..color = M.background;
    final rim = Paint()
      ..color = M.border
      ..style = PaintingStyle.stroke;
    for (final (cx, start) in [
      (-1.0, -math.pi / 2),
      (size.width + 1, math.pi / 2),
    ]) {
      final c = Offset(cx, y);
      canvas.drawCircle(c, r, hole);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        start,
        math.pi,
        false,
        rim,
      );
    }
  }

  @override
  bool shouldRepaint(_Perforation old) => false;
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, c) {
          final count = (c.maxWidth / 8).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count,
              (_) => SizedBox(
                width: 4,
                height: 1,
                child: ColoredBox(color: M.border),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool accent;

  const _Row(this.label, this.value, {this.bold = false, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: heading(
                14,
                color: bold ? M.textPrimary : M.textMuted,
              ).copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: heading(
                accent ? 17 : 14,
                color: accent ? M.limeInk : M.textPrimary,
              ).copyWith(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
