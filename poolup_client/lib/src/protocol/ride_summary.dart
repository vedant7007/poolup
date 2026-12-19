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
import 'package:poolup_client/src/protocol/protocol.dart' as _ipk7q09a;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'badge.dart' as _i55tj3uz;
import 'ride.dart' as _igk99k6l;
import 'split.dart' as _ixlvpu3w;

abstract class RideSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RideSummary._({
    required this.riderId,
    required this.ride,
    required this.myShare,
    required this.pointsEarned,
    required this.newStreak,
    required this.crewStreak,
    required this.moneySaved,
    required this.co2SavedKg,
    required this.newBadges,
    this.split,
  });

  factory RideSummary({
    required int riderId,
    required _igk99k6l.Ride ride,
    required double myShare,
    required int pointsEarned,
    required int newStreak,
    required int crewStreak,
    required double moneySaved,
    required double co2SavedKg,
    required List<_i55tj3uz.Badge> newBadges,
    _ixlvpu3w.Split? split,
  }) = _RideSummaryImpl;

  factory RideSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return RideSummary(
      riderId: jsonSerialization['riderId'] as int,
      ride: _ipk7q09a.Protocol().deserialize<_igk99k6l.Ride>(
        jsonSerialization['ride'],
      ),
      myShare: (jsonSerialization['myShare'] as num).toDouble(),
      pointsEarned: jsonSerialization['pointsEarned'] as int,
      newStreak: jsonSerialization['newStreak'] as int,
      crewStreak: jsonSerialization['crewStreak'] as int,
      moneySaved: (jsonSerialization['moneySaved'] as num).toDouble(),
      co2SavedKg: (jsonSerialization['co2SavedKg'] as num).toDouble(),
      newBadges: _ipk7q09a.Protocol().deserialize<List<_i55tj3uz.Badge>>(
        jsonSerialization['newBadges'],
      ),
      split: jsonSerialization['split'] == null
          ? null
          : _ipk7q09a.Protocol().deserialize<_ixlvpu3w.Split>(
              jsonSerialization['split'],
            ),
    );
  }

  int riderId;

  _igk99k6l.Ride ride;

  double myShare;

  int pointsEarned;

  int newStreak;

  int crewStreak;

  double moneySaved;

  double co2SavedKg;

  List<_i55tj3uz.Badge> newBadges;

  _ixlvpu3w.Split? split;

  /// Returns a shallow copy of this [RideSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RideSummary copyWith({
    int? riderId,
    _igk99k6l.Ride? ride,
    double? myShare,
    int? pointsEarned,
    int? newStreak,
    int? crewStreak,
    double? moneySaved,
    double? co2SavedKg,
    List<_i55tj3uz.Badge>? newBadges,
    _ixlvpu3w.Split? split = const _UndefinedRideSummary$split(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RideSummary',
      'riderId': riderId,
      'ride': ride.toJson(),
      'myShare': myShare,
      'pointsEarned': pointsEarned,
      'newStreak': newStreak,
      'crewStreak': crewStreak,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'newBadges': newBadges.toJson(valueToJson: (v) => v.toJson()),
      if (split != null) 'split': split?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RideSummary',
      'riderId': riderId,
      'ride': ride.toJsonForProtocol(),
      'myShare': myShare,
      'pointsEarned': pointsEarned,
      'newStreak': newStreak,
      'crewStreak': crewStreak,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'newBadges': newBadges.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (split != null) 'split': split?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedRideSummary$split extends _isc.UndefinedSentinel
    implements _ixlvpu3w.Split {
  const _UndefinedRideSummary$split();
}

class _RideSummaryImpl extends RideSummary {
  _RideSummaryImpl({
    required int riderId,
    required _igk99k6l.Ride ride,
    required double myShare,
    required int pointsEarned,
    required int newStreak,
    required int crewStreak,
    required double moneySaved,
    required double co2SavedKg,
    required List<_i55tj3uz.Badge> newBadges,
    _ixlvpu3w.Split? split,
  }) : super._(
         riderId: riderId,
         ride: ride,
         myShare: myShare,
         pointsEarned: pointsEarned,
         newStreak: newStreak,
         crewStreak: crewStreak,
         moneySaved: moneySaved,
         co2SavedKg: co2SavedKg,
         newBadges: newBadges,
         split: split,
       );

  /// Returns a shallow copy of this [RideSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RideSummary copyWith({
    int? riderId,
    _igk99k6l.Ride? ride,
    double? myShare,
    int? pointsEarned,
    int? newStreak,
    int? crewStreak,
    double? moneySaved,
    double? co2SavedKg,
    List<_i55tj3uz.Badge>? newBadges,
    _ixlvpu3w.Split? split = const _UndefinedRideSummary$split(),
  }) {
    return RideSummary(
      riderId: riderId ?? this.riderId,
      ride: ride ?? this.ride.copyWith(),
      myShare: myShare ?? this.myShare,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      newStreak: newStreak ?? this.newStreak,
      crewStreak: crewStreak ?? this.crewStreak,
      moneySaved: moneySaved ?? this.moneySaved,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      newBadges:
          newBadges ?? this.newBadges.map((e0) => e0.copyWith()).toList(),
      split: split is _isc.UndefinedSentinel ? this.split?.copyWith() : split,
    );
  }
}
