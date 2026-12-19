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

abstract class Nudge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Nudge._({
    required this.type,
    required this.title,
    required this.body,
    this.action,
  });

  factory Nudge({
    required String type,
    required String title,
    required String body,
    String? action,
  }) = _NudgeImpl;

  factory Nudge.fromJson(Map<String, dynamic> jsonSerialization) {
    return Nudge(
      type: jsonSerialization['type'] as String,
      title: jsonSerialization['title'] as String,
      body: jsonSerialization['body'] as String,
      action: jsonSerialization['action'] as String?,
    );
  }

  String type;

  String title;

  String body;

  String? action;

  /// Returns a shallow copy of this [Nudge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Nudge copyWith({
    String? type,
    String? title,
    String? body,
    String? action,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Nudge',
      'type': type,
      'title': title,
      'body': body,
      if (action != null) 'action': action,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Nudge',
      'type': type,
      'title': title,
      'body': body,
      if (action != null) 'action': action,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NudgeImpl extends Nudge {
  _NudgeImpl({
    required String type,
    required String title,
    required String body,
    String? action,
  }) : super._(
         type: type,
         title: title,
         body: body,
         action: action,
       );

  /// Returns a shallow copy of this [Nudge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Nudge copyWith({
    String? type,
    String? title,
    String? body,
    Object? action = _Undefined,
  }) {
    return Nudge(
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      action: action is String? ? action : this.action,
    );
  }
}
