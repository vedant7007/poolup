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

/// One turn of the PoolUp conversational assistant (app, WhatsApp, phone).
abstract class AssistantReply
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantReply._({
    required this.text,
    required this.language,
    this.action,
    this.actionArg,
    required this.sosRaised,
  });

  factory AssistantReply({
    required String text,
    required String language,
    String? action,
    String? actionArg,
    required bool sosRaised,
  }) = _AssistantReplyImpl;

  factory AssistantReply.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantReply(
      text: jsonSerialization['text'] as String,
      language: jsonSerialization['language'] as String,
      action: jsonSerialization['action'] as String?,
      actionArg: jsonSerialization['actionArg'] as String?,
      sosRaised: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['sosRaised'],
      ),
    );
  }

  /// What to say or show, in the user's language, short and spoken-style.
  String text;

  /// Language actually used: en, hi or te.
  String language;

  /// Optional app action: open_live, open_sos, open_ride, open_schedule,
  /// open_rewards, call, none.
  String? action;

  /// Argument for the action (route id, phone number...).
  String? actionArg;

  /// True when the assistant raised an SOS during this turn.
  bool sosRaised;

  /// Returns a shallow copy of this [AssistantReply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantReply copyWith({
    String? text,
    String? language,
    String? action,
    String? actionArg,
    bool? sosRaised,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantReply',
      'text': text,
      'language': language,
      if (action != null) 'action': action,
      if (actionArg != null) 'actionArg': actionArg,
      'sosRaised': sosRaised,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantReply',
      'text': text,
      'language': language,
      if (action != null) 'action': action,
      if (actionArg != null) 'actionArg': actionArg,
      'sosRaised': sosRaised,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantReplyImpl extends AssistantReply {
  _AssistantReplyImpl({
    required String text,
    required String language,
    String? action,
    String? actionArg,
    required bool sosRaised,
  }) : super._(
         text: text,
         language: language,
         action: action,
         actionArg: actionArg,
         sosRaised: sosRaised,
       );

  /// Returns a shallow copy of this [AssistantReply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantReply copyWith({
    String? text,
    String? language,
    Object? action = _Undefined,
    Object? actionArg = _Undefined,
    bool? sosRaised,
  }) {
    return AssistantReply(
      text: text ?? this.text,
      language: language ?? this.language,
      action: action is String? ? action : this.action,
      actionArg: actionArg is String? ? actionArg : this.actionArg,
      sosRaised: sosRaised ?? this.sosRaised,
    );
  }
}
