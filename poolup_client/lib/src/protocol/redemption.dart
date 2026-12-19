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

abstract class Redemption
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Redemption._({
    this.id,
    required this.riderId,
    required this.rewardId,
    required this.code,
    required this.createdAt,
  });

  factory Redemption({
    int? id,
    required int riderId,
    required int rewardId,
    required String code,
    required DateTime createdAt,
  }) = _RedemptionImpl;

  factory Redemption.fromJson(Map<String, dynamic> jsonSerialization) {
    return Redemption(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      rewardId: jsonSerialization['rewardId'] as int,
      code: jsonSerialization['code'] as String,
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

  int rewardId;

  String code;

  DateTime createdAt;

  /// Returns a shallow copy of this [Redemption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Redemption copyWith({
    int? id,
    int? riderId,
    int? rewardId,
    String? code,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Redemption',
      if (id != null) 'id': id,
      'riderId': riderId,
      'rewardId': rewardId,
      'code': code,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Redemption',
      if (id != null) 'id': id,
      'riderId': riderId,
      'rewardId': rewardId,
      'code': code,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RedemptionImpl extends Redemption {
  _RedemptionImpl({
    int? id,
    required int riderId,
    required int rewardId,
    required String code,
    required DateTime createdAt,
  }) : super._(
         id: id,
         riderId: riderId,
         rewardId: rewardId,
         code: code,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Redemption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Redemption copyWith({
    Object? id = _Undefined,
    int? riderId,
    int? rewardId,
    String? code,
    DateTime? createdAt,
  }) {
    return Redemption(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      rewardId: rewardId ?? this.rewardId,
      code: code ?? this.code,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
