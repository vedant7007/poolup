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

/// Driver verification and vehicle details shown on the driver card.
abstract class DriverProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DriverProfile._({
    this.id,
    required this.riderId,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleColour,
    this.plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    this.drivingNowUntil,
  }) : licenceVerified = licenceVerified ?? false,
       phoneVerified = phoneVerified ?? true,
       ratingSum = ratingSum ?? 0.0,
       ratingCount = ratingCount ?? 0,
       safetyScore = safetyScore ?? 90,
       maxSpeedKmh = maxSpeedKmh ?? 0.0,
       overspeedEvents = overspeedEvents ?? 0;

  factory DriverProfile({
    int? id,
    required int riderId,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil,
  }) = _DriverProfileImpl;

  factory DriverProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return DriverProfile(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      vehicleMake: jsonSerialization['vehicleMake'] as String?,
      vehicleModel: jsonSerialization['vehicleModel'] as String?,
      vehicleColour: jsonSerialization['vehicleColour'] as String?,
      plateNumber: jsonSerialization['plateNumber'] as String?,
      licenceVerified: jsonSerialization['licenceVerified'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['licenceVerified'],
            ),
      phoneVerified: jsonSerialization['phoneVerified'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['phoneVerified']),
      ratingSum: (jsonSerialization['ratingSum'] as num?)?.toDouble(),
      ratingCount: jsonSerialization['ratingCount'] as int?,
      safetyScore: jsonSerialization['safetyScore'] as int?,
      maxSpeedKmh: (jsonSerialization['maxSpeedKmh'] as num?)?.toDouble(),
      overspeedEvents: jsonSerialization['overspeedEvents'] as int?,
      drivingNowUntil: jsonSerialization['drivingNowUntil'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['drivingNowUntil'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int riderId;

  String? vehicleMake;

  String? vehicleModel;

  String? vehicleColour;

  String? plateNumber;

  bool licenceVerified;

  bool phoneVerified;

  double ratingSum;

  int ratingCount;

  int safetyScore;

  double maxSpeedKmh;

  int overspeedEvents;

  DateTime? drivingNowUntil;

  /// Returns a shallow copy of this [DriverProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DriverProfile copyWith({
    int? id,
    int? riderId,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DriverProfile',
      if (id != null) 'id': id,
      'riderId': riderId,
      if (vehicleMake != null) 'vehicleMake': vehicleMake,
      if (vehicleModel != null) 'vehicleModel': vehicleModel,
      if (vehicleColour != null) 'vehicleColour': vehicleColour,
      if (plateNumber != null) 'plateNumber': plateNumber,
      'licenceVerified': licenceVerified,
      'phoneVerified': phoneVerified,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'safetyScore': safetyScore,
      'maxSpeedKmh': maxSpeedKmh,
      'overspeedEvents': overspeedEvents,
      if (drivingNowUntil != null) 'drivingNowUntil': drivingNowUntil?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DriverProfile',
      if (id != null) 'id': id,
      'riderId': riderId,
      if (vehicleMake != null) 'vehicleMake': vehicleMake,
      if (vehicleModel != null) 'vehicleModel': vehicleModel,
      if (vehicleColour != null) 'vehicleColour': vehicleColour,
      if (plateNumber != null) 'plateNumber': plateNumber,
      'licenceVerified': licenceVerified,
      'phoneVerified': phoneVerified,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'safetyScore': safetyScore,
      'maxSpeedKmh': maxSpeedKmh,
      'overspeedEvents': overspeedEvents,
      if (drivingNowUntil != null) 'drivingNowUntil': drivingNowUntil?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DriverProfileImpl extends DriverProfile {
  _DriverProfileImpl({
    int? id,
    required int riderId,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil,
  }) : super._(
         id: id,
         riderId: riderId,
         vehicleMake: vehicleMake,
         vehicleModel: vehicleModel,
         vehicleColour: vehicleColour,
         plateNumber: plateNumber,
         licenceVerified: licenceVerified,
         phoneVerified: phoneVerified,
         ratingSum: ratingSum,
         ratingCount: ratingCount,
         safetyScore: safetyScore,
         maxSpeedKmh: maxSpeedKmh,
         overspeedEvents: overspeedEvents,
         drivingNowUntil: drivingNowUntil,
       );

  /// Returns a shallow copy of this [DriverProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DriverProfile copyWith({
    Object? id = _Undefined,
    int? riderId,
    Object? vehicleMake = _Undefined,
    Object? vehicleModel = _Undefined,
    Object? vehicleColour = _Undefined,
    Object? plateNumber = _Undefined,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil = const _isc.$UndefinedDateTime(),
  }) {
    return DriverProfile(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      vehicleMake: vehicleMake is String? ? vehicleMake : this.vehicleMake,
      vehicleModel: vehicleModel is String? ? vehicleModel : this.vehicleModel,
      vehicleColour: vehicleColour is String?
          ? vehicleColour
          : this.vehicleColour,
      plateNumber: plateNumber is String? ? plateNumber : this.plateNumber,
      licenceVerified: licenceVerified ?? this.licenceVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      ratingSum: ratingSum ?? this.ratingSum,
      ratingCount: ratingCount ?? this.ratingCount,
      safetyScore: safetyScore ?? this.safetyScore,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      overspeedEvents: overspeedEvents ?? this.overspeedEvents,
      drivingNowUntil: drivingNowUntil is _isc.UndefinedSentinel
          ? this.drivingNowUntil
          : drivingNowUntil,
    );
  }
}
