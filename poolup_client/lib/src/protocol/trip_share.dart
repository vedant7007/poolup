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

/// Read-only live trip link. Expires when the trip ends.
abstract class TripShare
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TripShare._({
    this.id,
    required this.token,
    required this.tripKey,
    required this.riderId,
    required this.createdAt,
    bool? active,
  }) : active = active ?? true;

  factory TripShare({
    int? id,
    required String token,
    required String tripKey,
    required int riderId,
    required DateTime createdAt,
    bool? active,
  }) = _TripShareImpl;

  factory TripShare.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripShare(
      id: jsonSerialization['id'] as int?,
      token: jsonSerialization['token'] as String,
      tripKey: jsonSerialization['tripKey'] as String,
      riderId: jsonSerialization['riderId'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String token;

  String tripKey;

  int riderId;

  DateTime createdAt;

  bool active;

  /// Returns a shallow copy of this [TripShare]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TripShare copyWith({
    int? id,
    String? token,
    String? tripKey,
    int? riderId,
    DateTime? createdAt,
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripShare',
      if (id != null) 'id': id,
      'token': token,
      'tripKey': tripKey,
      'riderId': riderId,
      'createdAt': createdAt.toJson(),
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TripShare',
      if (id != null) 'id': id,
      'token': token,
      'tripKey': tripKey,
      'riderId': riderId,
      'createdAt': createdAt.toJson(),
      'active': active,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripShareImpl extends TripShare {
  _TripShareImpl({
    int? id,
    required String token,
    required String tripKey,
    required int riderId,
    required DateTime createdAt,
    bool? active,
  }) : super._(
         id: id,
         token: token,
         tripKey: tripKey,
         riderId: riderId,
         createdAt: createdAt,
         active: active,
       );

  /// Returns a shallow copy of this [TripShare]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TripShare copyWith({
    Object? id = _Undefined,
    String? token,
    String? tripKey,
    int? riderId,
    DateTime? createdAt,
    bool? active,
  }) {
    return TripShare(
      id: id is int? ? id : this.id,
      token: token ?? this.token,
      tripKey: tripKey ?? this.tripKey,
      riderId: riderId ?? this.riderId,
      createdAt: createdAt ?? this.createdAt,
      active: active ?? this.active,
    );
  }
}
