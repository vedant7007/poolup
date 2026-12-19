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
import 'plan_role.dart' as _idkmmfoz;
import 'plan_type.dart' as _i0thmm5k;
import 'vehicle_type.dart' as _ipxcwtjv;

abstract class CommutePlan
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CommutePlan._({
    this.id,
    required this.riderId,
    required this.role,
    required this.type,
    required this.vehicle,
    int? seats,
    required this.pickupLabel,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropLabel,
    required this.dropLat,
    required this.dropLng,
    required this.departMinutes,
    int? flexMinutes,
    required this.days,
    this.oneTimeDate,
    double? distanceKm,
    bool? active,
  }) : seats = seats ?? 1,
       flexMinutes = flexMinutes ?? 30,
       distanceKm = distanceKm ?? 0.0,
       active = active ?? true;

  factory CommutePlan({
    int? id,
    required int riderId,
    required _idkmmfoz.PlanRole role,
    required _i0thmm5k.PlanType type,
    required _ipxcwtjv.VehicleType vehicle,
    int? seats,
    required String pickupLabel,
    required double pickupLat,
    required double pickupLng,
    required String dropLabel,
    required double dropLat,
    required double dropLng,
    required int departMinutes,
    int? flexMinutes,
    required List<int> days,
    DateTime? oneTimeDate,
    double? distanceKm,
    bool? active,
  }) = _CommutePlanImpl;

  factory CommutePlan.fromJson(Map<String, dynamic> jsonSerialization) {
    return CommutePlan(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      role: _idkmmfoz.PlanRole.fromJson((jsonSerialization['role'] as String)),
      type: _i0thmm5k.PlanType.fromJson((jsonSerialization['type'] as String)),
      vehicle: _ipxcwtjv.VehicleType.fromJson(
        (jsonSerialization['vehicle'] as String),
      ),
      seats: jsonSerialization['seats'] as int?,
      pickupLabel: jsonSerialization['pickupLabel'] as String,
      pickupLat: (jsonSerialization['pickupLat'] as num).toDouble(),
      pickupLng: (jsonSerialization['pickupLng'] as num).toDouble(),
      dropLabel: jsonSerialization['dropLabel'] as String,
      dropLat: (jsonSerialization['dropLat'] as num).toDouble(),
      dropLng: (jsonSerialization['dropLng'] as num).toDouble(),
      departMinutes: jsonSerialization['departMinutes'] as int,
      flexMinutes: jsonSerialization['flexMinutes'] as int?,
      days: _ipk7q09a.Protocol().deserialize<List<int>>(
        jsonSerialization['days'],
      ),
      oneTimeDate: jsonSerialization['oneTimeDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['oneTimeDate'],
            ),
      distanceKm: (jsonSerialization['distanceKm'] as num?)?.toDouble(),
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int riderId;

  _idkmmfoz.PlanRole role;

  _i0thmm5k.PlanType type;

  _ipxcwtjv.VehicleType vehicle;

  int seats;

  String pickupLabel;

  double pickupLat;

  double pickupLng;

  String dropLabel;

  double dropLat;

  double dropLng;

  int departMinutes;

  int flexMinutes;

  List<int> days;

  DateTime? oneTimeDate;

  double distanceKm;

  bool active;

  /// Returns a shallow copy of this [CommutePlan]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CommutePlan copyWith({
    int? id,
    int? riderId,
    _idkmmfoz.PlanRole? role,
    _i0thmm5k.PlanType? type,
    _ipxcwtjv.VehicleType? vehicle,
    int? seats,
    String? pickupLabel,
    double? pickupLat,
    double? pickupLng,
    String? dropLabel,
    double? dropLat,
    double? dropLng,
    int? departMinutes,
    int? flexMinutes,
    List<int>? days,
    DateTime? oneTimeDate = const _isc.$UndefinedDateTime(),
    double? distanceKm,
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CommutePlan',
      if (id != null) 'id': id,
      'riderId': riderId,
      'role': role.toJson(),
      'type': type.toJson(),
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'pickupLabel': pickupLabel,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropLabel': dropLabel,
      'dropLat': dropLat,
      'dropLng': dropLng,
      'departMinutes': departMinutes,
      'flexMinutes': flexMinutes,
      'days': days.toJson(),
      if (oneTimeDate != null) 'oneTimeDate': oneTimeDate?.toJson(),
      'distanceKm': distanceKm,
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CommutePlan',
      if (id != null) 'id': id,
      'riderId': riderId,
      'role': role.toJson(),
      'type': type.toJson(),
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'pickupLabel': pickupLabel,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropLabel': dropLabel,
      'dropLat': dropLat,
      'dropLng': dropLng,
      'departMinutes': departMinutes,
      'flexMinutes': flexMinutes,
      'days': days.toJson(),
      if (oneTimeDate != null) 'oneTimeDate': oneTimeDate?.toJson(),
      'distanceKm': distanceKm,
      'active': active,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CommutePlanImpl extends CommutePlan {
  _CommutePlanImpl({
    int? id,
    required int riderId,
    required _idkmmfoz.PlanRole role,
    required _i0thmm5k.PlanType type,
    required _ipxcwtjv.VehicleType vehicle,
    int? seats,
    required String pickupLabel,
    required double pickupLat,
    required double pickupLng,
    required String dropLabel,
    required double dropLat,
    required double dropLng,
    required int departMinutes,
    int? flexMinutes,
    required List<int> days,
    DateTime? oneTimeDate,
    double? distanceKm,
    bool? active,
  }) : super._(
         id: id,
         riderId: riderId,
         role: role,
         type: type,
         vehicle: vehicle,
         seats: seats,
         pickupLabel: pickupLabel,
         pickupLat: pickupLat,
         pickupLng: pickupLng,
         dropLabel: dropLabel,
         dropLat: dropLat,
         dropLng: dropLng,
         departMinutes: departMinutes,
         flexMinutes: flexMinutes,
         days: days,
         oneTimeDate: oneTimeDate,
         distanceKm: distanceKm,
         active: active,
       );

  /// Returns a shallow copy of this [CommutePlan]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CommutePlan copyWith({
    Object? id = _Undefined,
    int? riderId,
    _idkmmfoz.PlanRole? role,
    _i0thmm5k.PlanType? type,
    _ipxcwtjv.VehicleType? vehicle,
    int? seats,
    String? pickupLabel,
    double? pickupLat,
    double? pickupLng,
    String? dropLabel,
    double? dropLat,
    double? dropLng,
    int? departMinutes,
    int? flexMinutes,
    List<int>? days,
    DateTime? oneTimeDate = const _isc.$UndefinedDateTime(),
    double? distanceKm,
    bool? active,
  }) {
    return CommutePlan(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      role: role ?? this.role,
      type: type ?? this.type,
      vehicle: vehicle ?? this.vehicle,
      seats: seats ?? this.seats,
      pickupLabel: pickupLabel ?? this.pickupLabel,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropLabel: dropLabel ?? this.dropLabel,
      dropLat: dropLat ?? this.dropLat,
      dropLng: dropLng ?? this.dropLng,
      departMinutes: departMinutes ?? this.departMinutes,
      flexMinutes: flexMinutes ?? this.flexMinutes,
      days: days ?? this.days.map((e0) => e0).toList(),
      oneTimeDate: oneTimeDate is _isc.UndefinedSentinel
          ? this.oneTimeDate
          : oneTimeDate,
      distanceKm: distanceKm ?? this.distanceKm,
      active: active ?? this.active,
    );
  }
}
