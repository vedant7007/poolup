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

abstract class Quest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Quest._({
    this.id,
    required this.code,
    required this.title,
    required this.target,
    required this.rewardPoints,
  });

  factory Quest({
    int? id,
    required String code,
    required String title,
    required int target,
    required int rewardPoints,
  }) = _QuestImpl;

  factory Quest.fromJson(Map<String, dynamic> jsonSerialization) {
    return Quest(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      title: jsonSerialization['title'] as String,
      target: jsonSerialization['target'] as int,
      rewardPoints: jsonSerialization['rewardPoints'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String code;

  String title;

  int target;

  int rewardPoints;

  /// Returns a shallow copy of this [Quest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Quest copyWith({
    int? id,
    String? code,
    String? title,
    int? target,
    int? rewardPoints,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Quest',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'target': target,
      'rewardPoints': rewardPoints,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Quest',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'target': target,
      'rewardPoints': rewardPoints,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _QuestImpl extends Quest {
  _QuestImpl({
    int? id,
    required String code,
    required String title,
    required int target,
    required int rewardPoints,
  }) : super._(
         id: id,
         code: code,
         title: title,
         target: target,
         rewardPoints: rewardPoints,
       );

  /// Returns a shallow copy of this [Quest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Quest copyWith({
    Object? id = _Undefined,
    String? code,
    String? title,
    int? target,
    int? rewardPoints,
  }) {
    return Quest(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      target: target ?? this.target,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }
}
