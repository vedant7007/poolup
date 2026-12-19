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

/// Up to 3 people a rider wants alerted in an SOS.
abstract class EmergencyContact
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EmergencyContact._({
    this.id,
    required this.riderId,
    required this.name,
    required this.phone,
    this.relation,
  });

  factory EmergencyContact({
    int? id,
    required int riderId,
    required String name,
    required String phone,
    String? relation,
  }) = _EmergencyContactImpl;

  factory EmergencyContact.fromJson(Map<String, dynamic> jsonSerialization) {
    return EmergencyContact(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      name: jsonSerialization['name'] as String,
      phone: jsonSerialization['phone'] as String,
      relation: jsonSerialization['relation'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int riderId;

  String name;

  String phone;

  String? relation;

  /// Returns a shallow copy of this [EmergencyContact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EmergencyContact copyWith({
    int? id,
    int? riderId,
    String? name,
    String? phone,
    String? relation,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EmergencyContact',
      if (id != null) 'id': id,
      'riderId': riderId,
      'name': name,
      'phone': phone,
      if (relation != null) 'relation': relation,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EmergencyContact',
      if (id != null) 'id': id,
      'riderId': riderId,
      'name': name,
      'phone': phone,
      if (relation != null) 'relation': relation,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EmergencyContactImpl extends EmergencyContact {
  _EmergencyContactImpl({
    int? id,
    required int riderId,
    required String name,
    required String phone,
    String? relation,
  }) : super._(
         id: id,
         riderId: riderId,
         name: name,
         phone: phone,
         relation: relation,
       );

  /// Returns a shallow copy of this [EmergencyContact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EmergencyContact copyWith({
    Object? id = _Undefined,
    int? riderId,
    String? name,
    String? phone,
    Object? relation = _Undefined,
  }) {
    return EmergencyContact(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation is String? ? relation : this.relation,
    );
  }
}
