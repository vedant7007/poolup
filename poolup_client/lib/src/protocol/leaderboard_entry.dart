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

abstract class LeaderboardEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LeaderboardEntry._({
    required this.id,
    required this.rank,
    required this.name,
    required this.subtitle,
    required this.value,
    required this.isMe,
  });

  factory LeaderboardEntry({
    required int id,
    required int rank,
    required String name,
    required String subtitle,
    required int value,
    required bool isMe,
  }) = _LeaderboardEntryImpl;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LeaderboardEntry(
      id: jsonSerialization['id'] as int,
      rank: jsonSerialization['rank'] as int,
      name: jsonSerialization['name'] as String,
      subtitle: jsonSerialization['subtitle'] as String,
      value: jsonSerialization['value'] as int,
      isMe: _isc.BoolJsonExtension.fromJson(jsonSerialization['isMe']),
    );
  }

  int rank;

  int id;

  String name;

  String subtitle;

  int value;

  bool isMe;

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LeaderboardEntry copyWith({
    int? id,
    int? rank,
    String? name,
    String? subtitle,
    int? value,
    bool? isMe,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LeaderboardEntry',
      'id': id,
      'rank': rank,
      'name': name,
      'subtitle': subtitle,
      'value': value,
      'isMe': isMe,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LeaderboardEntry',
      'id': id,
      'rank': rank,
      'name': name,
      'subtitle': subtitle,
      'value': value,
      'isMe': isMe,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LeaderboardEntryImpl extends LeaderboardEntry {
  _LeaderboardEntryImpl({
    required int id,
    required int rank,
    required String name,
    required String subtitle,
    required int value,
    required bool isMe,
  }) : super._(
         id: id,
         rank: rank,
         name: name,
         subtitle: subtitle,
         value: value,
         isMe: isMe,
       );

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LeaderboardEntry copyWith({
    int? id,
    int? rank,
    String? name,
    String? subtitle,
    int? value,
    bool? isMe,
  }) {
    return LeaderboardEntry(
      id: id ?? this.id,
      rank: rank ?? this.rank,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      value: value ?? this.value,
      isMe: isMe ?? this.isMe,
    );
  }
}
