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
    final payee = s.counterpartyName ?? 'Sai Teja';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _FadeIn(child: _AmountHero(split: s, payee: payee)),
            const SizedBox(height: 16),
            _FadeIn(
              delay: 80,
              child: _SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.receipt_long_rounded,
                            size: 20, color: PoolUpColors.primaryGreen),
                        SizedBox(width: 8),
                        Text(
                          'Transparent breakdown',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _Row('Distance', '${dist.toStringAsFixed(1)} km'),
                    _Row('Vehicle mileage',
                        '${mileage.toStringAsFixed(0)} km/l'),
                    _Row('Petrol rate', '₹${petrol.toStringAsFixed(2)}/l'),
                    _Row('Fuel cost', '₹${fuelCost.toStringAsFixed(2)}'),
                    _Row('Toll', '₹${toll.toStringAsFixed(2)}'),
                    _Row('Detour', '${detour.toStringAsFixed(1)} km'),
                    const _DashedDivider(),
                    _Row('Total ride cost', '₹${total.toStringAsFixed(2)}',
                        bold: true),
                    _Row('Shared among',
                        '$people people (driver pays own share)'),
                    _Row('Your share', '₹${s.amount.toStringAsFixed(2)}',
                        bold: true, accent: true),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: PoolUpColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_user_rounded,
                              size: 16, color: _muted),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Cost-sharing only. PoolUp never adds a profit fare.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (kIsWeb) ...[
              const SizedBox(height: 16),
              _FadeIn(
                delay: 160,
                child: _SoftCard(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: PoolUpColors.border),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: QrImageView(
                          data: s.upiLink,
                          version: QrVersions.auto,
                          size: 160,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Scan with any UPI app',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${s.amount.toStringAsFixed(2)} to $payee',
                        style: const TextStyle(fontSize: 13, color: _muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _BigButton(
              onPressed: _payWithUpi,
              icon: Icons.qr_code_2_rounded,
              label: 'Pay with UPI',
            ),
            const SizedBox(height: 12),
            if (s.status == SplitStatus.unpaid)
              _BigButton(
                onPressed: _busy ? null : _markPaid,
                icon: Icons.check_circle_outline_rounded,
                label: 'I\'ve Paid',
                outlined: true,
              )
            else if (s.status == SplitStatus.paidClaimed)
              _BigButton(
                onPressed: _busy ? null : _confirmReceived,
                icon: Icons.task_alt_rounded,
                label: 'Confirm Received (Driver)',
                outlined: true,
              ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _busy ? null : _openDisputeSheet,
                icon: const Icon(Icons.flag_outlined,
                    size: 18, color: PoolUpColors.danger),
                label: const Text(
                  'Raise dispute',
                  style: TextStyle(color: PoolUpColors.danger),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _ink = Color(0xFF0F172A);
const _body = Color(0xFF334155);
const _muted = Color(0xFF64748B);

class _SoftCard extends StatelessWidget {
  final Widget child;

  const _SoftCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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

class _AmountHero extends StatelessWidget {
  final Split split;
  final String payee;

  const _AmountHero({required this.split, required this.payee});

  (String, IconData) get _status => switch (split.status) {
        SplitStatus.unpaid => ('Unpaid', Icons.schedule_rounded),
        SplitStatus.paidClaimed => ('Awaiting driver', Icons.hourglass_top_rounded),
        SplitStatus.settled => ('Settled', Icons.check_circle_rounded),
        SplitStatus.disputed => ('Disputed', Icons.flag_rounded),
      };

  @override
  Widget build(BuildContext context) {
    final (label, icon) = _status;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF0EA5E9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3316A34A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your share',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '₹${split.amount.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.account_circle_rounded,
                  size: 18, color: Color(0xE6FFFFFF)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Payable to $payee',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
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
              (_) => const SizedBox(
                width: 4,
                height: 1,
                child: ColoredBox(color: PoolUpColors.border),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool outlined;

  const _BigButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    const text = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: PoolUpColors.primaryGreenDark,
                side: const BorderSide(
                    color: PoolUpColors.primaryGreen, width: 1.5),
                shape: shape,
                textStyle: text,
              ),
            )
          : ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                backgroundColor: PoolUpColors.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: shape,
                textStyle: text,
              ),
            ),
    );
  }
}

class _FadeIn extends StatelessWidget {
  final Widget child;
  final int delay;

  const _FadeIn({required this.child, this.delay = 0});

  @override
  Widget build(BuildContext context) {
    final total = 450 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      child: child,
      builder: (context, v, child) {
        // Hold for `delay` ms, then ease in over the remaining 450 ms.
        final t = Curves.easeOutCubic
            .transform(((v * total - delay) / 450).clamp(0.0, 1.0));
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: child,
          ),
        );
      },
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
              style: TextStyle(
                fontSize: 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: bold ? _ink : _body,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: accent ? 16 : 14,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: accent ? PoolUpColors.primaryGreenDark : _ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
