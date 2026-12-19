import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../data/hyderabad_places.dart';
import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class PlanCommuteScreen extends ConsumerStatefulWidget {
  const PlanCommuteScreen({super.key});

  @override
  ConsumerState<PlanCommuteScreen> createState() => _PlanCommuteScreenState();
}

class _PlanCommuteScreenState extends ConsumerState<PlanCommuteScreen> {
  PlanRole _role = PlanRole.seeking;
  PlanType _type = PlanType.daily;
  VehicleType _vehicle = VehicleType.bike;
  int _seats = 1;
  HyderabadPlace _pickup =
      hyderabadPlaces.firstWhere((p) => p.label == 'Kompally');
  HyderabadPlace _drop = hyderabadPlaces
      .firstWhere((p) => p.label == 'CMR Technical Campus, Kandlakoya');
  TimeOfDay _departTime = const TimeOfDay(hour: 8, minute: 30);
  int _flexMinutes = 15;
  final Set<int> _days = {1, 2, 3, 4, 5};
  bool _saving = false;

  Future<void> _pickPlace({required bool isPickup}) async {
    final chosen = await showModalBottomSheet<HyderabadPlace>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PlacePickerSheet(
        title: isPickup ? 'Pickup area' : 'Destination',
      ),
    );
    if (chosen != null) {
      setState(() {
        if (isPickup) {
          _pickup = chosen;
        } else {
          _drop = chosen;
        }
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _departTime,
    );
    if (picked != null) {
      setState(() => _departTime = picked);
    }
  }

  Future<void> _saveAndFindMatches() async {
    if (_pickup.label == _drop.label) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pickup and drop locations must be different.')),
      );
      return;
    }
    if (_days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one commute day.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final departMinutes = _departTime.hour * 60 + _departTime.minute;
      final plan = CommutePlan(
        id: 0,
        riderId: riderId,
        role: _role,
        type: _type,
        vehicle: _role == PlanRole.offering ? _vehicle : VehicleType.none,
        seats: _role == PlanRole.offering
            ? (_vehicle == VehicleType.bike ? 1 : _seats)
            : 1,
        pickupLabel: _pickup.label,
        pickupLat: _pickup.lat,
        pickupLng: _pickup.lng,
        dropLabel: _drop.label,
        dropLat: _drop.lat,
        dropLng: _drop.lng,
        departMinutes: departMinutes,
        flexMinutes: _flexMinutes,
        days: _days.toList()..sort(),
        distanceKm: 0,
        active: true,
      );
      final saved = await ref.read(repoProvider).savePlan(plan);
      if (!mounted) return;
      context.go('/plan/${saved.id}/matches', extra: _role);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorText(e, 'Could not save plan. Please retry.'))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(left: Gap.s4, bottom: Gap.s8),
    child: Text(text.toUpperCase(), style: AppText.sectionLabel(context)),
  );

  Widget _fieldTitle(String text) => Text(
    text,
    style: AppText.label(context).copyWith(color: M.ink),
  );

  Widget _placeRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(Gap.buttonRadius),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: Gap.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: AppText.caption(context)),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline(context).copyWith(color: M.ink),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: M.muted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const sectionGap = SizedBox(height: Gap.s24);
    const fieldGap = SizedBox(height: Gap.s16);
    return Scaffold(
      appBar: AppBar(title: const Text('Plan commute')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s8,
            Gap.screen,
            Gap.s32,
          ),
          children: [
            SegmentedButton<PlanRole>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: PlanRole.seeking,
                  label: Text('I need a ride'),
                  icon: Icon(Icons.hail_rounded),
                ),
                ButtonSegment(
                  value: PlanRole.offering,
                  label: Text('I\'m driving'),
                  icon: Icon(Icons.directions_car_rounded),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (v) => setState(() => _role = v.first),
            ),
            sectionGap,
            _label('Route'),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.s16,
                vertical: Gap.s4,
              ),
              child: Column(
                children: [
                  _placeRow(
                    icon: Icons.trip_origin_rounded,
                    color: M.primaryInk,
                    label: 'Pickup',
                    value: _pickup.label,
                    onTap: () => _pickPlace(isPickup: true),
                  ),
                  Divider(height: 1, color: M.cardBorder),
                  _placeRow(
                    icon: Icons.place_rounded,
                    color: M.streakOrange,
                    label: 'Destination',
                    value: _drop.label,
                    onTap: () => _pickPlace(isPickup: false),
                  ),
                ],
              ),
            ),
            sectionGap,
            _label('Schedule'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _fieldTitle('Departure time')),
                      ActionChip(
                        avatar: const Icon(Icons.schedule_rounded, size: 18),
                        label: Text(_departTime.format(context)),
                        onPressed: _pickTime,
                      ),
                    ],
                  ),
                  fieldGap,
                  _fieldTitle('Time flexibility'),
                  const SizedBox(height: Gap.s8),
                  Wrap(
                    spacing: Gap.s8,
                    children: [15, 30, 45].map((m) {
                      return ChoiceChip(
                        label: Text('±$m min'),
                        selected: _flexMinutes == m,
                        onSelected: (_) => setState(() => _flexMinutes = m),
                      );
                    }).toList(),
                  ),
                  fieldGap,
                  _fieldTitle('Commute days'),
                  const SizedBox(height: Gap.s8),
                  Wrap(
                    spacing: Gap.s8,
                    runSpacing: Gap.s8,
                    children: List.generate(7, (i) {
                      final day = i + 1;
                      return FilterChip(
                        showCheckmark: false,
                        label: Text(dayLabels[i]),
                        selected: _days.contains(day),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _days.add(day);
                            } else {
                              _days.remove(day);
                            }
                          });
                        },
                      );
                    }),
                  ),
                  fieldGap,
                  _fieldTitle('Repeat'),
                  const SizedBox(height: Gap.s8),
                  Wrap(
                    spacing: Gap.s8,
                    children: [
                      ChoiceChip(
                        label: const Text('Daily'),
                        selected: _type == PlanType.daily,
                        onSelected: (_) =>
                            setState(() => _type = PlanType.daily),
                      ),
                      ChoiceChip(
                        label: const Text('One time'),
                        selected: _type == PlanType.oneTime,
                        onSelected: (_) =>
                            setState(() => _type = PlanType.oneTime),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: Motion.medium,
              curve: Motion.curve,
              alignment: Alignment.topCenter,
              child: _role != PlanRole.offering
                  ? const SizedBox(width: double.infinity)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        sectionGap,
                        _label('Vehicle and seats'),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SegmentedButton<VehicleType>(
                                showSelectedIcon: false,
                                segments: const [
                                  ButtonSegment(
                                    value: VehicleType.bike,
                                    label: Text('Bike'),
                                    icon: Icon(Icons.two_wheeler_rounded),
                                  ),
                                  ButtonSegment(
                                    value: VehicleType.car,
                                    label: Text('Car'),
                                    icon: Icon(Icons.directions_car_rounded),
                                  ),
                                ],
                                selected: {
                                  _vehicle == VehicleType.car
                                      ? VehicleType.car
                                      : VehicleType.bike,
                                },
                                onSelectionChanged: (v) => setState(() {
                                  if (v.first == VehicleType.bike) {
                                    _vehicle = VehicleType.bike;
                                    _seats = 1;
                                  } else {
                                    _vehicle = VehicleType.car;
                                    if (_seats < 1) _seats = 2;
                                  }
                                }),
                              ),
                              const SizedBox(height: Gap.s12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _vehicle == VehicleType.bike
                                          ? 'Bikes carry 1 passenger'
                                          : 'Available seats',
                                      style: AppText.body(context)
                                          .copyWith(color: M.secondary),
                                    ),
                                  ),
                                  if (_vehicle == VehicleType.car) ...[
                                    IconButton(
                                      tooltip: 'Fewer seats',
                                      onPressed: _seats > 1
                                          ? () => setState(() => _seats--)
                                          : null,
                                      icon: const Icon(
                                          Icons.remove_circle_outline),
                                    ),
                                    Text(
                                      '$_seats',
                                      style: AppText.headline(context)
                                          .copyWith(color: M.ink),
                                    ),
                                    IconButton(
                                      tooltip: 'More seats',
                                      onPressed: _seats < 4
                                          ? () => setState(() => _seats++)
                                          : null,
                                      icon: const Icon(
                                          Icons.add_circle_outline),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          Gap.screen,
          Gap.s8,
          Gap.screen,
          Gap.s16,
        ),
        child: PrimaryButton(
          label: 'Find matches',
          loading: _saving,
          onPressed: _saveAndFindMatches,
        ),
      ),
    );
  }
}

class _PlacePickerSheet extends StatefulWidget {
  final String title;

  const _PlacePickerSheet({required this.title});

  @override
  State<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<_PlacePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final filtered = hyderabadPlaces
        .where((p) =>
            p.label.toLowerCase().contains(q) ||
            p.area.toLowerCase().contains(q))
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s16,
            Gap.screen,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: AppText.title(context).copyWith(color: M.ink),
              ),
              const SizedBox(height: Gap.s12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search Hyderabad areas',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: Gap.s8),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: M.cardBorder),
                  itemBuilder: (_, i) {
                    final place = filtered[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.place_outlined, color: M.secondary),
                      title: Text(
                        place.label,
                        style: AppText.body(context).copyWith(color: M.ink),
                      ),
                      subtitle: Text(place.area,
                          style: AppText.caption(context)),
                      onTap: () => Navigator.of(context).pop(place),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
