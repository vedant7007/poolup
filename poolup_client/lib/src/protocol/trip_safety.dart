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

/// Live safety state of one trip (crew ride or live pool): last position,
/// speed monitoring and SOS flag. tripKey is "ride:<id>" or "live:<id>".
abstract class TripSafety
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TripSafety._({
    this.id,
    required this.tripKey,
    required this.driverId,
    this.lastLat,
    this.lastLng,
    double? lastSpeedKmh,
    this.lastAt,
    double? maxSpeedKmh,
    this.overspeedSince,
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) : lastSpeedKmh = lastSpeedKmh ?? 0.0,
       maxSpeedKmh = maxSpeedKmh ?? 0.0,
       overspeedActive = overspeedActive ?? false,
       overspeedEvents = overspeedEvents ?? 0,
       flagged = flagged ?? false,
       sosCount = sosCount ?? 0,
       ended = ended ?? false;

  factory TripSafety({
    int? id,
    required String tripKey,
    required int driverId,
    double? lastLat,
    double? lastLng,
    double? lastSpeedKmh,
    DateTime? lastAt,
    double? maxSpeedKmh,
    DateTime? overspeedSince,
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) = _TripSafetyImpl;

  factory TripSafety.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripSafety(
      id: jsonSerialization['id'] as int?,
      tripKey: jsonSerialization['tripKey'] as String,
      driverId: jsonSerialization['driverId'] as int,
      lastLat: (jsonSerialization['lastLat'] as num?)?.toDouble(),
      lastLng: (jsonSerialization['lastLng'] as num?)?.toDouble(),
      lastSpeedKmh: (jsonSerialization['lastSpeedKmh'] as num?)?.toDouble(),
      lastAt: jsonSerialization['lastAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['lastAt']),
      maxSpeedKmh: (jsonSerialization['maxSpeedKmh'] as num?)?.toDouble(),
      overspeedSince: jsonSerialization['overspeedSince'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['overspeedSince'],
            ),
      overspeedActive: jsonSerialization['overspeedActive'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['overspeedActive'],
            ),
      overspeedEvents: jsonSerialization['overspeedEvents'] as int?,
      flagged: jsonSerialization['flagged'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['flagged']),
      sosCount: jsonSerialization['sosCount'] as int?,
      ended: jsonSerialization['ended'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['ended']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String tripKey;

  int driverId;

  double? lastLat;

  double? lastLng;

  double lastSpeedKmh;

  DateTime? lastAt;

  double maxSpeedKmh;

  DateTime? overspeedSince;

  bool overspeedActive;

  int overspeedEvents;

  bool flagged;

  int sosCount;

  bool ended;

  /// Returns a shallow copy of this [TripSafety]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TripSafety copyWith({
    int? id,
    String? tripKey,
    int? driverId,
    double? lastLat,
    double? lastLng,
    double? lastSpeedKmh,
    DateTime? lastAt = const _isc.$UndefinedDateTime(),
    double? maxSpeedKmh,
    DateTime? overspeedSince = const _isc.$UndefinedDateTime(),
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripSafety',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'driverId': driverId,
      if (lastLat != null) 'lastLat': lastLat,
      if (lastLng != null) 'lastLng': lastLng,
      'lastSpeedKmh': lastSpeedKmh,
      if (lastAt != null) 'lastAt': lastAt?.toJson(),
      'maxSpeedKmh': maxSpeedKmh,
      if (overspeedSince != null) 'overspeedSince': overspeedSince?.toJson(),
      'overspeedActive': overspeedActive,
      'overspeedEvents': overspeedEvents,
      'flagged': flagged,
      'sosCount': sosCount,
      'ended': ended,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TripSafety',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'driverId': driverId,
      if (lastLat != null) 'lastLat': lastLat,
      if (lastLng != null) 'lastLng': lastLng,
      'lastSpeedKmh': lastSpeedKmh,
      if (lastAt != null) 'lastAt': lastAt?.toJson(),
      'maxSpeedKmh': maxSpeedKmh,
      if (overspeedSince != null) 'overspeedSince': overspeedSince?.toJson(),
      'overspeedActive': overspeedActive,
      'overspeedEvents': overspeedEvents,
      'flagged': flagged,
      'sosCount': sosCount,
      'ended': ended,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripSafetyImpl extends TripSafety {
  _TripSafetyImpl({
    int? id,
    required String tripKey,
    required int driverId,
    double? lastLat,
    double? lastLng,
    double? lastSpeedKmh,
    DateTime? lastAt,
    double? maxSpeedKmh,
    DateTime? overspeedSince,
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) : super._(
         id: id,
         tripKey: tripKey,
         driverId: driverId,
         lastLat: lastLat,
         lastLng: lastLng,
         lastSpeedKmh: lastSpeedKmh,
         lastAt: lastAt,
         maxSpeedKmh: maxSpeedKmh,
         overspeedSince: overspeedSince,
         overspeedActive: overspeedActive,
         overspeedEvents: overspeedEvents,
         flagged: flagged,
         sosCount: sosCount,
         ended: ended,
       );

  /// Returns a shallow copy of this [TripSafety]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TripSafety copyWith({
    Object? id = _Undefined,
    String? tripKey,
    int? driverId,
    Object? lastLat = _Undefined,
    Object? lastLng = _Undefined,
    double? lastSpeedKmh,
    DateTime? lastAt = const _isc.$UndefinedDateTime(),
    double? maxSpeedKmh,
    DateTime? overspeedSince = const _isc.$UndefinedDateTime(),
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) {
    return TripSafety(
      id: id is int? ? id : this.id,
      tripKey: tripKey ?? this.tripKey,
      driverId: driverId ?? this.driverId,
      lastLat: lastLat is double? ? lastLat : this.lastLat,
      lastLng: lastLng is double? ? lastLng : this.lastLng,
      lastSpeedKmh: lastSpeedKmh ?? this.lastSpeedKmh,
      lastAt: lastAt is _isc.UndefinedSentinel ? this.lastAt : lastAt,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      overspeedSince: overspeedSince is _isc.UndefinedSentinel
          ? this.overspeedSince
          : overspeedSince,
      overspeedActive: overspeedActive ?? this.overspeedActive,
      overspeedEvents: overspeedEvents ?? this.overspeedEvents,
      flagged: flagged ?? this.flagged,
      sosCount: sosCount ?? this.sosCount,
      ended: ended ?? this.ended,
    );
  }
}
