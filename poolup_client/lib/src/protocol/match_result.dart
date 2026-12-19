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
import 'commute_plan.dart' as _inzpjabo;
import 'rider.dart' as _ip9hsy4o;

abstract class MatchResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MatchResult._({
    required this.plan,
    required this.rider,
    this.crewId,
    required this.score,
    required this.pickupScore,
    required this.dropScore,
    required this.timeScore,
    required this.dayScore,
    required this.orgScore,
    required this.reliabilityScore,
    required this.pickupKm,
    required this.dropKm,
    required this.timeDiffMin,
    required this.sharedDays,
    required this.sameOrg,
    required this.estShare,
  });

  factory MatchResult({
    required _inzpjabo.CommutePlan plan,
    required _ip9hsy4o.Rider rider,
    int? crewId,
    required int score,
    required double pickupScore,
    required double dropScore,
    required double timeScore,
    required double dayScore,
    required double orgScore,
    required double reliabilityScore,
    required double pickupKm,
    required double dropKm,
    required int timeDiffMin,
    required List<int> sharedDays,
    required bool sameOrg,
    required double estShare,
  }) = _MatchResultImpl;

  factory MatchResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchResult(
      plan: _ipk7q09a.Protocol().deserialize<_inzpjabo.CommutePlan>(
        jsonSerialization['plan'],
      ),
      rider: _ipk7q09a.Protocol().deserialize<_ip9hsy4o.Rider>(
        jsonSerialization['rider'],
      ),
      crewId: jsonSerialization['crewId'] as int?,
      score: jsonSerialization['score'] as int,
      pickupScore: (jsonSerialization['pickupScore'] as num).toDouble(),
      dropScore: (jsonSerialization['dropScore'] as num).toDouble(),
      timeScore: (jsonSerialization['timeScore'] as num).toDouble(),
      dayScore: (jsonSerialization['dayScore'] as num).toDouble(),
      orgScore: (jsonSerialization['orgScore'] as num).toDouble(),
      reliabilityScore: (jsonSerialization['reliabilityScore'] as num)
          .toDouble(),
      pickupKm: (jsonSerialization['pickupKm'] as num).toDouble(),
      dropKm: (jsonSerialization['dropKm'] as num).toDouble(),
      timeDiffMin: jsonSerialization['timeDiffMin'] as int,
      sharedDays: _ipk7q09a.Protocol().deserialize<List<int>>(
        jsonSerialization['sharedDays'],
      ),
      sameOrg: _isc.BoolJsonExtension.fromJson(jsonSerialization['sameOrg']),
      estShare: (jsonSerialization['estShare'] as num).toDouble(),
    );
  }

  _inzpjabo.CommutePlan plan;

  _ip9hsy4o.Rider rider;

  int? crewId;

  int score;

  double pickupScore;

  double dropScore;

  double timeScore;

  double dayScore;

  double orgScore;

  double reliabilityScore;

  double pickupKm;

  double dropKm;

  int timeDiffMin;

  List<int> sharedDays;

  bool sameOrg;

  double estShare;

  /// Returns a shallow copy of this [MatchResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MatchResult copyWith({
    _inzpjabo.CommutePlan? plan,
    _ip9hsy4o.Rider? rider,
    int? crewId,
    int? score,
    double? pickupScore,
    double? dropScore,
    double? timeScore,
    double? dayScore,
    double? orgScore,
    double? reliabilityScore,
    double? pickupKm,
    double? dropKm,
    int? timeDiffMin,
    List<int>? sharedDays,
    bool? sameOrg,
    double? estShare,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchResult',
      'plan': plan.toJson(),
      'rider': rider.toJson(),
      if (crewId != null) 'crewId': crewId,
      'score': score,
      'pickupScore': pickupScore,
      'dropScore': dropScore,
      'timeScore': timeScore,
      'dayScore': dayScore,
      'orgScore': orgScore,
      'reliabilityScore': reliabilityScore,
      'pickupKm': pickupKm,
      'dropKm': dropKm,
      'timeDiffMin': timeDiffMin,
      'sharedDays': sharedDays.toJson(),
      'sameOrg': sameOrg,
      'estShare': estShare,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchResult',
      'plan': plan.toJsonForProtocol(),
      'rider': rider.toJsonForProtocol(),
      if (crewId != null) 'crewId': crewId,
      'score': score,
      'pickupScore': pickupScore,
      'dropScore': dropScore,
      'timeScore': timeScore,
      'dayScore': dayScore,
      'orgScore': orgScore,
      'reliabilityScore': reliabilityScore,
      'pickupKm': pickupKm,
      'dropKm': dropKm,
      'timeDiffMin': timeDiffMin,
      'sharedDays': sharedDays.toJson(),
      'sameOrg': sameOrg,
      'estShare': estShare,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchResultImpl extends MatchResult {
  _MatchResultImpl({
    required _inzpjabo.CommutePlan plan,
    required _ip9hsy4o.Rider rider,
    int? crewId,
    required int score,
    required double pickupScore,
    required double dropScore,
    required double timeScore,
    required double dayScore,
    required double orgScore,
    required double reliabilityScore,
    required double pickupKm,
    required double dropKm,
    required int timeDiffMin,
    required List<int> sharedDays,
    required bool sameOrg,
    required double estShare,
  }) : super._(
         plan: plan,
         rider: rider,
         crewId: crewId,
         score: score,
         pickupScore: pickupScore,
         dropScore: dropScore,
         timeScore: timeScore,
         dayScore: dayScore,
         orgScore: orgScore,
         reliabilityScore: reliabilityScore,
         pickupKm: pickupKm,
         dropKm: dropKm,
         timeDiffMin: timeDiffMin,
         sharedDays: sharedDays,
         sameOrg: sameOrg,
         estShare: estShare,
       );

  /// Returns a shallow copy of this [MatchResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MatchResult copyWith({
    _inzpjabo.CommutePlan? plan,
    _ip9hsy4o.Rider? rider,
    Object? crewId = _Undefined,
    int? score,
    double? pickupScore,
    double? dropScore,
    double? timeScore,
    double? dayScore,
    double? orgScore,
    double? reliabilityScore,
    double? pickupKm,
    double? dropKm,
    int? timeDiffMin,
    List<int>? sharedDays,
    bool? sameOrg,
    double? estShare,
  }) {
    return MatchResult(
      plan: plan ?? this.plan.copyWith(),
      rider: rider ?? this.rider.copyWith(),
      crewId: crewId is int? ? crewId : this.crewId,
      score: score ?? this.score,
      pickupScore: pickupScore ?? this.pickupScore,
      dropScore: dropScore ?? this.dropScore,
      timeScore: timeScore ?? this.timeScore,
      dayScore: dayScore ?? this.dayScore,
      orgScore: orgScore ?? this.orgScore,
      reliabilityScore: reliabilityScore ?? this.reliabilityScore,
      pickupKm: pickupKm ?? this.pickupKm,
      dropKm: dropKm ?? this.dropKm,
      timeDiffMin: timeDiffMin ?? this.timeDiffMin,
      sharedDays: sharedDays ?? this.sharedDays.map((e0) => e0).toList(),
      sameOrg: sameOrg ?? this.sameOrg,
      estShare: estShare ?? this.estShare,
    );
  }
}
