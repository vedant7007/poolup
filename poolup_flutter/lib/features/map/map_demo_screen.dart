import 'package:flutter/material.dart';

import '../../design/metro.dart';
import '../../theme/app_theme.dart';
import 'demo_route.dart';
import 'ride_map.dart';

/// Standalone demo: live car on the real Kompally to CMR route.
class MapDemoScreen extends StatelessWidget {
  const MapDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: M.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LIVE RIDE', style: AppText.sectionLabel(context)),
              const SizedBox(height: 4),
              Text('Kompally to CMR Technical Campus',
                  style: AppText.title(context)),
              const SizedBox(height: 12),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: M.cardShadow,
                  ),
                  child: RideMap(
                    route: kDemoRoute,
                    stops: kDemoStops,
                    live: true,
                    follow: true,
                    totalDuration: kDemoRouteDuration,
                    userPosition: kDemoRoute[95],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 180,
                child: RideMap(
                  route: kDemoRoute,
                  stops: kDemoStops,
                  progress: 0.35,
                  totalDuration: kDemoRouteDuration,
                  interactive: false,
                  showStyleToggle: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
