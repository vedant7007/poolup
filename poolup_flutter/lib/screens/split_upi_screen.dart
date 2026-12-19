import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Split;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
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
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Scan with any UPI app'),
          content: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(
                  data: s.upiLink,
                  version: QrVersions.auto,
                  size: 200,
                ),
                const SizedBox(height: 12),
                Text(
                  '₹${s.amount.toStringAsFixed(2)} to ${s.counterpartyName ?? 'Driver'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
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
      final updated =
          await ref.read(repoProvider).markPaid(_split!.id, riderId);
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
      final updated =
          await ref.read(repoProvider).confirmReceived(_split!.id, ref.read(sessionProvider).riderId ?? 1);
      ref.invalidate(mySplitsProvider);
      if (!mounted) return;
      setState(() {
        _split = updated;
        _busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment settled ✓')),
      );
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Raise Dispute',
                  style: Theme.of(ctx).textTheme.headlineMedium),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: reason,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: const [
                  DropdownMenuItem(
                      value: 'wrongDistance', child: Text('Wrong distance')),
                  DropdownMenuItem(
                      value: 'tollNotTaken', child: Text('Toll not taken')),
                  DropdownMenuItem(
                      value: 'didNotRide', child: Text('Did not ride')),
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
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Submit Dispute'),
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
      await ref.read(repoProvider).raiseDispute(
            _split!.id,
            riderId,
            reason,
            noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
          );
      ref.invalidate(myDisputesProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dispute submitted.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cost Split & UPI'),
        actions: [
          TextButton(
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
                    : _buildContent(context, _split!),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Split s) {
    final ride = s.ride;
    final dist = ride?.distanceKm ?? 18.6;
    final mileage = s.vehicleMileage ?? 45.0;
    final petrol = ride?.petrolPrice ?? 115.69;
    final toll = ride?.tollCost ?? 0.0;
    final detour = ride?.detourKm ?? 0.5;
    final total = ride?.totalCost ?? 96.0;
    final people = s.participantCount ?? 2;
    final fuelCost = (total - toll).clamp(0.0, 9999.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: PoolUpColors.primaryGreenSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text(
                'YOUR SHARE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '₹${s.amount.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: PoolUpColors.primaryGreenDark,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Payable to ${s.counterpartyName ?? 'Sai Teja'} · ${s.status.name.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 13,
                  color: PoolUpColors.primaryGreenDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Transparent Breakdown',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _Row('Distance', '${dist.toStringAsFixed(1)} km'),
                _Row('Vehicle mileage', '${mileage.toStringAsFixed(0)} km/l'),
                _Row('Petrol rate', '₹${petrol.toStringAsFixed(2)}/l'),
                _Row('Fuel cost', '₹${fuelCost.toStringAsFixed(2)}'),
                _Row('Toll', '₹${toll.toStringAsFixed(2)}'),
                _Row('Detour', '${detour.toStringAsFixed(1)} km'),
                const Divider(height: 18),
                _Row('Total ride cost', '₹${total.toStringAsFixed(2)}',
                    bold: true),
                _Row('Shared among', '$people people (driver pays own share)'),
                _Row('Your share', '₹${s.amount.toStringAsFixed(2)}',
                    bold: true),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PoolUpColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Cost-sharing only. PoolUp never adds a profit fare.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PoolUpColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (kIsWeb) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  QrImageView(
                    data: s.upiLink,
                    version: QrVersions.auto,
                    size: 160,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Scan with any UPI app',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: PoolUpColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _payWithUpi,
          icon: const Icon(Icons.qr_code_2_rounded),
          label: const Text('Pay with UPI'),
        ),
        const SizedBox(height: 10),
        if (s.status == SplitStatus.unpaid)
          OutlinedButton(
            onPressed: _busy ? null : _markPaid,
            child: const Text('I\'ve Paid'),
          )
        else if (s.status == SplitStatus.paidClaimed)
          OutlinedButton(
            onPressed: _busy ? null : _confirmReceived,
            child: const Text('Confirm Received (Driver)'),
          ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: _busy ? null : _openDisputeSheet,
          child: const Text(
            'Raise Dispute',
            style: TextStyle(color: PoolUpColors.danger),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? PoolUpColors.textPrimary : PoolUpColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: PoolUpColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
