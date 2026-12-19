import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/hyderabad_places.dart';
import '../data/errors.dart';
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PlacePickerSheet(
        title: isPickup ? 'Select Pickup Area' : 'Select Drop Destination',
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

  @override
  Widget build(BuildContext context) {
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Scaffold(
      appBar: AppBar(title: const Text('Plan commute')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<PlanRole>(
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
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.circle,
                          color: PoolUpColors.primaryGreen, size: 16),
                      title: const Text('Pickup',
                          style: TextStyle(
                              fontSize: 12, color: PoolUpColors.textSecondary)),
                      subtitle: Text(
                        _pickup.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      trailing: const Icon(Icons.search_rounded),
                      onTap: () => _pickPlace(isPickup: true),
                    ),
                    const Divider(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.location_on_rounded,
                          color: PoolUpColors.streakOrange, size: 20),
                      title: const Text('Destination',
                          style: TextStyle(
                              fontSize: 12, color: PoolUpColors.textSecondary)),
                      subtitle: Text(
                        _drop.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      trailing: const Icon(Icons.search_rounded),
                      onTap: () => _pickPlace(isPickup: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Departure time',
                            style: Theme.of(context).textTheme.titleMedium),
                        ActionChip(
                          avatar: const Icon(Icons.schedule_rounded, size: 18),
                          label: Text(_departTime.format(context)),
                          onPressed: _pickTime,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text('Time flexibility',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [15, 30, 45].map((m) {
                        return ChoiceChip(
                          label: Text('±$m min'),
                          selected: _flexMinutes == m,
                          onSelected: (_) => setState(() => _flexMinutes = m),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text('Commute days',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List.generate(7, (i) {
                        final day = i + 1;
                        return FilterChip(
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
                    const SizedBox(height: 16),
                    Text('Schedule',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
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
            ),
            if (_role == PlanRole.offering) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vehicle & Seats',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Bike'),
                            selected: _vehicle == VehicleType.bike,
                            onSelected: (_) => setState(() {
                              _vehicle = VehicleType.bike;
                              _seats = 1;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text('Car'),
                            selected: _vehicle == VehicleType.car,
                            onSelected: (_) => setState(() {
                              _vehicle = VehicleType.car;
                              if (_seats < 1) _seats = 2;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _vehicle == VehicleType.bike
                                ? '1 passenger seat (Bike locked)'
                                : 'Available seats',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (_vehicle == VehicleType.car)
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _seats > 1
                                      ? () => setState(() => _seats--)
                                      : null,
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('$_seats',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                IconButton(
                                  onPressed: _seats < 4
                                      ? () => setState(() => _seats++)
                                      : null,
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _saveAndFindMatches,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PoolUpColors.onLime,
                      ),
                    )
                  : const Text('Find Matches'),
            ),
          ],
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
    final filtered = hyderabadPlaces
        .where((p) =>
            p.label.toLowerCase().contains(_query.toLowerCase()) ||
            p.area.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search Hyderabad area...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final place = filtered[i];
                    return ListTile(
                      leading: const Icon(Icons.place_outlined,
                          color: PoolUpColors.primaryGreen),
                      title: Text(place.label),
                      subtitle: Text(place.area),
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
