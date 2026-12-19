/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class CityImpact
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CityImpact._({
    required this.riders,
    required this.activeCrews,
    required this.orgs,
    required this.rides,
    required this.seatsShared,
    required this.moneySaved,
    required this.co2SavedKg,
    required this.kmPooled,
    required this.carTripsAvoided,
    required this.carsOffRoadDaily,
    required this.treesEquivalent,
    required this.avgCrewStreak,
    required this.noShowRate,
  });

  factory CityImpact({
    required int riders,
    required int activeCrews,
    required int orgs,
    required int rides,
    required int seatsShared,
    required double moneySaved,
    required double co2SavedKg,
    required double kmPooled,
    required int carTripsAvoided,
    required double carsOffRoadDaily,
    required double treesEquivalent,
    required double avgCrewStreak,
    required double noShowRate,
  }) = _CityImpactImpl;

  factory CityImpact.fromJson(Map<String, dynamic> jsonSerialization) {
    return CityImpact(
      riders: jsonSerialization['riders'] as int,
      activeCrews: jsonSerialization['activeCrews'] as int,
      orgs: jsonSerialization['orgs'] as int,
      rides: jsonSerialization['rides'] as int,
      seatsShared: jsonSerialization['seatsShared'] as int,
      moneySaved: (jsonSerialization['moneySaved'] as num).toDouble(),
      co2SavedKg: (jsonSerialization['co2SavedKg'] as num).toDouble(),
      kmPooled: (jsonSerialization['kmPooled'] as num).toDouble(),
      carTripsAvoided: jsonSerialization['carTripsAvoided'] as int,
      carsOffRoadDaily: (jsonSerialization['carsOffRoadDaily'] as num)
          .toDouble(),
      treesEquivalent: (jsonSerialization['treesEquivalent'] as num).toDouble(),
      avgCrewStreak: (jsonSerialization['avgCrewStreak'] as num).toDouble(),
      noShowRate: (jsonSerialization['noShowRate'] as num).toDouble(),
    );
  }

  int riders;

  int activeCrews;

  int orgs;

  int rides;

  int seatsShared;

  double moneySaved;

  double co2SavedKg;

  double kmPooled;

  int carTripsAvoided;

  double carsOffRoadDaily;

  double treesEquivalent;

  double avgCrewStreak;

  double noShowRate;

  /// Returns a shallow copy of this [CityImpact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CityImpact copyWith({
    int? riders,
    int? activeCrews,
    int? orgs,
    int? rides,
    int? seatsShared,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
    int? carTripsAvoided,
    double? carsOffRoadDaily,
    double? treesEquivalent,
    double? avgCrewStreak,
    double? noShowRate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CityImpact',
      'riders': riders,
      'activeCrews': activeCrews,
      'orgs': orgs,
      'rides': rides,
      'seatsShared': seatsShared,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'kmPooled': kmPooled,
      'carTripsAvoided': carTripsAvoided,
      'carsOffRoadDaily': carsOffRoadDaily,
      'treesEquivalent': treesEquivalent,
      'avgCrewStreak': avgCrewStreak,
      'noShowRate': noShowRate,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CityImpact',
      'riders': riders,
      'activeCrews': activeCrews,
      'orgs': orgs,
      'rides': rides,
      'seatsShared': seatsShared,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'kmPooled': kmPooled,
      'carTripsAvoided': carTripsAvoided,
      'carsOffRoadDaily': carsOffRoadDaily,
      'treesEquivalent': treesEquivalent,
      'avgCrewStreak': avgCrewStreak,
      'noShowRate': noShowRate,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CityImpactImpl extends CityImpact {
  _CityImpactImpl({
    required int riders,
    required int activeCrews,
    required int orgs,
    required int rides,
    required int seatsShared,
    required double moneySaved,
    required double co2SavedKg,
    required double kmPooled,
    required int carTripsAvoided,
    required double carsOffRoadDaily,
    required double treesEquivalent,
    required double avgCrewStreak,
    required double noShowRate,
  }) : super._(
         riders: riders,
         activeCrews: activeCrews,
         orgs: orgs,
         rides: rides,
         seatsShared: seatsShared,
         moneySaved: moneySaved,
         co2SavedKg: co2SavedKg,
         kmPooled: kmPooled,
         carTripsAvoided: carTripsAvoided,
         carsOffRoadDaily: carsOffRoadDaily,
         treesEquivalent: treesEquivalent,
         avgCrewStreak: avgCrewStreak,
         noShowRate: noShowRate,
       );

  /// Returns a shallow copy of this [CityImpact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CityImpact copyWith({
    int? riders,
    int? activeCrews,
    int? orgs,
    int? rides,
    int? seatsShared,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
    int? carTripsAvoided,
    double? carsOffRoadDaily,
    double? treesEquivalent,
    double? avgCrewStreak,
    double? noShowRate,
  }) {
    return CityImpact(
      riders: riders ?? this.riders,
      activeCrews: activeCrews ?? this.activeCrews,
      orgs: orgs ?? this.orgs,
      rides: rides ?? this.rides,
      seatsShared: seatsShared ?? this.seatsShared,
      moneySaved: moneySaved ?? this.moneySaved,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      kmPooled: kmPooled ?? this.kmPooled,
      carTripsAvoided: carTripsAvoided ?? this.carTripsAvoided,
      carsOffRoadDaily: carsOffRoadDaily ?? this.carsOffRoadDaily,
      treesEquivalent: treesEquivalent ?? this.treesEquivalent,
      avgCrewStreak: avgCrewStreak ?? this.avgCrewStreak,
      noShowRate: noShowRate ?? this.noShowRate,
    );
  }
}
