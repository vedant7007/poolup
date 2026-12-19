import 'package:serverpod/serverpod.dart';

import '../core/metrics.dart';
import '../core/seed.dart';
import '../generated/protocol.dart';

/// Demo admin tools: reload the Hyderabad demo data and read KPIs.
class AdminEndpoint extends Endpoint {
  /// Wipes every PoolUp table and loads the demo data.
  Future<bool> seed(Session session) async {
    await Seed.run(session);
    return true;
  }

  /// rides, activeRiders, noShowRate, settlementRate, co2SavedKg,
  /// moneySaved.
  Future<Map<String, double>> metrics(Session session) async {
    final crews = await Crew.db.find(session);
    return Metrics.compute(
      rides: await Ride.db.find(session),
      members: await RideMember.db.find(session),
      splits: await Split.db.find(session),
      riders: await Rider.db.find(session),
      driverByCrew: {for (final c in crews) c.id!: c.driverId},
    );
  }
}
