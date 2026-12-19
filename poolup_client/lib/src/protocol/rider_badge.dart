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

abstract class RiderBadge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RiderBadge._({
    this.id,
    required this.riderId,
    required this.badgeCode,
    required this.earnedAt,
  });

  factory RiderBadge({
    int? id,
    required int riderId,
    required String badgeCode,
    required DateTime earnedAt,
  }) = _RiderBadgeImpl;

  factory RiderBadge.fromJson(Map<String, dynamic> jsonSerialization) {
    return RiderBadge(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      badgeCode: jsonSerialization['badgeCode'] as String,
      earnedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['earnedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int riderId;

  String badgeCode;

  DateTime earnedAt;

  /// Returns a shallow copy of this [RiderBadge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RiderBadge copyWith({
    int? id,
    int? riderId,
    String? badgeCode,
    DateTime? earnedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RiderBadge',
      if (id != null) 'id': id,
      'riderId': riderId,
      'badgeCode': badgeCode,
      'earnedAt': earnedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RiderBadge',
      if (id != null) 'id': id,
      'riderId': riderId,
      'badgeCode': badgeCode,
      'earnedAt': earnedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RiderBadgeImpl extends RiderBadge {
  _RiderBadgeImpl({
    int? id,
    required int riderId,
    required String badgeCode,
    required DateTime earnedAt,
  }) : super._(
         id: id,
         riderId: riderId,
         badgeCode: badgeCode,
         earnedAt: earnedAt,
       );

  /// Returns a shallow copy of this [RiderBadge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RiderBadge copyWith({
    Object? id = _Undefined,
    int? riderId,
    String? badgeCode,
    DateTime? earnedAt,
  }) {
    return RiderBadge(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      badgeCode: badgeCode ?? this.badgeCode,
      earnedAt: earnedAt ?? this.earnedAt,
    );
  }
}
