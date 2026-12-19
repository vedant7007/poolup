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
import 'vehicle_type.dart' as _ipxcwtjv;

/// What a rider sees about a driver before accepting and during a ride.
abstract class DriverCard
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DriverCard._({
    required this.riderId,
    required this.name,
    this.gender,
    required this.phoneMasked,
    required this.vehicle,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleColour,
    this.plateNumber,
    required this.licenceVerified,
    required this.phoneVerified,
    required this.orgVerified,
    this.orgName,
    required this.rating,
    required this.ratingCount,
    required this.totalRides,
    required this.safetyScore,
    required this.reliability,
  });

  factory DriverCard({
    required int riderId,
    required String name,
    String? gender,
    required String phoneMasked,
    required _ipxcwtjv.VehicleType vehicle,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    required bool licenceVerified,
    required bool phoneVerified,
    required bool orgVerified,
    String? orgName,
    required double rating,
    required int ratingCount,
    required int totalRides,
    required int safetyScore,
    required int reliability,
  }) = _DriverCardImpl;

  factory DriverCard.fromJson(Map<String, dynamic> jsonSerialization) {
    return DriverCard(
      riderId: jsonSerialization['riderId'] as int,
      name: jsonSerialization['name'] as String,
      gender: jsonSerialization['gender'] as String?,
      phoneMasked: jsonSerialization['phoneMasked'] as String,
      vehicle: _ipxcwtjv.VehicleType.fromJson(
        (jsonSerialization['vehicle'] as String),
      ),
      vehicleMake: jsonSerialization['vehicleMake'] as String?,
      vehicleModel: jsonSerialization['vehicleModel'] as String?,
      vehicleColour: jsonSerialization['vehicleColour'] as String?,
      plateNumber: jsonSerialization['plateNumber'] as String?,
      licenceVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['licenceVerified'],
      ),
      phoneVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['phoneVerified'],
      ),
      orgVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['orgVerified'],
      ),
      orgName: jsonSerialization['orgName'] as String?,
      rating: (jsonSerialization['rating'] as num).toDouble(),
      ratingCount: jsonSerialization['ratingCount'] as int,
      totalRides: jsonSerialization['totalRides'] as int,
      safetyScore: jsonSerialization['safetyScore'] as int,
      reliability: jsonSerialization['reliability'] as int,
    );
  }

  int riderId;

  String name;

  String? gender;

  String phoneMasked;

  _ipxcwtjv.VehicleType vehicle;

  String? vehicleMake;

  String? vehicleModel;

  String? vehicleColour;

  String? plateNumber;

  bool licenceVerified;

  bool phoneVerified;

  bool orgVerified;

  String? orgName;

  double rating;

  int ratingCount;

  int totalRides;

  int safetyScore;

  int reliability;

  /// Returns a shallow copy of this [DriverCard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DriverCard copyWith({
    int? riderId,
    String? name,
    String? gender,
    String? phoneMasked,
    _ipxcwtjv.VehicleType? vehicle,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    bool? orgVerified,
    String? orgName,
    double? rating,
    int? ratingCount,
    int? totalRides,
    int? safetyScore,
    int? reliability,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DriverCard',
      'riderId': riderId,
      'name': name,
      if (gender != null) 'gender': gender,
      'phoneMasked': phoneMasked,
      'vehicle': vehicle.toJson(),
      if (vehicleMake != null) 'vehicleMake': vehicleMake,
      if (vehicleModel != null) 'vehicleModel': vehicleModel,
      if (vehicleColour != null) 'vehicleColour': vehicleColour,
      if (plateNumber != null) 'plateNumber': plateNumber,
      'licenceVerified': licenceVerified,
      'phoneVerified': phoneVerified,
      'orgVerified': orgVerified,
      if (orgName != null) 'orgName': orgName,
      'rating': rating,
      'ratingCount': ratingCount,
      'totalRides': totalRides,
      'safetyScore': safetyScore,
      'reliability': reliability,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DriverCard',
      'riderId': riderId,
      'name': name,
      if (gender != null) 'gender': gender,
      'phoneMasked': phoneMasked,
      'vehicle': vehicle.toJson(),
      if (vehicleMake != null) 'vehicleMake': vehicleMake,
      if (vehicleModel != null) 'vehicleModel': vehicleModel,
      if (vehicleColour != null) 'vehicleColour': vehicleColour,
      if (plateNumber != null) 'plateNumber': plateNumber,
      'licenceVerified': licenceVerified,
      'phoneVerified': phoneVerified,
      'orgVerified': orgVerified,
      if (orgName != null) 'orgName': orgName,
      'rating': rating,
      'ratingCount': ratingCount,
      'totalRides': totalRides,
      'safetyScore': safetyScore,
      'reliability': reliability,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DriverCardImpl extends DriverCard {
  _DriverCardImpl({
    required int riderId,
    required String name,
    String? gender,
    required String phoneMasked,
    required _ipxcwtjv.VehicleType vehicle,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    required bool licenceVerified,
    required bool phoneVerified,
    required bool orgVerified,
    String? orgName,
    required double rating,
    required int ratingCount,
    required int totalRides,
    required int safetyScore,
    required int reliability,
  }) : super._(
         riderId: riderId,
         name: name,
         gender: gender,
         phoneMasked: phoneMasked,
         vehicle: vehicle,
         vehicleMake: vehicleMake,
         vehicleModel: vehicleModel,
         vehicleColour: vehicleColour,
         plateNumber: plateNumber,
         licenceVerified: licenceVerified,
         phoneVerified: phoneVerified,
         orgVerified: orgVerified,
         orgName: orgName,
         rating: rating,
         ratingCount: ratingCount,
         totalRides: totalRides,
         safetyScore: safetyScore,
         reliability: reliability,
       );

  /// Returns a shallow copy of this [DriverCard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DriverCard copyWith({
    int? riderId,
    String? name,
    Object? gender = _Undefined,
    String? phoneMasked,
    _ipxcwtjv.VehicleType? vehicle,
    Object? vehicleMake = _Undefined,
    Object? vehicleModel = _Undefined,
    Object? vehicleColour = _Undefined,
    Object? plateNumber = _Undefined,
    bool? licenceVerified,
    bool? phoneVerified,
    bool? orgVerified,
    Object? orgName = _Undefined,
    double? rating,
    int? ratingCount,
    int? totalRides,
    int? safetyScore,
    int? reliability,
  }) {
    return DriverCard(
      riderId: riderId ?? this.riderId,
      name: name ?? this.name,
      gender: gender is String? ? gender : this.gender,
      phoneMasked: phoneMasked ?? this.phoneMasked,
      vehicle: vehicle ?? this.vehicle,
      vehicleMake: vehicleMake is String? ? vehicleMake : this.vehicleMake,
      vehicleModel: vehicleModel is String? ? vehicleModel : this.vehicleModel,
      vehicleColour: vehicleColour is String?
          ? vehicleColour
          : this.vehicleColour,
      plateNumber: plateNumber is String? ? plateNumber : this.plateNumber,
      licenceVerified: licenceVerified ?? this.licenceVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      orgVerified: orgVerified ?? this.orgVerified,
      orgName: orgName is String? ? orgName : this.orgName,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      totalRides: totalRides ?? this.totalRides,
      safetyScore: safetyScore ?? this.safetyScore,
      reliability: reliability ?? this.reliability,
    );
  }
}
