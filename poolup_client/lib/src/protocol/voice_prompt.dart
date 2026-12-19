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

abstract class VoicePrompt
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VoicePrompt._({
    required this.language,
    required this.text,
    this.crewName,
    this.departTime,
    this.rideDate,
    required this.hasRide,
  });

  factory VoicePrompt({
    required String language,
    required String text,
    String? crewName,
    String? departTime,
    DateTime? rideDate,
    required bool hasRide,
  }) = _VoicePromptImpl;

  factory VoicePrompt.fromJson(Map<String, dynamic> jsonSerialization) {
    return VoicePrompt(
      language: jsonSerialization['language'] as String,
      text: jsonSerialization['text'] as String,
      crewName: jsonSerialization['crewName'] as String?,
      departTime: jsonSerialization['departTime'] as String?,
      rideDate: jsonSerialization['rideDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['rideDate']),
      hasRide: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasRide']),
    );
  }

  String language;

  String text;

  String? crewName;

  String? departTime;

  DateTime? rideDate;

  bool hasRide;

  /// Returns a shallow copy of this [VoicePrompt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VoicePrompt copyWith({
    String? language,
    String? text,
    String? crewName,
    String? departTime,
    DateTime? rideDate = const _isc.$UndefinedDateTime(),
    bool? hasRide,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VoicePrompt',
      'language': language,
      'text': text,
      if (crewName != null) 'crewName': crewName,
      if (departTime != null) 'departTime': departTime,
      if (rideDate != null) 'rideDate': rideDate?.toJson(),
      'hasRide': hasRide,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VoicePrompt',
      'language': language,
      'text': text,
      if (crewName != null) 'crewName': crewName,
      if (departTime != null) 'departTime': departTime,
      if (rideDate != null) 'rideDate': rideDate?.toJson(),
      'hasRide': hasRide,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VoicePromptImpl extends VoicePrompt {
  _VoicePromptImpl({
    required String language,
    required String text,
    String? crewName,
    String? departTime,
    DateTime? rideDate,
    required bool hasRide,
  }) : super._(
         language: language,
         text: text,
         crewName: crewName,
         departTime: departTime,
         rideDate: rideDate,
         hasRide: hasRide,
       );

  /// Returns a shallow copy of this [VoicePrompt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VoicePrompt copyWith({
    String? language,
    String? text,
    Object? crewName = _Undefined,
    Object? departTime = _Undefined,
    DateTime? rideDate = const _isc.$UndefinedDateTime(),
    bool? hasRide,
  }) {
    return VoicePrompt(
      language: language ?? this.language,
      text: text ?? this.text,
      crewName: crewName is String? ? crewName : this.crewName,
      departTime: departTime is String? ? departTime : this.departTime,
      rideDate: rideDate is _isc.UndefinedSentinel ? this.rideDate : rideDate,
      hasRide: hasRide ?? this.hasRide,
    );
  }
}
