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
import 'trip_request.dart' as _i34bvq9q;

/// One upcoming scheduled trip with the seat requests on it.
abstract class ScheduledTrip
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScheduledTrip._({
    required this.plan,
    required this.requests,
    required this.seatsTaken,
  });

  factory ScheduledTrip({
    required _inzpjabo.CommutePlan plan,
    required List<_i34bvq9q.TripRequest> requests,
    required int seatsTaken,
  }) = _ScheduledTripImpl;

  factory ScheduledTrip.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScheduledTrip(
      plan: _ipk7q09a.Protocol().deserialize<_inzpjabo.CommutePlan>(
        jsonSerialization['plan'],
      ),
      requests: _ipk7q09a.Protocol().deserialize<List<_i34bvq9q.TripRequest>>(
        jsonSerialization['requests'],
      ),
      seatsTaken: jsonSerialization['seatsTaken'] as int,
    );
  }

  _inzpjabo.CommutePlan plan;

  List<_i34bvq9q.TripRequest> requests;

  int seatsTaken;

  /// Returns a shallow copy of this [ScheduledTrip]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScheduledTrip copyWith({
    _inzpjabo.CommutePlan? plan,
    List<_i34bvq9q.TripRequest>? requests,
    int? seatsTaken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScheduledTrip',
      'plan': plan.toJson(),
      'requests': requests.toJson(valueToJson: (v) => v.toJson()),
      'seatsTaken': seatsTaken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScheduledTrip',
      'plan': plan.toJsonForProtocol(),
      'requests': requests.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'seatsTaken': seatsTaken,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ScheduledTripImpl extends ScheduledTrip {
  _ScheduledTripImpl({
    required _inzpjabo.CommutePlan plan,
    required List<_i34bvq9q.TripRequest> requests,
    required int seatsTaken,
  }) : super._(
         plan: plan,
         requests: requests,
         seatsTaken: seatsTaken,
       );

  /// Returns a shallow copy of this [ScheduledTrip]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScheduledTrip copyWith({
    _inzpjabo.CommutePlan? plan,
    List<_i34bvq9q.TripRequest>? requests,
    int? seatsTaken,
  }) {
    return ScheduledTrip(
      plan: plan ?? this.plan.copyWith(),
      requests: requests ?? this.requests.map((e0) => e0.copyWith()).toList(),
      seatsTaken: seatsTaken ?? this.seatsTaken,
    );
  }
}
