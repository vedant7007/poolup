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
import 'driver_card.dart' as _ivb2azbi;
import 'live_request.dart' as _ild3p8e7;
import 'transit_option.dart' as _igex4vmh;

/// Rider or driver view of one live request.
abstract class LivePoolView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LivePoolView._({
    required this.request,
    required this.secondsLeft,
    this.driver,
    this.rider,
    required this.driversNearby,
    required this.transit,
    required this.pickupKm,
    required this.nightRule,
  });

  factory LivePoolView({
    required _ild3p8e7.LiveRequest request,
    required int secondsLeft,
    _ivb2azbi.DriverCard? driver,
    _ivb2azbi.DriverCard? rider,
    required int driversNearby,
    required List<_igex4vmh.TransitOption> transit,
    required double pickupKm,
    required bool nightRule,
  }) = _LivePoolViewImpl;

  factory LivePoolView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LivePoolView(
      request: _ipk7q09a.Protocol().deserialize<_ild3p8e7.LiveRequest>(
        jsonSerialization['request'],
      ),
      secondsLeft: jsonSerialization['secondsLeft'] as int,
      driver: jsonSerialization['driver'] == null
          ? null
          : _ipk7q09a.Protocol().deserialize<_ivb2azbi.DriverCard>(
              jsonSerialization['driver'],
            ),
      rider: jsonSerialization['rider'] == null
          ? null
          : _ipk7q09a.Protocol().deserialize<_ivb2azbi.DriverCard>(
              jsonSerialization['rider'],
            ),
      driversNearby: jsonSerialization['driversNearby'] as int,
      transit: _ipk7q09a.Protocol().deserialize<List<_igex4vmh.TransitOption>>(
        jsonSerialization['transit'],
      ),
      pickupKm: (jsonSerialization['pickupKm'] as num).toDouble(),
      nightRule: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['nightRule'],
      ),
    );
  }

  _ild3p8e7.LiveRequest request;

  int secondsLeft;

  _ivb2azbi.DriverCard? driver;

  _ivb2azbi.DriverCard? rider;

  int driversNearby;

  List<_igex4vmh.TransitOption> transit;

  double pickupKm;

  bool nightRule;

  /// Returns a shallow copy of this [LivePoolView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LivePoolView copyWith({
    _ild3p8e7.LiveRequest? request,
    int? secondsLeft,
    _ivb2azbi.DriverCard? driver = const _UndefinedLivePoolView$driver(),
    _ivb2azbi.DriverCard? rider = const _UndefinedLivePoolView$driver(),
    int? driversNearby,
    List<_igex4vmh.TransitOption>? transit,
    double? pickupKm,
    bool? nightRule,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LivePoolView',
      'request': request.toJson(),
      'secondsLeft': secondsLeft,
      if (driver != null) 'driver': driver?.toJson(),
      if (rider != null) 'rider': rider?.toJson(),
      'driversNearby': driversNearby,
      'transit': transit.toJson(valueToJson: (v) => v.toJson()),
      'pickupKm': pickupKm,
      'nightRule': nightRule,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LivePoolView',
      'request': request.toJsonForProtocol(),
      'secondsLeft': secondsLeft,
      if (driver != null) 'driver': driver?.toJsonForProtocol(),
      if (rider != null) 'rider': rider?.toJsonForProtocol(),
      'driversNearby': driversNearby,
      'transit': transit.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'pickupKm': pickupKm,
      'nightRule': nightRule,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedLivePoolView$driver extends _isc.UndefinedSentinel
    implements _ivb2azbi.DriverCard {
  const _UndefinedLivePoolView$driver();
}

class _LivePoolViewImpl extends LivePoolView {
  _LivePoolViewImpl({
    required _ild3p8e7.LiveRequest request,
    required int secondsLeft,
    _ivb2azbi.DriverCard? driver,
    _ivb2azbi.DriverCard? rider,
    required int driversNearby,
    required List<_igex4vmh.TransitOption> transit,
    required double pickupKm,
    required bool nightRule,
  }) : super._(
         request: request,
         secondsLeft: secondsLeft,
         driver: driver,
         rider: rider,
         driversNearby: driversNearby,
         transit: transit,
         pickupKm: pickupKm,
         nightRule: nightRule,
       );

  /// Returns a shallow copy of this [LivePoolView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LivePoolView copyWith({
    _ild3p8e7.LiveRequest? request,
    int? secondsLeft,
    _ivb2azbi.DriverCard? driver = const _UndefinedLivePoolView$driver(),
    _ivb2azbi.DriverCard? rider = const _UndefinedLivePoolView$driver(),
    int? driversNearby,
    List<_igex4vmh.TransitOption>? transit,
    double? pickupKm,
    bool? nightRule,
  }) {
    return LivePoolView(
      request: request ?? this.request.copyWith(),
      secondsLeft: secondsLeft ?? this.secondsLeft,
      driver: driver is _isc.UndefinedSentinel
          ? this.driver?.copyWith()
          : driver,
      rider: rider is _isc.UndefinedSentinel ? this.rider?.copyWith() : rider,
      driversNearby: driversNearby ?? this.driversNearby,
      transit: transit ?? this.transit.map((e0) => e0.copyWith()).toList(),
      pickupKm: pickupKm ?? this.pickupKm,
      nightRule: nightRule ?? this.nightRule,
    );
  }
}
