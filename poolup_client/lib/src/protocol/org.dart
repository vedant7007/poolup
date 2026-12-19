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

abstract class Org
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Org._({
    this.id,
    required this.name,
    required this.type,
    required this.emailDomain,
    required this.area,
  });

  factory Org({
    int? id,
    required String name,
    required String type,
    required String emailDomain,
    required String area,
  }) = _OrgImpl;

  factory Org.fromJson(Map<String, dynamic> jsonSerialization) {
    return Org(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      type: jsonSerialization['type'] as String,
      emailDomain: jsonSerialization['emailDomain'] as String,
      area: jsonSerialization['area'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String type;

  String emailDomain;

  String area;

  /// Returns a shallow copy of this [Org]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Org copyWith({
    int? id,
    String? name,
    String? type,
    String? emailDomain,
    String? area,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Org',
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'emailDomain': emailDomain,
      'area': area,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Org',
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'emailDomain': emailDomain,
      'area': area,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OrgImpl extends Org {
  _OrgImpl({
    int? id,
    required String name,
    required String type,
    required String emailDomain,
    required String area,
  }) : super._(
         id: id,
         name: name,
         type: type,
         emailDomain: emailDomain,
         area: area,
       );

  /// Returns a shallow copy of this [Org]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Org copyWith({
    Object? id = _Undefined,
    String? name,
    String? type,
    String? emailDomain,
    String? area,
  }) {
    return Org(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      emailDomain: emailDomain ?? this.emailDomain,
      area: area ?? this.area,
    );
  }
}
