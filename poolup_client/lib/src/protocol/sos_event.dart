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

/// One SOS press on a live trip. tripKey is "ride:<id>" or "live:<id>".
abstract class SosEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SosEvent._({
    this.id,
    required this.tripKey,
    required this.riderId,
    required this.lat,
    required this.lng,
    required this.createdAt,
    bool? resolved,
  }) : resolved = resolved ?? false;

  factory SosEvent({
    int? id,
    required String tripKey,
    required int riderId,
    required double lat,
    required double lng,
    required DateTime createdAt,
    bool? resolved,
  }) = _SosEventImpl;

  factory SosEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return SosEvent(
      id: jsonSerialization['id'] as int?,
      tripKey: jsonSerialization['tripKey'] as String,
      riderId: jsonSerialization['riderId'] as int,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      resolved: jsonSerialization['resolved'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['resolved']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String tripKey;

  int riderId;

  double lat;

  double lng;

  DateTime createdAt;

  bool resolved;

  /// Returns a shallow copy of this [SosEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SosEvent copyWith({
    int? id,
    String? tripKey,
    int? riderId,
    double? lat,
    double? lng,
    DateTime? createdAt,
    bool? resolved,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SosEvent',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'riderId': riderId,
      'lat': lat,
      'lng': lng,
      'createdAt': createdAt.toJson(),
      'resolved': resolved,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SosEvent',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'riderId': riderId,
      'lat': lat,
      'lng': lng,
      'createdAt': createdAt.toJson(),
      'resolved': resolved,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SosEventImpl extends SosEvent {
  _SosEventImpl({
    int? id,
    required String tripKey,
    required int riderId,
    required double lat,
    required double lng,
    required DateTime createdAt,
    bool? resolved,
  }) : super._(
         id: id,
         tripKey: tripKey,
         riderId: riderId,
         lat: lat,
         lng: lng,
         createdAt: createdAt,
         resolved: resolved,
       );

  /// Returns a shallow copy of this [SosEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SosEvent copyWith({
    Object? id = _Undefined,
    String? tripKey,
    int? riderId,
    double? lat,
    double? lng,
    DateTime? createdAt,
    bool? resolved,
  }) {
    return SosEvent(
      id: id is int? ? id : this.id,
      tripKey: tripKey ?? this.tripKey,
      riderId: riderId ?? this.riderId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      createdAt: createdAt ?? this.createdAt,
      resolved: resolved ?? this.resolved,
    );
  }
}
