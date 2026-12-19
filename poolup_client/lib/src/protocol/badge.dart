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

abstract class Badge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Badge._({
    this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory Badge({
    int? id,
    required String code,
    required String title,
    required String description,
    required String icon,
  }) = _BadgeImpl;

  factory Badge.fromJson(Map<String, dynamic> jsonSerialization) {
    return Badge(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      icon: jsonSerialization['icon'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String code;

  String title;

  String description;

  String icon;

  /// Returns a shallow copy of this [Badge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Badge copyWith({
    int? id,
    String? code,
    String? title,
    String? description,
    String? icon,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Badge',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'description': description,
      'icon': icon,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Badge',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'description': description,
      'icon': icon,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BadgeImpl extends Badge {
  _BadgeImpl({
    int? id,
    required String code,
    required String title,
    required String description,
    required String icon,
  }) : super._(
         id: id,
         code: code,
         title: title,
         description: description,
         icon: icon,
       );

  /// Returns a shallow copy of this [Badge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Badge copyWith({
    Object? id = _Undefined,
    String? code,
    String? title,
    String? description,
    String? icon,
  }) {
    return Badge(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
    );
  }
}
