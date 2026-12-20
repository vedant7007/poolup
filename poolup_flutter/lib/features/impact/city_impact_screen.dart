import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../../client.dart';
import '../../data/errors.dart';
import '../../design/components.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion_widgets.dart';
import '../../widgets/state_views.dart';
import '../../widgets/back_home.dart';
import '../../l10n/locale_provider.dart';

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(leading: backOrHome(context), title: Consumer(builder: (_, ref, _) => Text(ref.t('hyd_impact')))),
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
          final tints = [
            PoolUpColors.primaryInk,
            PoolUpColors.streakOrange,
            PoolUpColors.info,
          ];
          final tiles = <(IconData, String, double, int, String)>[
            (Icons.savings_rounded, 'Money saved', c.moneySaved, 0, '₹'),
            (Icons.eco_rounded, 'kg CO₂ cut', c.co2SavedKg, 1, ''),
            (
              Icons.directions_car_rounded,
              'Car trips avoided',
              c.carTripsAvoided.toDouble(),
              0,
              '',
            ),
            (Icons.route_rounded, 'km pooled', c.kmPooled, 0, ''),
            (Icons.park_rounded, 'Trees equivalent', c.treesEquivalent, 1, ''),
            (
              Icons.traffic_rounded,
              'Cars off road / day',
              c.carsOffRoadDaily,
              1,
              '',
            ),
            (Icons.groups_rounded, 'Riders', c.riders.toDouble(), 0, ''),
            (
              Icons.local_fire_department_rounded,
              'Avg crew streak',
              c.avgCrewStreak,
              1,
              '',
            ),
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              Gap.screen,
              Gap.s8,
              Gap.screen,
              Gap.s32,
            ),
            children: [
              Text(
                'LIVE HYDERABAD IMPACT · SDG 11',
                style: AppText.sectionLabel(context),
              ),
              const SizedBox(height: Gap.s8),
              AppCard(
                child: Text(
                  '${c.rides} pooled rides by ${c.activeCrews} crews from '
                  '${c.orgs} colleges and offices. No-show rate '
                  '${(c.noShowRate * 100).toStringAsFixed(0)}%.',
                  style: AppText.body(context),
                ),
              ),
              const SizedBox(height: Gap.s12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Gap.s12,
                crossAxisSpacing: Gap.s12,
                childAspectRatio: 1.4,
                children: [
                  for (final (i, t) in tiles.indexed)
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(t.$1, color: tints[i % 3], size: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: AnimatedDoubleCounter(
                                  value: t.$3,
                                  decimals: t.$4,
                                  prefix: t.$5,
                                  style: AppText.title(context),
                                ),
                              ),
                              Text(
                                t.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption(context),
                              ),
                            ],
                          ),
                        ],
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
