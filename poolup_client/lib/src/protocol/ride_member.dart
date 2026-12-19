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
import 'member_status.dart' as _iolegqnm;

abstract class RideMember
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RideMember._({
    this.id,
    required this.rideId,
    required this.riderId,
    required this.status,
    this.checkedInAt,
    this.confirmedVia,
  });

  factory RideMember({
    int? id,
    required int rideId,
    required int riderId,
    required _iolegqnm.MemberStatus status,
    DateTime? checkedInAt,
    String? confirmedVia,
  }) = _RideMemberImpl;

  factory RideMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return RideMember(
      id: jsonSerialization['id'] as int?,
      rideId: jsonSerialization['rideId'] as int,
      riderId: jsonSerialization['riderId'] as int,
      status: _iolegqnm.MemberStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      checkedInAt: jsonSerialization['checkedInAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['checkedInAt'],
            ),
      confirmedVia: jsonSerialization['confirmedVia'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int rideId;

  int riderId;

  _iolegqnm.MemberStatus status;

  DateTime? checkedInAt;

  String? confirmedVia;

  /// Returns a shallow copy of this [RideMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RideMember copyWith({
    int? id,
    int? rideId,
    int? riderId,
    _iolegqnm.MemberStatus? status,
    DateTime? checkedInAt = const _isc.$UndefinedDateTime(),
    String? confirmedVia,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RideMember',
      if (id != null) 'id': id,
      'rideId': rideId,
      'riderId': riderId,
      'status': status.toJson(),
      if (checkedInAt != null) 'checkedInAt': checkedInAt?.toJson(),
      if (confirmedVia != null) 'confirmedVia': confirmedVia,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RideMember',
      if (id != null) 'id': id,
      'rideId': rideId,
      'riderId': riderId,
      'status': status.toJson(),
      if (checkedInAt != null) 'checkedInAt': checkedInAt?.toJson(),
      if (confirmedVia != null) 'confirmedVia': confirmedVia,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RideMemberImpl extends RideMember {
  _RideMemberImpl({
    int? id,
    required int rideId,
    required int riderId,
    required _iolegqnm.MemberStatus status,
    DateTime? checkedInAt,
    String? confirmedVia,
  }) : super._(
         id: id,
         rideId: rideId,
         riderId: riderId,
         status: status,
         checkedInAt: checkedInAt,
         confirmedVia: confirmedVia,
       );

  /// Returns a shallow copy of this [RideMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RideMember copyWith({
    Object? id = _Undefined,
    int? rideId,
    int? riderId,
    _iolegqnm.MemberStatus? status,
    DateTime? checkedInAt = const _isc.$UndefinedDateTime(),
    Object? confirmedVia = _Undefined,
  }) {
    return RideMember(
      id: id is int? ? id : this.id,
      rideId: rideId ?? this.rideId,
      riderId: riderId ?? this.riderId,
      status: status ?? this.status,
      checkedInAt: checkedInAt is _isc.UndefinedSentinel
          ? this.checkedInAt
          : checkedInAt,
      confirmedVia: confirmedVia is String? ? confirmedVia : this.confirmedVia,
    );
  }
}
