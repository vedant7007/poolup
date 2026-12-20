import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../../data/errors.dart';
import '../../data/hyderabad_places.dart';
import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/state_views.dart';
import 'schedule_format.dart';

/// Scheduled pooling: one trip on one future day ("Sat 6 PM, Kompally to
/// the airport"), as a rider who needs a seat or a driver with free seats.
/// Below the form: upcoming trips, their matches and seat requests.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  HyderabadPlace _from = _place('Kompally');
  HyderabadPlace _to = _place('RGIA');
  bool _driving = false;
  int _seats = 2;
  late DateTime _date = _defaultDate();
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  p.VehicleType _vehicle = p.VehicleType.none;

  List<p.ScheduledTrip> _trips = [];
  final Map<int, List<p.MatchResult>> _matches = {};
  bool _loading = true;
  bool _saving = false;
  final Set<String> _busy = {};

  static HyderabadPlace _place(String prefix) =>
      hyderabadPlaces.firstWhere((x) => x.label.startsWith(prefix));

  /// The coming Saturday, a week out when today is Saturday (so the
  /// default 6 PM is never already in the past).
  static DateTime _defaultDate() {
    final now = DateTime.now();
    final ahead = (DateTime.saturday - now.weekday + 7) % 7;
    final d = now.add(Duration(days: ahead == 0 ? 7 : ahead));
    return DateTime(d.year, d.month, d.day);
  }

  int get _me => ref.read(sessionProvider).riderId ?? 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    try {
      final rider = await repo.getRider(_me);
      final trips = await repo.scheduleUpcoming(_me);
      final matches = <int, List<p.MatchResult>>{};
      for (final t in trips) {
        try {
          matches[t.plan.id!] = await repo.scheduleMatches(t.plan.id!);
        } catch (_) {
          matches[t.plan.id!] = const [];
        }
      }
      if (!mounted) return;
      setState(() {
        _vehicle = p.VehicleType.values.byName(rider.vehicle.name);
        _trips = trips;
        _matches
          ..clear()
          ..addAll(matches);
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      showError(e);
    }
  }

  Future<void> _save() async {
    if (_from.label == _to.label) {
      showInfo(ref.t('i_same_place'));
      return;
    }
    if (_driving && _vehicle == p.VehicleType.none) {
      showInfo(ref.t('i_need_vehicle'));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(repoProvider)
          .scheduleSave(
            p.CommutePlan(
              riderId: _me,
              role: _driving ? p.PlanRole.offering : p.PlanRole.seeking,
              type: p.PlanType.oneTime,
              vehicle: _driving ? _vehicle : p.VehicleType.none,
              seats: _driving ? _seats : 1,
              pickupLabel: _from.label,
              pickupLat: _from.lat,
              pickupLng: _from.lng,
              dropLabel: _to.label,
              dropLat: _to.lat,
              dropLng: _to.lng,
              departMinutes: _time.hour * 60 + _time.minute,
              flexMinutes: 30,
              days: [_date.weekday],
              // The calendar date as a UTC date, so it is not shifted by
              // the IST offset on the way to the server.
              oneTimeDate: DateTime.utc(_date.year, _date.month, _date.day),
            ),
          );
      showInfo(ref.t('i_saved'));
      await _load();
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _run(String key, Future<void> Function() job) async {
    setState(() => _busy.add(key));
    try {
      await job();
      await _load();
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(first) ? first : _date,
      firstDate: first,
      lastDate: first.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: ref.t('i_schedule_title'),
      onRefresh: _load,
      children: [
        Text(ref.t('i_schedule_intro'), style: AppText.body(context)),
        const SizedBox(height: Gap.s16),
        ..._form(context),
        const SizedBox(height: Gap.s24),
        Text(ref.t('i_upcoming'), style: AppText.sectionLabel(context)),
        const SizedBox(height: Gap.s8),
        if (_loading)
          const Column(
            children: [
              SkeletonBox(height: 96),
              SizedBox(height: Gap.s12),
              SkeletonBox(height: 96),
            ],
          )
        else if (_trips.isEmpty)
          AppCard(
            child: Text(ref.t('i_none'), style: AppText.caption(context)),
          )
        else
          for (final t in _trips) ...[
            _tripCard(context, t),
            const SizedBox(height: Gap.s12),
          ],
      ],
    );
  }

  List<Widget> _form(BuildContext context) => [
    SegmentedButton<bool>(
      segments: [
        ButtonSegment(
          value: false,
          label: Text(ref.t('i_need_seat')),
          icon: const Icon(Icons.hail_rounded),
        ),
        ButtonSegment(
          value: true,
          label: Text(ref.t('i_offer_seats')),
          icon: const Icon(Icons.directions_car_outlined),
        ),
      ],
      selected: {_driving},
      showSelectedIcon: false,
      onSelectionChanged: (s) => setState(() => _driving = s.first),
    ),
    const SizedBox(height: Gap.s12),
    AppCard(
      child: Column(
        children: [
          _picker(ref.t('f_from'), _from, (x) => setState(() => _from = x)),
          const SizedBox(height: Gap.s12),
          _picker(ref.t('f_to'), _to, (x) => setState(() => _to = x)),
          const SizedBox(height: Gap.s12),
          Row(
            children: [
              Expanded(
                child: _field(
                  ref.t('i_date'),
                  shortDate(_date),
                  Icons.calendar_today_outlined,
                  _pickDate,
                ),
              ),
              const SizedBox(width: Gap.s12),
              Expanded(
                child: _field(
                  ref.t('i_time'),
                  clock(_time.hour * 60 + _time.minute),
                  Icons.schedule_rounded,
                  _pickTime,
                ),
              ),
            ],
          ),
          if (_driving && _vehicle == p.VehicleType.car) ...[
            const SizedBox(height: Gap.s12),
            Row(
              children: [
                Expanded(
                  child: Text(ref.t('i_seats'), style: AppText.label(context)),
                ),
                IconButton(
                  onPressed: _seats > 1 ? () => setState(() => _seats--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_seats', style: AppText.headline(context)),
                IconButton(
                  onPressed: _seats < 4 ? () => setState(() => _seats++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
    const SizedBox(height: Gap.s16),
    PrimaryButton(
      label: ref.t('i_save_trip'),
      icon: Icons.event_available_outlined,
      loading: _saving,
      onPressed: _saving ? null : _save,
    ),
  ];

  Widget _field(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(Gap.buttonRadius),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: Icon(icon, size: 20),
      ),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );

  Widget _picker(
    String label,
    HyderabadPlace value,
    ValueChanged<HyderabadPlace> onChanged,
  ) => DropdownButtonFormField<HyderabadPlace>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final x in hyderabadPlaces)
        DropdownMenuItem(
          value: x,
          child: Text(x.label, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (x) {
      if (x != null) onChanged(x);
    },
  );

  Widget _tripCard(BuildContext context, p.ScheduledTrip t) {
    final plan = t.plan;
    final driving = plan.role == p.PlanRole.offering;
    final matches = _matches[plan.id] ?? const <p.MatchResult>[];
    final incoming = t.requests.where((r) => r.ownerPlanId == plan.id).toList();
    final outgoing = t.requests
        .where((r) => r.requesterPlanId == plan.id)
        .toList();
    final askedPlans = outgoing.map((r) => r.ownerPlanId).toSet();
    final when =
        '${shortDate(plan.oneTimeDate!)}, ${clock(plan.departMinutes)}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(
                driving ? ref.t('i_driving') : ref.t('i_riding'),
                color: driving ? M.primaryInk : M.info,
                icon: driving
                    ? Icons.directions_car_outlined
                    : Icons.hail_rounded,
              ),
              const SizedBox(width: Gap.s8),
              if (driving)
                Flexible(
                  child: Text(
                    ref.t('i_seats_left', {
                      'n': (plan.seats - t.seatsTaken).clamp(0, plan.seats),
                    }),
                    style: AppText.caption(context),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.s12),
          Text(when, style: AppText.headline(context)),
          const SizedBox(height: Gap.s4),
          Text(
            '${plan.pickupLabel}  to  ${plan.dropLabel}',
            style: AppText.caption(context),
          ),
          for (final r in incoming) ...[
            const SizedBox(height: Gap.s12),
            _incoming(context, r),
          ],
          for (final r in outgoing) ...[
            const SizedBox(height: Gap.s12),
            _outgoing(context, r),
          ],
          const SizedBox(height: Gap.s16),
          Text(
            ref.t('i_matches').toUpperCase(),
            style: AppText.sectionLabel(context),
          ),
          const SizedBox(height: Gap.s4),
          if (matches.isEmpty)
            Text(ref.t('i_no_matches'), style: AppText.caption(context))
          else
            for (final m in matches)
              _matchRow(context, plan, m, askedPlans.contains(m.plan.id)),
          const SizedBox(height: Gap.s8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextLink(
              ref.t('i_cancel_trip'),
              icon: Icons.close_rounded,
              onTap: _busy.contains('c${plan.id}')
                  ? null
                  : () => _run(
                      'c${plan.id}',
                      () => ref
                          .read(repoProvider)
                          .scheduleCancel(_me, plan.id!)
                          .then((_) {}),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _matchRow(
    BuildContext context,
    p.CommutePlan mine,
    p.MatchResult m,
    bool asked,
  ) {
    final key = 'm${mine.id}-${m.plan.id}';
    return Padding(
      padding: const EdgeInsets.only(top: Gap.s8),
      child: Row(
        children: [
          AvatarInitials(m.rider.name, size: 36),
          const SizedBox(width: Gap.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.rider.name,
                  style: AppText.label(context),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  ref.t('i_match_line', {
                    'time': clock(m.plan.departMinutes),
                    'km': m.pickupKm.toStringAsFixed(1),
                    'x': m.estShare.toStringAsFixed(0),
                  }),
                  style: AppText.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.s8),
          asked
              ? StatusChip(ref.t('i_requested'), color: M.secondary)
              : FilledButton(
                  onPressed: _busy.contains(key)
                      ? null
                      : () => _run(
                          key,
                          () => ref
                              .read(repoProvider)
                              .scheduleRequest(_me, mine.id!, m.plan.id!)
                              .then((_) {}),
                        ),
                  child: Text(ref.t('i_request')),
                ),
        ],
      ),
    );
  }

  Widget _incoming(BuildContext context, p.TripRequest r) {
    final key = 'r${r.id}';
    final pending = r.status == 'pending';
    return Container(
      padding: const EdgeInsets.all(Gap.s12),
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(Gap.buttonRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ref.t('i_wants_to_join', {'name': r.requesterName ?? ''}),
            style: AppText.label(context),
          ),
          const SizedBox(height: Gap.s8),
          if (pending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy.contains(key)
                        ? null
                        : () => _run(
                            key,
                            () => ref
                                .read(repoProvider)
                                .scheduleRespond(_me, r.id!, false)
                                .then((_) {}),
                          ),
                    child: Text(ref.t('i_decline')),
                  ),
                ),
                const SizedBox(width: Gap.s8),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy.contains(key)
                        ? null
                        : () => _run(
                            key,
                            () => ref
                                .read(repoProvider)
                                .scheduleRespond(_me, r.id!, true)
                                .then((_) {}),
                          ),
                    child: Text(ref.t('i_accept')),
                  ),
                ),
              ],
            )
          else
            _statusChip(r.status),
        ],
      ),
    );
  }

  Widget _outgoing(BuildContext context, p.TripRequest r) => Row(
    children: [
      Expanded(
        child: Text(
          ref.t('i_you_asked', {'name': r.ownerName ?? ''}),
          style: AppText.label(context),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      const SizedBox(width: Gap.s8),
      _statusChip(r.status),
    ],
  );

  Widget _statusChip(String status) => switch (status) {
    'accepted' => StatusChip(
      ref.t('i_status_accepted'),
      color: M.primaryInk,
      icon: Icons.check_rounded,
    ),
    'declined' => StatusChip(ref.t('i_status_declined'), color: M.danger),
    _ => StatusChip(ref.t('i_status_pending'), color: M.warning),
  };
}
