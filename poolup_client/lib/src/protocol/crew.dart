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

abstract class Crew
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Crew._({
    this.id,
    required this.name,
    required this.driverId,
    required this.planId,
    required this.memberIds,
    int? streak,
    int? bestStreak,
    this.lastCompletedDate,
    bool? active,
  }) : streak = streak ?? 0,
       bestStreak = bestStreak ?? 0,
       active = active ?? true;

  factory Crew({
    int? id,
    required String name,
    required int driverId,
    required int planId,
    required List<int> memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate,
    bool? active,
  }) = _CrewImpl;

  factory Crew.fromJson(Map<String, dynamic> jsonSerialization) {
    return Crew(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      driverId: jsonSerialization['driverId'] as int,
      planId: jsonSerialization['planId'] as int,
      memberIds: _ipk7q09a.Protocol().deserialize<List<int>>(
        jsonSerialization['memberIds'],
      ),
      streak: jsonSerialization['streak'] as int?,
      bestStreak: jsonSerialization['bestStreak'] as int?,
      lastCompletedDate: jsonSerialization['lastCompletedDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastCompletedDate'],
            ),
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  int driverId;

  int planId;

  List<int> memberIds;

  int streak;

  int bestStreak;

  DateTime? lastCompletedDate;

  bool active;

  /// Returns a shallow copy of this [Crew]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Crew copyWith({
    int? id,
    String? name,
    int? driverId,
    int? planId,
    List<int>? memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate = const _isc.$UndefinedDateTime(),
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Crew',
      if (id != null) 'id': id,
      'name': name,
      'driverId': driverId,
      'planId': planId,
      'memberIds': memberIds.toJson(),
      'streak': streak,
      'bestStreak': bestStreak,
      if (lastCompletedDate != null)
        'lastCompletedDate': lastCompletedDate?.toJson(),
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Crew',
      if (id != null) 'id': id,
      'name': name,
      'driverId': driverId,
      'planId': planId,
      'memberIds': memberIds.toJson(),
      'streak': streak,
      'bestStreak': bestStreak,
      if (lastCompletedDate != null)
        'lastCompletedDate': lastCompletedDate?.toJson(),
      'active': active,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CrewImpl extends Crew {
  _CrewImpl({
    int? id,
    required String name,
    required int driverId,
    required int planId,
    required List<int> memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate,
    bool? active,
  }) : super._(
         id: id,
         name: name,
         driverId: driverId,
         planId: planId,
         memberIds: memberIds,
         streak: streak,
         bestStreak: bestStreak,
         lastCompletedDate: lastCompletedDate,
         active: active,
       );

  /// Returns a shallow copy of this [Crew]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Crew copyWith({
    Object? id = _Undefined,
    String? name,
    int? driverId,
    int? planId,
    List<int>? memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate = const _isc.$UndefinedDateTime(),
    bool? active,
  }) {
    return Crew(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      driverId: driverId ?? this.driverId,
      planId: planId ?? this.planId,
      memberIds: memberIds ?? this.memberIds.map((e0) => e0).toList(),
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastCompletedDate: lastCompletedDate is _isc.UndefinedSentinel
          ? this.lastCompletedDate
          : lastCompletedDate,
      active: active ?? this.active,
    );
  }
}
