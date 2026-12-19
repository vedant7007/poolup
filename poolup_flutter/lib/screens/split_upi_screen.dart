import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Split;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/metro.dart';
import '../features/tour/tour_target.dart';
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
          title: const Text('Scan with any UPI app'),
          content: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _UpiQr(data: s.upiLink, size: 200),
                const SizedBox(height: Gap.s12),
                Text(
                  '₹${s.amount.toStringAsFixed(2)} to ${s.counterpartyName ?? 'Driver'}',
                  style: AppText.label(ctx).copyWith(color: M.secondary),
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
        const SnackBar(
          content: Text('Marked as paid. Waiting for the driver to confirm.'),
        ),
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
      ).showSnackBar(const SnackBar(content: Text('Payment settled')));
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
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s24,
            Gap.screen,
            MediaQuery.of(ctx).viewInsets.bottom + Gap.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('What went wrong?', style: AppText.title(ctx)),
              const SizedBox(height: Gap.s4),
              Text(
                'Tell the driver what to fix. We review every dispute.',
                style: AppText.caption(ctx),
              ),
              const SizedBox(height: Gap.s16),
              DropdownButtonFormField<String>(
                initialValue: reason,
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
              const SizedBox(height: Gap.s12),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  hintText: 'Add details for the driver...',
                ),
              ),
              const SizedBox(height: Gap.s24),
              PrimaryButton(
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
        title: const Text('Fare split'),
        actions: [
          TextLink('All payments', onTap: () => context.push('/payments')),
          const SizedBox(width: Gap.s8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 130)
            : _error != null
            ? ErrorStateView(title: _error!, onRetry: _load)
            : _split == null
            ? const EmptyStateView(
                icon: '🧾',
                title: 'Split not found',
                subtitle: 'You\'re all settled up.',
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
          padding: const EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s8,
            Gap.screen,
            Gap.s32,
          ),
          children: [
            Enter(
              child: TourTarget(
                id: 'split',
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
                    _Row(
                      'Shared among',
                      '$people people (driver pays own share)',
                    ),
                    _Row(
                      'Your share',
                      '₹${s.amount.toStringAsFixed(2)}',
                      bold: true,
                      accent: true,
                    ),
                  ],
                ),
              ),
            ),
            if (kIsWeb) ...[
              const SizedBox(height: Gap.s12),
              Enter(
                index: 1,
                child: AppCard(
                  padding: const EdgeInsets.all(Gap.s24),
                  child: Column(
                    children: [
                      _UpiQr(data: s.upiLink, size: 168),
                      const SizedBox(height: Gap.s16),
                      Text(
                        'Scan with any UPI app',
                        style: AppText.headline(context),
                      ),
                      const SizedBox(height: Gap.s4),
                      Text(
                        '₹${s.amount.toStringAsFixed(2)} to $payee',
                        textAlign: TextAlign.center,
                        style: AppText.caption(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: Gap.s24),
            Enter(
              index: 2,
              child: PrimaryButton(
                onPressed: _payWithUpi,
                icon: Icons.qr_code_2_rounded,
                label: 'Pay with UPI',
              ),
            ),
            if (s.status == SplitStatus.unpaid) ...[
              const SizedBox(height: Gap.s12),
              Enter(
                index: 3,
                child: SecondaryButton(
                  onPressed: _busy ? null : _markPaid,
                  icon: Icons.check_circle_outline_rounded,
                  label: _busy ? 'Saving…' : 'I\'ve paid',
                ),
              ),
            ] else if (s.status == SplitStatus.paidClaimed) ...[
              const SizedBox(height: Gap.s12),
              Enter(
                index: 3,
                child: SecondaryButton(
                  onPressed: _busy ? null : _confirmReceived,
                  icon: Icons.task_alt_rounded,
                  label: _busy ? 'Saving…' : 'Confirm received (driver)',
                ),
              ),
            ],
            const SizedBox(height: Gap.s8),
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

/// UPI QR. Always dark modules on white so every scanner reads it
/// (deliberate exception to the token-only colour rule).
class _UpiQr extends StatelessWidget {
  const _UpiQr({required this.data, required this.size});
  final String data;
  final double size;

  static const _ink = Color(0xFF0B0D12);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Gap.s12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(Gap.s12),
    ),
    child: QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      padding: EdgeInsets.zero,
      backgroundColor: Colors.white,
      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: _ink),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: _ink,
      ),
    ),
  );
}

/// Receipt card: share header, then the transparent breakdown.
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
    SplitStatus.settled => ('Settled', M.primaryInk),
    SplitStatus.disputed => ('Disputed', M.danger),
  };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _status;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TourTarget(
            id: 'fuel_split',
            child: Padding(
              padding: const EdgeInsets.all(Gap.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your share',
                          style: AppText.label(
                            context,
                          ).copyWith(color: M.secondary),
                        ),
                      ),
                      StatusChip(label, color: color),
                    ],
                  ),
                  const SizedBox(height: Gap.s8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '₹${split.amount.toStringAsFixed(0)}',
                      style: AppText.heroNumber(size: 48, color: M.ink),
                    ),
                  ),
                  const SizedBox(height: Gap.s4),
                  Text(
                    'Payable to $payee',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(context),
                  ),
                  const SizedBox(height: Gap.s12),
                  Container(
                    padding: const EdgeInsets.all(Gap.s12),
                    decoration: BoxDecoration(
                      color: M.primaryGreenSoft,
                      borderRadius: BorderRadius.circular(Gap.s12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.balance_rounded,
                          size: 18,
                          color: M.primaryInk,
                        ),
                        const SizedBox(width: Gap.s8),
                        Expanded(
                          child: Text(
                            'Fair fuel cost-split, not a fare. Legal cost-sharing via UPI.',
                            style: AppText.label(
                              context,
                            ).copyWith(color: M.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: M.cardBorder),
          Padding(
            padding: const EdgeInsets.all(Gap.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Breakdown', style: AppText.headline(context)),
                const SizedBox(height: Gap.s8),
                ...rows,
                const SizedBox(height: Gap.s12),
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: M.muted,
                    ),
                    const SizedBox(width: Gap.s8),
                    Expanded(
                      child: Text(
                        'Cost-sharing only. PoolUp never adds a profit fare.',
                        style: AppText.caption(context),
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

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Gap.s8),
    child: Divider(height: 1, thickness: 1, color: M.cardBorder),
  );
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool accent;

  const _Row(this.label, this.value, {this.bold = false, this.accent = false});

  @override
  Widget build(BuildContext context) {
    final base = AppText.body(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: base.copyWith(
                color: bold ? M.ink : M.secondary,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: Gap.s12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (accent ? AppText.headline(context) : base).copyWith(
                color: accent ? M.primaryInk : M.ink,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
