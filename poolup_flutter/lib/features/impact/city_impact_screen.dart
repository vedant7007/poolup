import 'package:flutter/material.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../../client.dart';
import '../../data/errors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion_widgets.dart';
import '../../widgets/state_views.dart';

/// City-wide impact of every PoolUp ride in Hyderabad (game.cityImpact).
class CityImpactScreen extends StatefulWidget {
  const CityImpactScreen({super.key});

  @override
  State<CityImpactScreen> createState() => _CityImpactScreenState();
}

class _CityImpactScreenState extends State<CityImpactScreen> {
  late Future<p.CityImpact> _future = client.game.cityImpact();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hyderabad impact')),
      body: FutureBuilder<p.CityImpact>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return ErrorStateView(
              title: errorText(snap.error!, 'Couldn\'t load city impact'),
              onRetry: () => setState(() => _future = client.game.cityImpact()),
            );
          }
          if (!snap.hasData) return const ListSkeleton(count: 4);
          final c = snap.data!;
          final tiles = <(IconData, String, double, int, String)>[
            (Icons.savings_rounded, 'Money saved', c.moneySaved, 0, '₹'),
            (Icons.eco_rounded, 'kg CO₂ cut', c.co2SavedKg, 1, ''),
            (Icons.directions_car_rounded, 'Car trips avoided', c.carTripsAvoided.toDouble(), 0, ''),
            (Icons.route_rounded, 'km pooled', c.kmPooled, 0, ''),
            (Icons.park_rounded, 'Trees equivalent', c.treesEquivalent, 1, ''),
            (Icons.traffic_rounded, 'Cars off road / day', c.carsOffRoadDaily, 1, ''),
            (Icons.groups_rounded, 'Riders', c.riders.toDouble(), 0, ''),
            (Icons.local_fire_department_rounded, 'Avg crew streak', c.avgCrewStreak, 1, ''),
          ];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: PoolUpColors.primaryGreenSoft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '${c.rides} pooled rides by ${c.activeCrews} crews from '
                    '${c.orgs} colleges and offices. No-show rate '
                    '${(c.noShowRate * 100).toStringAsFixed(0)}%.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.4,
                children: [
                  for (final (i, t) in tiles.indexed)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _tints[i % 3].withAlpha(28),
                                border: Border.all(
                                    color: _tints[i % 3].withAlpha(100)),
                              ),
                              child: Icon(t.$1,
                                  color: _tints[i % 3], size: 18),
                            ),
                            FittedBox(
                              child: AnimatedDoubleCounter(
                                value: t.$3,
                                decimals: t.$4,
                                prefix: t.$5,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: PoolUpColors.primaryGreenDark,
                                    ),
                              ),
                            ),
                            Text(
                              t.$2,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

List<Color> get _tints => [
  PoolUpColors.limeInk,
  PoolUpColors.streakOrange,
  PoolUpColors.info,
];
