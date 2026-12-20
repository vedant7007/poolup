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

/// Conversation memory for the assistant, per rider and channel.
abstract class AssistantMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantMessage._({
    this.id,
    required this.riderId,
    required this.channel,
    required this.role,
    required this.text,
    required this.createdAt,
  });

  factory AssistantMessage({
    int? id,
    required int riderId,
    required String channel,
    required String role,
    required String text,
    required DateTime createdAt,
  }) = _AssistantMessageImpl;

  factory AssistantMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantMessage(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      channel: jsonSerialization['channel'] as String,
      role: jsonSerialization['role'] as String,
      text: jsonSerialization['text'] as String,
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

  /// app, whatsapp or phone.
  String channel;

  /// user or assistant.
  String role;

  String text;

  DateTime createdAt;

  /// Returns a shallow copy of this [AssistantMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantMessage copyWith({
    int? id,
    int? riderId,
    String? channel,
    String? role,
    String? text,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantMessage',
      if (id != null) 'id': id,
      'riderId': riderId,
      'channel': channel,
      'role': role,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantMessage',
      if (id != null) 'id': id,
      'riderId': riderId,
      'channel': channel,
      'role': role,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantMessageImpl extends AssistantMessage {
  _AssistantMessageImpl({
    int? id,
    required int riderId,
    required String channel,
    required String role,
    required String text,
    required DateTime createdAt,
  }) : super._(
         id: id,
         riderId: riderId,
         channel: channel,
         role: role,
         text: text,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AssistantMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantMessage copyWith({
    Object? id = _Undefined,
    int? riderId,
    String? channel,
    String? role,
    String? text,
    DateTime? createdAt,
  }) {
    return AssistantMessage(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      channel: channel ?? this.channel,
      role: role ?? this.role,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
