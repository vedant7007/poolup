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
import 'dispute_status.dart' as _ix28q5s0;

abstract class Dispute
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Dispute._({
    this.id,
    required this.splitId,
    required this.raisedById,
    required this.reason,
    this.note,
    required this.status,
    this.resolution,
    required this.createdAt,
  });

  factory Dispute({
    int? id,
    required int splitId,
    required int raisedById,
    required String reason,
    String? note,
    required _ix28q5s0.DisputeStatus status,
    String? resolution,
    required DateTime createdAt,
  }) = _DisputeImpl;

  factory Dispute.fromJson(Map<String, dynamic> jsonSerialization) {
    return Dispute(
      id: jsonSerialization['id'] as int?,
      splitId: jsonSerialization['splitId'] as int,
      raisedById: jsonSerialization['raisedById'] as int,
      reason: jsonSerialization['reason'] as String,
      note: jsonSerialization['note'] as String?,
      status: _ix28q5s0.DisputeStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      resolution: jsonSerialization['resolution'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int splitId;

  int raisedById;

  String reason;

  String? note;

  _ix28q5s0.DisputeStatus status;

  String? resolution;

  DateTime createdAt;

  /// Returns a shallow copy of this [Dispute]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Dispute copyWith({
    int? id,
    int? splitId,
    int? raisedById,
    String? reason,
    String? note,
    _ix28q5s0.DisputeStatus? status,
    String? resolution,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Dispute',
      if (id != null) 'id': id,
      'splitId': splitId,
      'raisedById': raisedById,
      'reason': reason,
      if (note != null) 'note': note,
      'status': status.toJson(),
      if (resolution != null) 'resolution': resolution,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Dispute',
      if (id != null) 'id': id,
      'splitId': splitId,
      'raisedById': raisedById,
      'reason': reason,
      if (note != null) 'note': note,
      'status': status.toJson(),
      if (resolution != null) 'resolution': resolution,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DisputeImpl extends Dispute {
  _DisputeImpl({
    int? id,
    required int splitId,
    required int raisedById,
    required String reason,
    String? note,
    required _ix28q5s0.DisputeStatus status,
    String? resolution,
    required DateTime createdAt,
  }) : super._(
         id: id,
         splitId: splitId,
         raisedById: raisedById,
         reason: reason,
         note: note,
         status: status,
         resolution: resolution,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Dispute]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Dispute copyWith({
    Object? id = _Undefined,
    int? splitId,
    int? raisedById,
    String? reason,
    Object? note = _Undefined,
    _ix28q5s0.DisputeStatus? status,
    Object? resolution = _Undefined,
    DateTime? createdAt,
  }) {
    return Dispute(
      id: id is int? ? id : this.id,
      splitId: splitId ?? this.splitId,
      raisedById: raisedById ?? this.raisedById,
      reason: reason ?? this.reason,
      note: note is String? ? note : this.note,
      status: status ?? this.status,
      resolution: resolution is String? ? resolution : this.resolution,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
