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

abstract class PointsEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PointsEntry._({
    this.id,
    required this.riderId,
    required this.delta,
    required this.reason,
    required this.createdAt,
  });

  factory PointsEntry({
    int? id,
    required int riderId,
    required int delta,
    required String reason,
    required DateTime createdAt,
  }) = _PointsEntryImpl;

  factory PointsEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return PointsEntry(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      delta: jsonSerialization['delta'] as int,
      reason: jsonSerialization['reason'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int riderId;

  int delta;

  String reason;

  DateTime createdAt;

  /// Returns a shallow copy of this [PointsEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PointsEntry copyWith({
    int? id,
    int? riderId,
    int? delta,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PointsEntry',
      if (id != null) 'id': id,
      'riderId': riderId,
      'delta': delta,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PointsEntry',
      if (id != null) 'id': id,
      'riderId': riderId,
      'delta': delta,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PointsEntryImpl extends PointsEntry {
  _PointsEntryImpl({
    int? id,
    required int riderId,
    required int delta,
    required String reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         riderId: riderId,
         delta: delta,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PointsEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PointsEntry copyWith({
    Object? id = _Undefined,
    int? riderId,
    int? delta,
    String? reason,
    DateTime? createdAt,
  }) {
    return PointsEntry(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
