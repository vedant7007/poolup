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

/// A seat request on a scheduled (one-time) trip. The requester and the
/// owner hold plans with opposite roles on the same date.
/// status: pending | accepted | declined | cancelled
abstract class TripRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TripRequest._({
    this.id,
    required this.requesterId,
    required this.requesterPlanId,
    required this.ownerId,
    required this.ownerPlanId,
    required this.status,
    required this.createdAt,
    this.requesterName,
    this.ownerName,
  });

  factory TripRequest({
    int? id,
    required int requesterId,
    required int requesterPlanId,
    required int ownerId,
    required int ownerPlanId,
    required String status,
    required DateTime createdAt,
    String? requesterName,
    String? ownerName,
  }) = _TripRequestImpl;

  factory TripRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripRequest(
      id: jsonSerialization['id'] as int?,
      requesterId: jsonSerialization['requesterId'] as int,
      requesterPlanId: jsonSerialization['requesterPlanId'] as int,
      ownerId: jsonSerialization['ownerId'] as int,
      ownerPlanId: jsonSerialization['ownerPlanId'] as int,
      status: jsonSerialization['status'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      requesterName: jsonSerialization['requesterName'] as String?,
      ownerName: jsonSerialization['ownerName'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int requesterId;

  int requesterPlanId;

  int ownerId;

  int ownerPlanId;

  String status;

  DateTime createdAt;

  String? requesterName;

  String? ownerName;

  /// Returns a shallow copy of this [TripRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TripRequest copyWith({
    int? id,
    int? requesterId,
    int? requesterPlanId,
    int? ownerId,
    int? ownerPlanId,
    String? status,
    DateTime? createdAt,
    String? requesterName,
    String? ownerName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripRequest',
      if (id != null) 'id': id,
      'requesterId': requesterId,
      'requesterPlanId': requesterPlanId,
      'ownerId': ownerId,
      'ownerPlanId': ownerPlanId,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (requesterName != null) 'requesterName': requesterName,
      if (ownerName != null) 'ownerName': ownerName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TripRequest',
      if (id != null) 'id': id,
      'requesterId': requesterId,
      'requesterPlanId': requesterPlanId,
      'ownerId': ownerId,
      'ownerPlanId': ownerPlanId,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (requesterName != null) 'requesterName': requesterName,
      if (ownerName != null) 'ownerName': ownerName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripRequestImpl extends TripRequest {
  _TripRequestImpl({
    int? id,
    required int requesterId,
    required int requesterPlanId,
    required int ownerId,
    required int ownerPlanId,
    required String status,
    required DateTime createdAt,
    String? requesterName,
    String? ownerName,
  }) : super._(
         id: id,
         requesterId: requesterId,
         requesterPlanId: requesterPlanId,
         ownerId: ownerId,
         ownerPlanId: ownerPlanId,
         status: status,
         createdAt: createdAt,
         requesterName: requesterName,
         ownerName: ownerName,
       );

  /// Returns a shallow copy of this [TripRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TripRequest copyWith({
    Object? id = _Undefined,
    int? requesterId,
    int? requesterPlanId,
    int? ownerId,
    int? ownerPlanId,
    String? status,
    DateTime? createdAt,
    Object? requesterName = _Undefined,
    Object? ownerName = _Undefined,
  }) {
    return TripRequest(
      id: id is int? ? id : this.id,
      requesterId: requesterId ?? this.requesterId,
      requesterPlanId: requesterPlanId ?? this.requesterPlanId,
      ownerId: ownerId ?? this.ownerId,
      ownerPlanId: ownerPlanId ?? this.ownerPlanId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      requesterName: requesterName is String?
          ? requesterName
          : this.requesterName,
      ownerName: ownerName is String? ? ownerName : this.ownerName,
    );
  }
}
