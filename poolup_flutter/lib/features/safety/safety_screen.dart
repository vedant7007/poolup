import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:poolup_client/poolup_client.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../client.dart';
import '../../data/errors.dart';
import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';

/// Safety centre: SOS (press and hold 2 s), helplines with call buttons,
/// emergency contacts (max 3) and live trip share. Never dials by itself.
class SafetyScreen extends ConsumerStatefulWidget {
  const SafetyScreen({super.key, this.tripKey});

  /// "live:ID" or "ride:ID" when opened from a live trip.
  final String? tripKey;

  @override
  ConsumerState<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends ConsumerState<SafetyScreen> {
  List<p.EmergencyContact> _contacts = [];
  p.SosResult? _sos;
  String? _trip;
  double _lat = 17.5406, _lng = 78.4867;
  bool _busy = false;
  bool _locating = false;

  static final _defaultHelplines = [
    p.Helpline(label: 'National emergency', number: '112'),
    p.Helpline(label: 'Police', number: '100'),
    p.Helpline(label: 'Women helpline', number: '1091'),
  ];

  /// Known helpline numbers get a translated name; others keep the server label.
  String _helplineName(p.Helpline h) => switch (h.number) {
    '112' => _t('mq_hl_national'),
    '100' => _t('mq_hl_police'),
    '1091' => _t('mq_hl_women'),
    _ => h.label,
  };

  int get _me => ref.read(sessionProvider).riderId ?? 1;

  /// Translation outside build (callbacks, sheets).
  String _t(String key, [Map<String, Object> args = const {}]) =>
      tr(key, ref.read(langProvider), args);

  @override
  void initState() {
    super.initState();
    _trip = widget.tripKey;
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    try {
      final c = await repo.emergencyContacts(_me);
      if (_trip == null) {
        final live = await repo.liveCurrent(_me);
        if (live != null && live.request.status == 'accepted') {
          _trip = 'live:${live.request.id}';
          _lat = live.request.fromLat;
          _lng = live.request.fromLng;
        }
      }
      if (mounted) setState(() => _contacts = c);
    } catch (e) {
      if (mounted) showError(e);
    }
  }

  Future<void> _fireSos() async {
    final trip = _trip;
    if (trip == null) return;
    HapticFeedback.heavyImpact();
    setState(() => _busy = true);
    try {
      final r = await ref.read(repoProvider).sos(_me, trip, _lat, _lng);
      if (mounted) setState(() => _sos = r);
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _call(String number) =>
      launchUrl(Uri(scheme: 'tel', path: number));

  /// Best current position: a fresh GPS fix, else the last known one,
  /// else the trip position we already have.
  Future<(double, double)> _currentPosition() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return (_lat, _lng);
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return (pos.latitude, pos.longitude);
    } catch (_) {
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) return (last.latitude, last.longitude);
      } catch (_) {
        // Not available on this platform.
      }
      return (_lat, _lng);
    }
  }

  /// Opens WhatsApp with a Google Maps link to where the rider is now
  /// (and the live trip link after an SOS). The rider picks who to send
  /// it to; nothing is sent by itself.
  Future<void> _sendLocationOnWhatsApp() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final (lat, lng) = await _currentPosition();
      final map =
          'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';
      final lines = [
        _t(_sos == null ? 'l_wa_text' : 'l_wa_text_sos', {'map': map}),
      ];
      final token = _sos?.shareToken;
      if (token != null && token.isNotEmpty) {
        final url = '${shareBase(await serverUrl)}/share?token=$token';
        lines.add(_t('l_wa_live_link', {'url': url}));
      }
      final uri = Uri.parse(
        'https://wa.me/?text=${Uri.encodeComponent(lines.join('\n'))}',
      );
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) showError(Exception(), _t('l_wa_failed'));
    } catch (e) {
      showError(e, _t('l_wa_failed'));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _share() async {
    final trip = _trip;
    if (trip == null) return;
    try {
      final token =
          _sos?.shareToken ??
          (await ref.read(repoProvider).shareTrip(_me, trip)).token;
      final url = '${shareBase(await serverUrl)}/share?token=$token';
      final text = _t('f_share_trip_text', {'url': url});
      if (kIsWeb) {
        // Browsers without a share sheet: copy the link instead.
        await Clipboard.setData(ClipboardData(text: text));
        showError(Exception(), _t('f_copied'));
        return;
      }
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (e) {
      showError(e);
    }
  }

  Future<void> _addContact() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final rel = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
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
            Text(_t('f_add_contact'), style: AppText.title(ctx)),
            const SizedBox(height: Gap.s16),
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: _t('f_name')),
            ),
            const SizedBox(height: Gap.s12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: _t('f_phone')),
            ),
            const SizedBox(height: Gap.s12),
            TextField(
              controller: rel,
              decoration: InputDecoration(labelText: _t('f_relation')),
            ),
            const SizedBox(height: Gap.s16),
            PrimaryButton(
              label: _t('f_save'),
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      final c = await ref
          .read(repoProvider)
          .addEmergencyContact(_me, name.text, phone.text, rel.text);
      if (mounted) setState(() => _contacts = c);
    } catch (e) {
      showError(e);
    }
  }

  Future<void> _remove(p.EmergencyContact c) async {
    try {
      final list = await ref
          .read(repoProvider)
          .removeEmergencyContact(_me, c.id!);
      if (mounted) setState(() => _contacts = list);
    } catch (e) {
      showError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final helplines = _sos?.helplines ?? _defaultHelplines;
    return AppScaffold(
      title: ref.t('f_safety'),
      onRefresh: _load,
      children: [
        if (_trip != null) ...[
          _SosHoldButton(busy: _busy, onFired: _fireSos),
          const SizedBox(height: Gap.s8),
          Text(
            _sos == null ? ref.t('f_sos_hold') : ref.t('f_sos_sent'),
            textAlign: TextAlign.center,
            style: AppText.label(context),
          ),
          const SizedBox(height: Gap.s16),
          SecondaryButton(
            label: ref.t('f_share_trip'),
            icon: Icons.share_location_outlined,
            onPressed: _share,
          ),
        ] else
          AppCard(
            child: Text(ref.t('f_no_trip'), style: AppText.body(context)),
          ),
        if (_sos != null) ...[
          const SizedBox(height: Gap.s16),
          _FamilyAlerted(
            alerted: _sos!.alerted ?? const [],
            hasContacts: _contacts.isNotEmpty,
          ),
        ],
        const SizedBox(height: Gap.s24),
        Text(ref.t('l_quick_help'), style: AppText.sectionLabel(context)),
        const SizedBox(height: Gap.s8),
        PrimaryButton(
          label: ref.t('l_call_112'),
          icon: Icons.call_rounded,
          color: M.danger,
          onPressed: () => _call('112'),
        ),
        const SizedBox(height: Gap.s12),
        SecondaryButton(
          label: _locating ? ref.t('l_locating') : ref.t('l_send_location_wa'),
          icon: Icons.my_location_rounded,
          onPressed: _locating ? null : _sendLocationOnWhatsApp,
        ),
        const SizedBox(height: Gap.s24),
        Text(ref.t('f_helplines'), style: AppText.sectionLabel(context)),
        const SizedBox(height: Gap.s8),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final h in helplines)
                ListRow(
                  title: '${_helplineName(h)}  ${h.number}',
                  icon: Icons.call_outlined,
                  trailing: TextButton(
                    onPressed: () => _call(h.number),
                    child: Text(ref.t('f_call')),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Gap.s24),
        Text(ref.t('f_contacts'), style: AppText.sectionLabel(context)),
        const SizedBox(height: Gap.s4),
        Text(ref.t('f_contacts_hint'), style: AppText.caption(context)),
        const SizedBox(height: Gap.s8),
        if (_contacts.isNotEmpty)
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final c in _contacts)
                  ListRow(
                    title: c.name,
                    subtitle: [c.relation, c.phone].whereType<String>().join(
                      '  ·  ',
                    ),
                    icon: Icons.person_outline,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: ref.t('f_call'),
                          icon: const Icon(Icons.call_outlined),
                          onPressed: () => _call(c.phone),
                        ),
                        IconButton(
                          tooltip: ref.t('f_remove'),
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => _remove(c),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (_contacts.length < 3) ...[
          const SizedBox(height: Gap.s12),
          SecondaryButton(
            label: ref.t('f_add_contact'),
            icon: Icons.add_rounded,
            onPressed: _addContact,
          ),
        ],
      ],
    );
  }
}

