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
import 'package:poolup_client/src/protocol/protocol.dart' as _ipk7q09a;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Invite screen data. Rewards are PoolPoints, never cash.
abstract class InviteInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InviteInfo._({
    required this.code,
    required this.shareText,
    required this.joined,
    required this.goal,
    required this.pointsEach,
    required this.firstRideFuelShareFree,
    required this.joinedNames,
  });

  factory InviteInfo({
    required String code,
    required String shareText,
    required int joined,
    required int goal,
    required int pointsEach,
    required bool firstRideFuelShareFree,
    required List<String> joinedNames,
  }) = _InviteInfoImpl;

  factory InviteInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return InviteInfo(
      code: jsonSerialization['code'] as String,
      shareText: jsonSerialization['shareText'] as String,
      joined: jsonSerialization['joined'] as int,
      goal: jsonSerialization['goal'] as int,
      pointsEach: jsonSerialization['pointsEach'] as int,
      firstRideFuelShareFree: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['firstRideFuelShareFree'],
      ),
      joinedNames: _ipk7q09a.Protocol().deserialize<List<String>>(
        jsonSerialization['joinedNames'],
      ),
    );
  }

  String code;

  String shareText;

  int joined;

  int goal;

  int pointsEach;

  bool firstRideFuelShareFree;

  List<String> joinedNames;

  /// Returns a shallow copy of this [InviteInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InviteInfo copyWith({
    String? code,
    String? shareText,
    int? joined,
    int? goal,
    int? pointsEach,
    bool? firstRideFuelShareFree,
    List<String>? joinedNames,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InviteInfo',
      'code': code,
      'shareText': shareText,
      'joined': joined,
      'goal': goal,
      'pointsEach': pointsEach,
      'firstRideFuelShareFree': firstRideFuelShareFree,
      'joinedNames': joinedNames.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InviteInfo',
      'code': code,
      'shareText': shareText,
      'joined': joined,
      'goal': goal,
      'pointsEach': pointsEach,
      'firstRideFuelShareFree': firstRideFuelShareFree,
      'joinedNames': joinedNames.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _InviteInfoImpl extends InviteInfo {
  _InviteInfoImpl({
    required String code,
    required String shareText,
    required int joined,
    required int goal,
    required int pointsEach,
    required bool firstRideFuelShareFree,
    required List<String> joinedNames,
  }) : super._(
         code: code,
         shareText: shareText,
         joined: joined,
         goal: goal,
         pointsEach: pointsEach,
         firstRideFuelShareFree: firstRideFuelShareFree,
         joinedNames: joinedNames,
       );

  /// Returns a shallow copy of this [InviteInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InviteInfo copyWith({
    String? code,
    String? shareText,
    int? joined,
    int? goal,
    int? pointsEach,
    bool? firstRideFuelShareFree,
    List<String>? joinedNames,
  }) {
    return InviteInfo(
      code: code ?? this.code,
      shareText: shareText ?? this.shareText,
      joined: joined ?? this.joined,
      goal: goal ?? this.goal,
      pointsEach: pointsEach ?? this.pointsEach,
      firstRideFuelShareFree:
          firstRideFuelShareFree ?? this.firstRideFuelShareFree,
      joinedNames: joinedNames ?? this.joinedNames.map((e0) => e0).toList(),
    );
  }
}
