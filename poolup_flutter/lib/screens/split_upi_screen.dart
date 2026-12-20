import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Split;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/metro.dart';
import '../features/tour/tour_target.dart';
import '../l10n/locale_provider.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';
import '../widgets/whatsapp.dart';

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

  /// For callbacks (outside build): reads, doesn't watch.
  String _t(String k, [Map<String, Object> a = const {}]) =>
      tr(k, ref.read(langProvider), a);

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
        _error = _t('err_split');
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
          title: Text(_t('scan_upi')),
          content: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _UpiQr(data: s.upiLink, size: 200),
                const SizedBox(height: Gap.s12),
                Text(
                  _t('amount_to', {
                    'amount': s.amount.toStringAsFixed(2),
                    'name': s.counterpartyName ?? _t('driver'),
                  }),
                  style: AppText.label(ctx).copyWith(color: M.secondary),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(_t('close')),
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
        SnackBar(content: Text(_t('no_upi_app'))),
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
        SnackBar(content: Text(_t('b_marked_paid'))),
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
      ).showSnackBar(SnackBar(content: Text(_t('b_payment_settled'))));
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
              Text(_t('what_went_wrong'), style: AppText.title(ctx)),
              const SizedBox(height: Gap.s4),
              Text(
                _t('b_dispute_sub'),
                style: AppText.caption(ctx),
              ),
              const SizedBox(height: Gap.s16),
              DropdownButtonFormField<String>(
                initialValue: reason,
                decoration: InputDecoration(labelText: _t('reason')),
                items: [
                  DropdownMenuItem(
                    value: 'wrongDistance',
                    child: Text(_t('wrong_distance')),
                  ),
                  DropdownMenuItem(
                    value: 'tollNotTaken',
                    child: Text(_t('toll_not_taken')),
                  ),
                  DropdownMenuItem(
                    value: 'didNotRide',
                    child: Text(_t('did_not_ride')),
                  ),
                  DropdownMenuItem(value: 'other', child: Text(_t('other'))),
                ],
                onChanged: (v) =>
                    setModalState(() => reason = v ?? 'wrongDistance'),
              ),
              const SizedBox(height: Gap.s12),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: _t('note'),
                  hintText: _t('dispute_hint'),
                ),
              ),
              const SizedBox(height: Gap.s24),
              PrimaryButton(
                label: _t('submit_dispute'),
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
      ).showSnackBar(SnackBar(content: Text(_t('dispute_submitted'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('f_fuel_share')),
        actions: [
          TextLink(ref.t('b_all_payments'), onTap: () => context.push('/payments')),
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
            ? EmptyStateView(
                icon: '🧾',
                title: ref.t('split_not_found'),
                subtitle: ref.t('b_all_settled'),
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
    // The driver opening their own receivable gets a reminder, not a
    // "pay" button for money they are owed.
    final isPayee = s.payeeId == ref.watch(sessionProvider).riderId;
    final route = ref.watch(myCrewProvider).value?.name ?? 'Kompally → CMRTC';
    final ends = route.split(RegExp(r'→|->'));
    String clip(String x) {
      final t = x.replaceFirst(RegExp(r'\s+\d{1,2}:\d{2}.*$'), '').trim();
      return t.toLowerCase().contains('cmr technical') ? 'CMRTC' : t;
    }

    final from = ends.length > 1 ? clip(ends.first) : 'Kompally';
    final to = ends.length > 1 ? clip(ends.last) : 'CMRTC';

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
                child: TicketStub(
                  share: s.amount,
                  payee: payee,
                  from: from,
                  to: to,
                  people: people,
                  upiLink: kIsWeb ? s.upiLink : null,
                  dateLabel: s.rideLabel,
                  state: switch (s.status) {
                    SplitStatus.unpaid => TicketState.unpaid,
                    SplitStatus.paidClaimed => TicketState.pending,
                    SplitStatus.settled => TicketState.settled,
                    SplitStatus.disputed => TicketState.disputed,
                  },
                  topTarget: (c) => TourTarget(id: 'fuel_split', child: c),
                  rows: [
                    (ref.t('distance'), '${dist.toStringAsFixed(1)} ${ref.t('km')}'),
                    (ref.t('vehicle_mileage'), ref.t('b_km_per_l', {'n': mileage.toStringAsFixed(0)})),
                    (ref.t('petrol_rate'), ref.t('b_per_l', {'n': petrol.toStringAsFixed(2)})),
                    (ref.t('fuel_cost'), '₹${fuelCost.toStringAsFixed(2)}'),
                    (ref.t('toll'), '₹${toll.toStringAsFixed(2)}'),
                    (ref.t('detour'), '${detour.toStringAsFixed(1)} ${ref.t('km')}'),
                    (ref.t('total_ride_cost'), '₹${total.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Gap.s24),
            if (isPayee && s.status == SplitStatus.unpaid)
              Enter(
                index: 2,
                child: PrimaryButton(
                  onPressed: () => shareOnWhatsApp(
                    _t('m_remind_msg', {
                      'name': s.counterpartyName ?? _t('m_crewmate'),
                      'amount': s.amount.toStringAsFixed(0),
                      'ride': s.rideLabel ?? _t('m_your_ride'),
                    }),
                    fallbackMessage: _t('m_whatsapp_failed'),
                  ),
                  icon: Icons.chat_rounded,
                  label: ref.t('m_whatsapp_remind'),
                ),
              ),
            if (!isPayee && s.status != SplitStatus.settled)
              Enter(
                index: 2,
                child: PrimaryButton(
                  onPressed: _payWithUpi,
                  icon: Icons.qr_code_2_rounded,
                  label: ref.t('f_pay_upi_amt', {'amount': s.amount.round()}),
                ),
              ),
            if (!isPayee && s.status == SplitStatus.unpaid) ...[
              const SizedBox(height: Gap.s12),
              Enter(
                index: 3,
                child: SecondaryButton(
                  onPressed: _busy ? null : _markPaid,
                  icon: Icons.check_circle_outline_rounded,
                  label: _busy ? ref.t('b_saving') : ref.t('b_ive_paid'),
                ),
              ),
            ] else if (s.status == SplitStatus.paidClaimed) ...[
              const SizedBox(height: Gap.s12),
              Enter(
                index: 3,
                child: SecondaryButton(
                  onPressed: _busy ? null : _confirmReceived,
                  icon: Icons.task_alt_rounded,
                  label: _busy
                      ? ref.t('b_saving')
                      : ref.t('b_confirm_received'),
                ),
              ),
            ],
            const SizedBox(height: Gap.s8),
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: M.danger),
                onPressed: _busy ? null : _openDisputeSheet,
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: Text(ref.t('raise_dispute')),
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
