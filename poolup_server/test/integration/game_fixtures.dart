import 'package:poolup_server/src/core/rules.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// Small data builders for the payment / game / voice tests.
class Fx {
  static int _n = 0;

  static Future<Rider> rider(
    Session s, {
    String? name,
    String? phone,
    int? orgId,
    int points = 0,
    int lifetimePoints = 0,
    int ridesCompleted = 0,
    double co2 = 0,
    String? upiVpa,
    int? referredById,
  }) {
    final n = ++_n;
    return Rider.db.insertRow(
      s,
      Rider(
        name: name ?? 'Rider $n',
        phone: phone ?? '+91 90000 ${n.toString().padLeft(5, '0')}',
        orgId: orgId,
        vehicle: VehicleType.car,
        upiVpa: upiVpa,
        points: points,
        lifetimePoints: lifetimePoints,
        ridesCompleted: ridesCompleted,
        co2SavedKg: co2,
        referralCode: 'R$n${DateTime.now().microsecondsSinceEpoch}',
        referredById: referredById,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  static Future<Org> org(Session s, String name) => Org.db.insertRow(
    s,
    Org(name: name, type: 'college', emailDomain: '$name.in', area: 'x'),
  );

  static Future<CommutePlan> plan(
    Session s,
    int riderId, {
    List<int> days = const [1, 2, 3, 4, 5, 6, 7],
  }) => CommutePlan.db.insertRow(
    s,
    CommutePlan(
      riderId: riderId,
      role: PlanRole.offering,
      type: PlanType.daily,
      vehicle: VehicleType.car,
      seats: 3,
      pickupLabel: 'Kondapur',
      pickupLat: 17.46,
      pickupLng: 78.36,
      dropLabel: 'HITEC',
      dropLat: 17.44,
      dropLng: 78.38,
      departMinutes: 510,
      days: days,
      distanceKm: 12.5,
    ),
  );

  static Future<Crew> crew(
    Session s,
    int driverId,
    List<int> members, {
    int? planId,
    int streak = 0,
    String name = 'Crew',
  }) async {
    final p = planId ?? (await plan(s, driverId)).id!;
    return Crew.db.insertRow(
      s,
      Crew(
        name: name,
        driverId: driverId,
        planId: p,
        memberIds: members,
        streak: streak,
        bestStreak: streak,
      ),
    );
  }

  static Future<Ride> ride(
    Session s,
    int crewId, {
    DateTime? date,
    RideStatus status = RideStatus.completed,
    double tollCost = 0,
  }) => Ride.db.insertRow(
    s,
    Ride(
      crewId: crewId,
      date: date ?? Rules.todayIst(),
      status: status,
      pin: '1234',
      distanceKm: 12.5,
      tollCost: tollCost,
    ),
  );

  static Future<Split> split(
    Session s,
    int rideId,
    int payerId,
    int payeeId, {
    double amount = 60,
    SplitStatus status = SplitStatus.unpaid,
  }) => Split.db.insertRow(
    s,
    Split(
      rideId: rideId,
      payerId: payerId,
      payeeId: payeeId,
      amount: amount,
      status: status,
      upiLink: 'upi://pay',
    ),
  );
}
