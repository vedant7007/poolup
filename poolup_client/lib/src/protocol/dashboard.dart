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
import 'crew.dart' as _i3jf2iu1;
import 'member_status.dart' as _iolegqnm;
import 'nudge.dart' as _ii805qkz;
import 'quest_progress.dart' as _ipwrhial;
import 'ride.dart' as _igk99k6l;
import 'rider.dart' as _ip9hsy4o;

abstract class Dashboard
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Dashboard._({
    required this.rider,
    required this.tier,
    required this.nextTierAt,
    this.crew,
    this.todayRide,
    this.myMemberStatus,
    required this.nudges,
    required this.weekQuests,
  });

  factory Dashboard({
    required _ip9hsy4o.Rider rider,
    required String tier,
    required int nextTierAt,
    _i3jf2iu1.Crew? crew,
    _igk99k6l.Ride? todayRide,
    _iolegqnm.MemberStatus? myMemberStatus,
    required List<_ii805qkz.Nudge> nudges,
    required List<_ipwrhial.QuestProgress> weekQuests,
  }) = _DashboardImpl;

  factory Dashboard.fromJson(Map<String, dynamic> jsonSerialization) {
    return Dashboard(
      rider: _ipk7q09a.Protocol().deserialize<_ip9hsy4o.Rider>(
        jsonSerialization['rider'],
      ),
      tier: jsonSerialization['tier'] as String,
      nextTierAt: jsonSerialization['nextTierAt'] as int,
      crew: jsonSerialization['crew'] == null
          ? null
          : _ipk7q09a.Protocol().deserialize<_i3jf2iu1.Crew>(
              jsonSerialization['crew'],
            ),
      todayRide: jsonSerialization['todayRide'] == null
          ? null
          : _ipk7q09a.Protocol().deserialize<_igk99k6l.Ride>(
              jsonSerialization['todayRide'],
            ),
      myMemberStatus: jsonSerialization['myMemberStatus'] == null
          ? null
          : _iolegqnm.MemberStatus.fromJson(
              (jsonSerialization['myMemberStatus'] as String),
            ),
      nudges: _ipk7q09a.Protocol().deserialize<List<_ii805qkz.Nudge>>(
        jsonSerialization['nudges'],
      ),
      weekQuests: _ipk7q09a.Protocol()
          .deserialize<List<_ipwrhial.QuestProgress>>(
            jsonSerialization['weekQuests'],
          ),
    );
  }

  _ip9hsy4o.Rider rider;

  String tier;

  int nextTierAt;

  _i3jf2iu1.Crew? crew;

  _igk99k6l.Ride? todayRide;

  _iolegqnm.MemberStatus? myMemberStatus;

  List<_ii805qkz.Nudge> nudges;

  List<_ipwrhial.QuestProgress> weekQuests;

  /// Returns a shallow copy of this [Dashboard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Dashboard copyWith({
    _ip9hsy4o.Rider? rider,
    String? tier,
    int? nextTierAt,
    _i3jf2iu1.Crew? crew = const _UndefinedDashboard$crew(),
    _igk99k6l.Ride? todayRide = const _UndefinedDashboard$todayRide(),
    _iolegqnm.MemberStatus? myMemberStatus,
    List<_ii805qkz.Nudge>? nudges,
    List<_ipwrhial.QuestProgress>? weekQuests,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Dashboard',
      'rider': rider.toJson(),
      'tier': tier,
      'nextTierAt': nextTierAt,
      if (crew != null) 'crew': crew?.toJson(),
      if (todayRide != null) 'todayRide': todayRide?.toJson(),
      if (myMemberStatus != null) 'myMemberStatus': myMemberStatus?.toJson(),
      'nudges': nudges.toJson(valueToJson: (v) => v.toJson()),
      'weekQuests': weekQuests.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Dashboard',
      'rider': rider.toJsonForProtocol(),
      'tier': tier,
      'nextTierAt': nextTierAt,
      if (crew != null) 'crew': crew?.toJsonForProtocol(),
      if (todayRide != null) 'todayRide': todayRide?.toJsonForProtocol(),
      if (myMemberStatus != null) 'myMemberStatus': myMemberStatus?.toJson(),
      'nudges': nudges.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'weekQuests': weekQuests.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedDashboard$crew extends _isc.UndefinedSentinel
    implements _i3jf2iu1.Crew {
  const _UndefinedDashboard$crew();
}

class _UndefinedDashboard$todayRide extends _isc.UndefinedSentinel
    implements _igk99k6l.Ride {
  const _UndefinedDashboard$todayRide();
}

class _DashboardImpl extends Dashboard {
  _DashboardImpl({
    required _ip9hsy4o.Rider rider,
    required String tier,
    required int nextTierAt,
    _i3jf2iu1.Crew? crew,
    _igk99k6l.Ride? todayRide,
    _iolegqnm.MemberStatus? myMemberStatus,
    required List<_ii805qkz.Nudge> nudges,
    required List<_ipwrhial.QuestProgress> weekQuests,
  }) : super._(
         rider: rider,
         tier: tier,
         nextTierAt: nextTierAt,
         crew: crew,
         todayRide: todayRide,
         myMemberStatus: myMemberStatus,
         nudges: nudges,
         weekQuests: weekQuests,
       );

  /// Returns a shallow copy of this [Dashboard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Dashboard copyWith({
    _ip9hsy4o.Rider? rider,
    String? tier,
    int? nextTierAt,
    _i3jf2iu1.Crew? crew = const _UndefinedDashboard$crew(),
    _igk99k6l.Ride? todayRide = const _UndefinedDashboard$todayRide(),
    Object? myMemberStatus = _Undefined,
    List<_ii805qkz.Nudge>? nudges,
    List<_ipwrhial.QuestProgress>? weekQuests,
  }) {
    return Dashboard(
      rider: rider ?? this.rider.copyWith(),
      tier: tier ?? this.tier,
      nextTierAt: nextTierAt ?? this.nextTierAt,
      crew: crew is _isc.UndefinedSentinel ? this.crew?.copyWith() : crew,
      todayRide: todayRide is _isc.UndefinedSentinel
          ? this.todayRide?.copyWith()
          : todayRide,
      myMemberStatus: myMemberStatus is _iolegqnm.MemberStatus?
          ? myMemberStatus
          : this.myMemberStatus,
      nudges: nudges ?? this.nudges.map((e0) => e0.copyWith()).toList(),
      weekQuests:
          weekQuests ?? this.weekQuests.map((e0) => e0.copyWith()).toList(),
    );
  }
}
