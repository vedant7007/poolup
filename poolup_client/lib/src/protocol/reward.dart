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

abstract class Reward
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Reward._({
    this.id,
    required this.title,
    required this.partner,
    required this.cost,
    required this.icon,
    required this.stock,
  });

  factory Reward({
    int? id,
    required String title,
    required String partner,
    required int cost,
    required String icon,
    required int stock,
  }) = _RewardImpl;

  factory Reward.fromJson(Map<String, dynamic> jsonSerialization) {
    return Reward(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      partner: jsonSerialization['partner'] as String,
      cost: jsonSerialization['cost'] as int,
      icon: jsonSerialization['icon'] as String,
      stock: jsonSerialization['stock'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String partner;

  int cost;

  String icon;

  int stock;

  /// Returns a shallow copy of this [Reward]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Reward copyWith({
    int? id,
    String? title,
    String? partner,
    int? cost,
    String? icon,
    int? stock,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Reward',
      if (id != null) 'id': id,
      'title': title,
      'partner': partner,
      'cost': cost,
      'icon': icon,
      'stock': stock,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Reward',
      if (id != null) 'id': id,
      'title': title,
      'partner': partner,
      'cost': cost,
      'icon': icon,
      'stock': stock,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardImpl extends Reward {
  _RewardImpl({
    int? id,
    required String title,
    required String partner,
    required int cost,
    required String icon,
    required int stock,
  }) : super._(
         id: id,
         title: title,
         partner: partner,
         cost: cost,
         icon: icon,
         stock: stock,
       );

  /// Returns a shallow copy of this [Reward]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Reward copyWith({
    Object? id = _Undefined,
    String? title,
    String? partner,
    int? cost,
    String? icon,
    int? stock,
  }) {
    return Reward(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      partner: partner ?? this.partner,
      cost: cost ?? this.cost,
      icon: icon ?? this.icon,
      stock: stock ?? this.stock,
    );
  }
}
