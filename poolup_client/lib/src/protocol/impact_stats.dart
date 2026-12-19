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

abstract class ImpactStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ImpactStats._({
    required this.rides,
    required this.moneySaved,
    required this.co2SavedKg,
    required this.kmPooled,
  });

  factory ImpactStats({
    required int rides,
    required double moneySaved,
    required double co2SavedKg,
    required double kmPooled,
  }) = _ImpactStatsImpl;

  factory ImpactStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return ImpactStats(
      rides: jsonSerialization['rides'] as int,
      moneySaved: (jsonSerialization['moneySaved'] as num).toDouble(),
      co2SavedKg: (jsonSerialization['co2SavedKg'] as num).toDouble(),
      kmPooled: (jsonSerialization['kmPooled'] as num).toDouble(),
    );
  }

  int rides;

  double moneySaved;

  double co2SavedKg;

  double kmPooled;

  /// Returns a shallow copy of this [ImpactStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ImpactStats copyWith({
    int? rides,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ImpactStats',
      'rides': rides,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'kmPooled': kmPooled,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ImpactStats',
      'rides': rides,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'kmPooled': kmPooled,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ImpactStatsImpl extends ImpactStats {
  _ImpactStatsImpl({
    required int rides,
    required double moneySaved,
    required double co2SavedKg,
    required double kmPooled,
  }) : super._(
         rides: rides,
         moneySaved: moneySaved,
         co2SavedKg: co2SavedKg,
         kmPooled: kmPooled,
       );

  /// Returns a shallow copy of this [ImpactStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ImpactStats copyWith({
    int? rides,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
  }) {
    return ImpactStats(
      rides: rides ?? this.rides,
      moneySaved: moneySaved ?? this.moneySaved,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      kmPooled: kmPooled ?? this.kmPooled,
    );
  }
}