/// After an SOS: who was messaged automatically, or a nudge to use the
/// WhatsApp button when nobody could be reached.
class _FamilyAlerted extends ConsumerWidget {
  const _FamilyAlerted({required this.alerted, required this.hasContacts});

  final List<String> alerted;
  final bool hasContacts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (alerted.isEmpty) {
      if (!hasContacts) return const SizedBox.shrink();
      return AppCard(
        child: Text(
          ref.t('l_family_not_alerted'),
          style: AppText.body(context),
        ),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListRow(
            title: ref.t('l_family_alerted'),
            subtitle: ref.t('l_family_alerted_hint'),
            icon: Icons.verified_user_outlined,
          ),
          for (final line in alerted)
            ListRow(title: line, icon: Icons.check_rounded),
        ],
      ),
    );
  }
}

/// Red button that fires only after a continuous 2 second press.
class _SosHoldButton extends StatefulWidget {
  const _SosHoldButton({required this.busy, required this.onFired});
  final bool busy;
  final VoidCallback onFired;

  @override
  State<_SosHoldButton> createState() => _SosHoldButtonState();
}

class _SosHoldButtonState extends State<_SosHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          widget.onFired();
          _c.reset();
        }
      });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'SOS',
      child: GestureDetector(
        onTapDown: widget.busy ? null : (_) => _c.forward(from: 0),
        onTapUp: (_) => _c.reset(),
        onTapCancel: () => _c.reset(),
        child: Center(
          child: SizedBox.square(
            dimension: 148,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.square(
                    dimension: 148,
                    child: CircularProgressIndicator(
                      value: _c.value,
                      strokeWidth: 6,
                      color: M.danger,
                      backgroundColor: M.dangerSoft,
                    ),
                  ),
                  Container(
                    width: 124,
                    height: 124,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: M.danger,
                      shape: BoxShape.circle,
                    ),
                    child: widget.busy
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'SOS',
                            style: AppText.title(
                              context,
                            ).copyWith(color: Colors.white),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The share link lives on the web server, not the API server:
/// poolup.api.serverpod.space -> poolup.serverpod.space, and locally
/// port 8080 -> 8082.
String shareBase(String apiUrl) {
  final u = Uri.parse(apiUrl.replaceAll(RegExp(r'/+$'), ''));
  var host = u.host.replaceFirst('.api.serverpod.space', '.serverpod.space');
  final port = u.hasPort && u.port == 8080 ? 8082 : (u.hasPort ? u.port : null);
  return Uri(scheme: u.scheme, host: host, port: port).toString();
}
