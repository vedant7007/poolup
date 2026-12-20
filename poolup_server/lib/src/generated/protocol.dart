/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:poolup_server/src/generated/badge.dart' as _id6k7sjm;
import 'package:poolup_server/src/generated/commute_plan.dart' as _ihcx7epa;
import 'package:poolup_server/src/generated/dispute.dart' as _ip69cb0k;
import 'package:poolup_server/src/generated/emergency_contact.dart'
    as _iciqi9jf;
import 'package:poolup_server/src/generated/join_request.dart' as _iaet8gx5;
import 'package:poolup_server/src/generated/leaderboard_entry.dart'
    as _itkd9ibf;
import 'package:poolup_server/src/generated/live_pool_view.dart' as _irxq19tx;
import 'package:poolup_server/src/generated/match_result.dart' as _i8vot6v4;
import 'package:poolup_server/src/generated/org.dart' as _ipyy4s7z;
import 'package:poolup_server/src/generated/points_entry.dart' as _i74is5yo;
import 'package:poolup_server/src/generated/quest_progress.dart' as _is8j8273;
import 'package:poolup_server/src/generated/reward.dart' as _iuooi4n2;
import 'package:poolup_server/src/generated/ride.dart' as _i5f0dm2j;
import 'package:poolup_server/src/generated/ride_member.dart' as _ihwbe0zi;
import 'package:poolup_server/src/generated/ride_summary.dart' as _i8gyabhw;
import 'package:poolup_server/src/generated/rider.dart' as _idpqt5tx;
import 'package:poolup_server/src/generated/rider_badge.dart' as _ikzj8arw;
import 'package:poolup_server/src/generated/scheduled_trip.dart' as _ih1jt17w;
import 'package:poolup_server/src/generated/split.dart' as _ibnp59p5;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'assistant_message.dart' as _ifhlu51x;
import 'assistant_reply.dart' as _iomb4prw;
import 'badge.dart' as _i55tj3uz;
import 'city_impact.dart' as _i4jng5j8;
import 'commute_plan.dart' as _inzpjabo;
import 'crew.dart' as _i3jf2iu1;
import 'dashboard.dart' as _iar7vmfg;
import 'dispute.dart' as _i3t9u0j8;
import 'dispute_status.dart' as _ix28q5s0;
import 'driver_card.dart' as _ivb2azbi;
import 'driver_profile.dart' as _ikad0745;
import 'emergency_contact.dart' as _ix4iatm0;
import 'helpline.dart' as _iwv4gkec;
import 'impact_stats.dart' as _imo0i0bf;
import 'invite_info.dart' as _iy9p32qd;
import 'join_request.dart' as _iky4bv31;
import 'leaderboard_entry.dart' as _ikawkn1p;
import 'live_pool_view.dart' as _iyag24vw;
import 'live_request.dart' as _ild3p8e7;
import 'match_result.dart' as _iai9feud;
import 'member_status.dart' as _iolegqnm;
import 'nudge.dart' as _ii805qkz;
import 'org.dart' as _i39vs1pn;
import 'plan_role.dart' as _idkmmfoz;
import 'plan_type.dart' as _i0thmm5k;
import 'points_entry.dart' as _if2q0175;
import 'poolup_exception.dart' as _idr2ezaw;
import 'quest.dart' as _ik9j81j5;
import 'quest_progress.dart' as _ipwrhial;
import 'redemption.dart' as _i0o5iace;
import 'reward.dart' as _it4ykhj1;
import 'ride.dart' as _igk99k6l;
import 'ride_member.dart' as _id0d8094;
import 'ride_status.dart' as _i68drtv8;
import 'ride_summary.dart' as _isdt0dzf;
import 'rider.dart' as _ip9hsy4o;
import 'rider_badge.dart' as _i7apsmnq;
import 'scheduled_trip.dart' as _ilxjdb94;
import 'sos_event.dart' as _i7f2funx;
import 'sos_result.dart' as _i0g7545w;
import 'split.dart' as _ixlvpu3w;
import 'split_status.dart' as _iq9ucdy6;
import 'transit_option.dart' as _igex4vmh;
import 'trip_request.dart' as _i34bvq9q;
import 'trip_safety.dart' as _ijyzq6lb;
import 'trip_share.dart' as _i7nlz6n7;
import 'vehicle_type.dart' as _ipxcwtjv;
import 'voice_prompt.dart' as _ifzfmkb5;
export 'assistant_message.dart';
export 'assistant_reply.dart';
export 'badge.dart';
export 'city_impact.dart';
export 'commute_plan.dart';
export 'crew.dart';
export 'dashboard.dart';
export 'dispute.dart';
export 'dispute_status.dart';
export 'driver_card.dart';
export 'driver_profile.dart';
export 'emergency_contact.dart';
export 'helpline.dart';
export 'impact_stats.dart';
export 'invite_info.dart';
export 'join_request.dart';
export 'leaderboard_entry.dart';
export 'live_pool_view.dart';
export 'live_request.dart';
export 'match_result.dart';
export 'member_status.dart';
export 'nudge.dart';
export 'org.dart';
export 'plan_role.dart';
export 'plan_type.dart';
export 'points_entry.dart';
export 'poolup_exception.dart';
export 'quest.dart';
export 'quest_progress.dart';
export 'redemption.dart';
export 'reward.dart';
export 'ride.dart';
export 'ride_member.dart';
export 'ride_status.dart';
export 'ride_summary.dart';
export 'rider.dart';
export 'rider_badge.dart';
export 'scheduled_trip.dart';
export 'sos_event.dart';
export 'sos_result.dart';
export 'split.dart';
export 'split_status.dart';
export 'transit_option.dart';
export 'trip_request.dart';
export 'trip_safety.dart';
export 'trip_share.dart';
export 'vehicle_type.dart';
export 'voice_prompt.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ifhlu51x.AssistantMessage>,
          _is.getType<_iomb4prw.AssistantReply>,
          _is.getType<_i55tj3uz.Badge>,
          _is.getType<_i4jng5j8.CityImpact>,
          _is.getType<_inzpjabo.CommutePlan>,
          _is.getType<_i3jf2iu1.Crew>,
          _is.getType<_iar7vmfg.Dashboard>,
          _is.getType<_i3t9u0j8.Dispute>,
          _is.getType<_ix28q5s0.DisputeStatus>,
          _is.getType<_ivb2azbi.DriverCard>,
          _is.getType<_ikad0745.DriverProfile>,
          _is.getType<_ix4iatm0.EmergencyContact>,
          _is.getType<_iwv4gkec.Helpline>,
          _is.getType<_imo0i0bf.ImpactStats>,
          _is.getType<_iy9p32qd.InviteInfo>,
          _is.getType<_iky4bv31.JoinRequest>,
          _is.getType<_ikawkn1p.LeaderboardEntry>,
          _is.getType<_iyag24vw.LivePoolView>,
          _is.getType<_ild3p8e7.LiveRequest>,
          _is.getType<_iai9feud.MatchResult>,
          _is.getType<_iolegqnm.MemberStatus>,
          _is.getType<_ii805qkz.Nudge>,
          _is.getType<_i39vs1pn.Org>,
          _is.getType<_idkmmfoz.PlanRole>,
          _is.getType<_i0thmm5k.PlanType>,
          _is.getType<_if2q0175.PointsEntry>,
          _is.getType<_idr2ezaw.PoolUpException>,
          _is.getType<_ik9j81j5.Quest>,
          _is.getType<_ipwrhial.QuestProgress>,
          _is.getType<_i0o5iace.Redemption>,
          _is.getType<_it4ykhj1.Reward>,
          _is.getType<_igk99k6l.Ride>,
          _is.getType<_id0d8094.RideMember>,
          _is.getType<_i68drtv8.RideStatus>,
          _is.getType<_isdt0dzf.RideSummary>,
          _is.getType<_ip9hsy4o.Rider>,
          _is.getType<_i7apsmnq.RiderBadge>,
          _is.getType<_ilxjdb94.ScheduledTrip>,
          _is.getType<_i7f2funx.SosEvent>,
          _is.getType<_i0g7545w.SosResult>,
          _is.getType<_ixlvpu3w.Split>,
          _is.getType<_iq9ucdy6.SplitStatus>,
          _is.getType<_igex4vmh.TransitOption>,
          _is.getType<_i34bvq9q.TripRequest>,
          _is.getType<_ijyzq6lb.TripSafety>,
          _is.getType<_i7nlz6n7.TripShare>,
          _is.getType<_ipxcwtjv.VehicleType>,
          _is.getType<_ifzfmkb5.VoicePrompt>,
          _is.getType<_ifhlu51x.AssistantMessage?>,
          _is.getType<_iomb4prw.AssistantReply?>,
          _is.getType<_i55tj3uz.Badge?>,
          _is.getType<_i4jng5j8.CityImpact?>,
          _is.getType<_inzpjabo.CommutePlan?>,
          _is.getType<_i3jf2iu1.Crew?>,
          _is.getType<_iar7vmfg.Dashboard?>,
          _is.getType<_i3t9u0j8.Dispute?>,
          _is.getType<_ix28q5s0.DisputeStatus?>,
          _is.getType<_ivb2azbi.DriverCard?>,
          _is.getType<_ikad0745.DriverProfile?>,
          _is.getType<_ix4iatm0.EmergencyContact?>,
          _is.getType<_iwv4gkec.Helpline?>,
          _is.getType<_imo0i0bf.ImpactStats?>,
          _is.getType<_iy9p32qd.InviteInfo?>,
          _is.getType<_iky4bv31.JoinRequest?>,
          _is.getType<_ikawkn1p.LeaderboardEntry?>,
          _is.getType<_iyag24vw.LivePoolView?>,
          _is.getType<_ild3p8e7.LiveRequest?>,
          _is.getType<_iai9feud.MatchResult?>,
          _is.getType<_iolegqnm.MemberStatus?>,
          _is.getType<_ii805qkz.Nudge?>,
          _is.getType<_i39vs1pn.Org?>,
          _is.getType<_idkmmfoz.PlanRole?>,
          _is.getType<_i0thmm5k.PlanType?>,
          _is.getType<_if2q0175.PointsEntry?>,
          _is.getType<_idr2ezaw.PoolUpException?>,
          _is.getType<_ik9j81j5.Quest?>,
          _is.getType<_ipwrhial.QuestProgress?>,
          _is.getType<_i0o5iace.Redemption?>,
          _is.getType<_it4ykhj1.Reward?>,
          _is.getType<_igk99k6l.Ride?>,
          _is.getType<_id0d8094.RideMember?>,
          _is.getType<_i68drtv8.RideStatus?>,
          _is.getType<_isdt0dzf.RideSummary?>,
          _is.getType<_ip9hsy4o.Rider?>,
          _is.getType<_i7apsmnq.RiderBadge?>,
          _is.getType<_ilxjdb94.ScheduledTrip?>,
          _is.getType<_i7f2funx.SosEvent?>,
          _is.getType<_i0g7545w.SosResult?>,
          _is.getType<_ixlvpu3w.Split?>,
          _is.getType<_iq9ucdy6.SplitStatus?>,
          _is.getType<_igex4vmh.TransitOption?>,
          _is.getType<_i34bvq9q.TripRequest?>,
          _is.getType<_ijyzq6lb.TripSafety?>,
          _is.getType<_i7nlz6n7.TripShare?>,
          _is.getType<_ipxcwtjv.VehicleType?>,
          _is.getType<_ifzfmkb5.VoicePrompt?>,
          _is.getType<List<int>>,
          _is.getType<List<_ii805qkz.Nudge>>,
          _is.getType<List<_ipwrhial.QuestProgress>>,
          _is.getType<List<String>>,
          _is.getType<List<_igex4vmh.TransitOption>>,
          _is.getType<List<_i55tj3uz.Badge>>,
          _is.getType<List<_i34bvq9q.TripRequest>>,
          _is.getType<List<_ix4iatm0.EmergencyContact>>,
          _is.getType<List<_iwv4gkec.Helpline>>,
          _is.getType<List<String>?>,
          _is.getType<Map<String, double>>,
          _is.getType<List<_ipyy4s7z.Org>>,
          _is.getType<List<_iaet8gx5.JoinRequest>>,
          _is.getType<List<_idpqt5tx.Rider>>,
          _is.getType<List<_i74is5yo.PointsEntry>>,
          _is.getType<List<_ikzj8arw.RiderBadge>>,
          _is.getType<List<_id6k7sjm.Badge>>,
          _is.getType<List<_is8j8273.QuestProgress>>,
          _is.getType<List<_itkd9ibf.LeaderboardEntry>>,
          _is.getType<List<_iuooi4n2.Reward>>,
          _is.getType<List<_irxq19tx.LivePoolView>>,
          _is.getType<List<_ibnp59p5.Split>>,
          _is.getType<List<_ip69cb0k.Dispute>>,
          _is.getType<List<_ihcx7epa.CommutePlan>>,
          _is.getType<List<_i8vot6v4.MatchResult>>,
          _is.getType<List<_i8gyabhw.RideSummary>>,
          _is.getType<List<_i5f0dm2j.Ride>>,
          _is.getType<List<_ihwbe0zi.RideMember>>,
          _is.getType<List<_iciqi9jf.EmergencyContact>>,
          _is.getType<List<_ih1jt17w.ScheduledTrip>>,
        ],
        modules: const [_isp.Protocol.new],
        classNames: const [
          'AssistantMessage',
          'AssistantReply',
          'Badge',
          'CityImpact',
          'CommutePlan',
          'Crew',
          'Dashboard',
          'Dispute',
          'DisputeStatus',
          'DriverCard',
          'DriverProfile',
          'EmergencyContact',
          'Helpline',
          'ImpactStats',
          'InviteInfo',
          'JoinRequest',
          'LeaderboardEntry',
          'LivePoolView',
          'LiveRequest',
          'MatchResult',
          'MemberStatus',
          'Nudge',
          'Org',
          'PlanRole',
          'PlanType',
          'PointsEntry',
          'PoolUpException',
          'Quest',
          'QuestProgress',
          'Redemption',
          'Reward',
          'Ride',
          'RideMember',
          'RideStatus',
          'RideSummary',
          'Rider',
          'RiderBadge',
          'ScheduledTrip',
          'SosEvent',
          'SosResult',
          'Split',
          'SplitStatus',
          'TransitOption',
          'TripRequest',
          'TripSafety',
          'TripShare',
          'VehicleType',
          'VoicePrompt',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'assistant_message',
      dartName: 'AssistantMessage',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'channel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'assistant_message_rider_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'channel',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'badge',
      dartName: 'Badge',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'icon',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'badge_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'commute_plan',
      dartName: 'CommutePlan',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PlanRole',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PlanType',
        ),
        _isp.ColumnDefinition(
          name: 'vehicle',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:VehicleType',
        ),
        _isp.ColumnDefinition(
          name: 'seats',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _isp.ColumnDefinition(
          name: 'pickupLabel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'pickupLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'pickupLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'dropLabel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'dropLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'dropLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'departMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'flexMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '30',
        ),
        _isp.ColumnDefinition(
          name: 'days',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<int>',
        ),
        _isp.ColumnDefinition(
          name: 'oneTimeDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'distanceKm',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'plan_rider_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'crew',
      dartName: 'Crew',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'driverId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'planId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'memberIds',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<int>',
        ),
        _isp.ColumnDefinition(
          name: 'streak',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'bestStreak',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lastCompletedDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'dispute',
      dartName: 'Dispute',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'splitId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'raisedById',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DisputeStatus',
        ),
        _isp.ColumnDefinition(
          name: 'resolution',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'driver_profile',
      dartName: 'DriverProfile',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'vehicleMake',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'vehicleModel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'vehicleColour',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'plateNumber',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'licenceVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'phoneVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'ratingSum',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'ratingCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'safetyScore',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '90',
        ),
        _isp.ColumnDefinition(
          name: 'maxSpeedKmh',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'overspeedEvents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'drivingNowUntil',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'driver_profile_rider_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'emergency_contact',
      dartName: 'EmergencyContact',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'relation',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'emergency_contact_rider_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'join_request',
      dartName: 'JoinRequest',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'crewId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'planId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'live_request',
      dartName: 'LiveRequest',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'fromLabel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fromLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'fromLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'toLabel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'toLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'toLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'driverId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'driverPlanId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'acceptedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'etaMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'estShare',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'shareToken',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'live_request_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'live_request_rider_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'org',
      dartName: 'Org',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'emailDomain',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'area',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'points_entry',
      dartName: 'PointsEntry',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'delta',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'points_rider_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'quest',
      dartName: 'Quest',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'target',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'rewardPoints',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'redemption',
      dartName: 'Redemption',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'rewardId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'reward',
      dartName: 'Reward',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'partner',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'cost',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'icon',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'stock',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ride',
      dartName: 'Ride',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'crewId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'date',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RideStatus',
        ),
        _isp.ColumnDefinition(
          name: 'pin',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'distanceKm',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'tollCost',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'detourKm',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'petrolPrice',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '115.69',
        ),
        _isp.ColumnDefinition(
          name: 'totalCost',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'perHead',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'completedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ride_crew_date_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'crewId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'date',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ride_member',
      dartName: 'RideMember',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'rideId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MemberStatus',
        ),
        _isp.ColumnDefinition(
          name: 'checkedInAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'confirmedVia',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ride_member_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'rideId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'rider',
      dartName: 'Rider',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'gender',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'orgId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'orgVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'vehicle',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:VehicleType',
        ),
        _isp.ColumnDefinition(
          name: 'mileageKmpl',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'upiVpa',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'homeLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'homeLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'homeLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'workLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'workLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'workLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'womenOnly',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'verifiedOnly',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'points',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lifetimePoints',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'reliability',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '80',
        ),
        _isp.ColumnDefinition(
          name: 'currentStreak',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'bestStreak',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lastRideDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'streakFreezes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'moneySaved',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'co2SavedKg',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'kmPooled',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'ridesCompleted',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'referralCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'referredById',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'isAmbassador',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'rider_phone_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'phone',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'rider_referral_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'referralCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'rider_badge',
      dartName: 'RiderBadge',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'badgeCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'earnedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'rider_badge_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'riderId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'badgeCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'sos_event',
      dartName: 'SosEvent',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'tripKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'resolved',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'sos_event_trip_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tripKey',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'split',
      dartName: 'Split',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'rideId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'payerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'payeeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'amount',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:SplitStatus',
        ),
        _isp.ColumnDefinition(
          name: 'upiLink',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'paidAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'trip_request',
      dartName: 'TripRequest',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'requesterId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'requesterPlanId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ownerPlanId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'trip_request_owner_plan_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerPlanId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'trip_request_requester_plan_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'requesterPlanId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'trip_safety',
      dartName: 'TripSafety',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'tripKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'driverId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lastLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'lastLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'lastSpeedKmh',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lastAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'maxSpeedKmh',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'overspeedSince',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'overspeedActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'overspeedEvents',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'flagged',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'sosCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'ended',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'trip_safety_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tripKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'trip_share',
      dartName: 'TripShare',
      schema: 'public',
      module: 'poolup',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'token',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'tripKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'riderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'trip_share_token_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'token',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ifhlu51x.AssistantMessage) {
      return _ifhlu51x.AssistantMessage.fromJson(data) as T;
    }
    if (t == _iomb4prw.AssistantReply) {
      return _iomb4prw.AssistantReply.fromJson(data) as T;
    }
    if (t == _i55tj3uz.Badge) {
      return _i55tj3uz.Badge.fromJson(data) as T;
    }
    if (t == _i4jng5j8.CityImpact) {
      return _i4jng5j8.CityImpact.fromJson(data) as T;
    }
    if (t == _inzpjabo.CommutePlan) {
      return _inzpjabo.CommutePlan.fromJson(data) as T;
    }
    if (t == _i3jf2iu1.Crew) {
      return _i3jf2iu1.Crew.fromJson(data) as T;
    }
    if (t == _iar7vmfg.Dashboard) {
      return _iar7vmfg.Dashboard.fromJson(data) as T;
    }
    if (t == _i3t9u0j8.Dispute) {
      return _i3t9u0j8.Dispute.fromJson(data) as T;
    }
    if (t == _ix28q5s0.DisputeStatus) {
      return _ix28q5s0.DisputeStatus.fromJson(data) as T;
    }
    if (t == _ivb2azbi.DriverCard) {
      return _ivb2azbi.DriverCard.fromJson(data) as T;
    }
    if (t == _ikad0745.DriverProfile) {
      return _ikad0745.DriverProfile.fromJson(data) as T;
    }
    if (t == _ix4iatm0.EmergencyContact) {
      return _ix4iatm0.EmergencyContact.fromJson(data) as T;
    }
    if (t == _iwv4gkec.Helpline) {
      return _iwv4gkec.Helpline.fromJson(data) as T;
    }
    if (t == _imo0i0bf.ImpactStats) {
      return _imo0i0bf.ImpactStats.fromJson(data) as T;
    }
    if (t == _iy9p32qd.InviteInfo) {
      return _iy9p32qd.InviteInfo.fromJson(data) as T;
    }
    if (t == _iky4bv31.JoinRequest) {
      return _iky4bv31.JoinRequest.fromJson(data) as T;
    }
    if (t == _ikawkn1p.LeaderboardEntry) {
      return _ikawkn1p.LeaderboardEntry.fromJson(data) as T;
    }
    if (t == _iyag24vw.LivePoolView) {
      return _iyag24vw.LivePoolView.fromJson(data) as T;
    }
    if (t == _ild3p8e7.LiveRequest) {
      return _ild3p8e7.LiveRequest.fromJson(data) as T;
    }
    if (t == _iai9feud.MatchResult) {
      return _iai9feud.MatchResult.fromJson(data) as T;
    }
    if (t == _iolegqnm.MemberStatus) {
      return _iolegqnm.MemberStatus.fromJson(data) as T;
    }
    if (t == _ii805qkz.Nudge) {
      return _ii805qkz.Nudge.fromJson(data) as T;
    }
    if (t == _i39vs1pn.Org) {
      return _i39vs1pn.Org.fromJson(data) as T;
    }
    if (t == _idkmmfoz.PlanRole) {
      return _idkmmfoz.PlanRole.fromJson(data) as T;
    }
    if (t == _i0thmm5k.PlanType) {
      return _i0thmm5k.PlanType.fromJson(data) as T;
    }
    if (t == _if2q0175.PointsEntry) {
      return _if2q0175.PointsEntry.fromJson(data) as T;
    }
    if (t == _idr2ezaw.PoolUpException) {
      return _idr2ezaw.PoolUpException.fromJson(data) as T;
    }
    if (t == _ik9j81j5.Quest) {
      return _ik9j81j5.Quest.fromJson(data) as T;
    }
    if (t == _ipwrhial.QuestProgress) {
      return _ipwrhial.QuestProgress.fromJson(data) as T;
    }
    if (t == _i0o5iace.Redemption) {
      return _i0o5iace.Redemption.fromJson(data) as T;
    }
    if (t == _it4ykhj1.Reward) {
      return _it4ykhj1.Reward.fromJson(data) as T;
    }
    if (t == _igk99k6l.Ride) {
      return _igk99k6l.Ride.fromJson(data) as T;
    }
    if (t == _id0d8094.RideMember) {
      return _id0d8094.RideMember.fromJson(data) as T;
    }
    if (t == _i68drtv8.RideStatus) {
      return _i68drtv8.RideStatus.fromJson(data) as T;
    }
    if (t == _isdt0dzf.RideSummary) {
      return _isdt0dzf.RideSummary.fromJson(data) as T;
    }
    if (t == _ip9hsy4o.Rider) {
      return _ip9hsy4o.Rider.fromJson(data) as T;
    }
    if (t == _i7apsmnq.RiderBadge) {
      return _i7apsmnq.RiderBadge.fromJson(data) as T;
    }
    if (t == _ilxjdb94.ScheduledTrip) {
      return _ilxjdb94.ScheduledTrip.fromJson(data) as T;
    }
    if (t == _i7f2funx.SosEvent) {
      return _i7f2funx.SosEvent.fromJson(data) as T;
    }
    if (t == _i0g7545w.SosResult) {
      return _i0g7545w.SosResult.fromJson(data) as T;
    }
    if (t == _ixlvpu3w.Split) {
      return _ixlvpu3w.Split.fromJson(data) as T;
    }
    if (t == _iq9ucdy6.SplitStatus) {
      return _iq9ucdy6.SplitStatus.fromJson(data) as T;
    }
    if (t == _igex4vmh.TransitOption) {
      return _igex4vmh.TransitOption.fromJson(data) as T;
    }
    if (t == _i34bvq9q.TripRequest) {
      return _i34bvq9q.TripRequest.fromJson(data) as T;
    }
    if (t == _ijyzq6lb.TripSafety) {
      return _ijyzq6lb.TripSafety.fromJson(data) as T;
    }
    if (t == _i7nlz6n7.TripShare) {
      return _i7nlz6n7.TripShare.fromJson(data) as T;
    }
    if (t == _ipxcwtjv.VehicleType) {
      return _ipxcwtjv.VehicleType.fromJson(data) as T;
    }
    if (t == _ifzfmkb5.VoicePrompt) {
      return _ifzfmkb5.VoicePrompt.fromJson(data) as T;
    }
    if (t == _is.getType<_ifhlu51x.AssistantMessage?>()) {
      return (data != null ? _ifhlu51x.AssistantMessage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iomb4prw.AssistantReply?>()) {
      return (data != null ? _iomb4prw.AssistantReply.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i55tj3uz.Badge?>()) {
      return (data != null ? _i55tj3uz.Badge.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4jng5j8.CityImpact?>()) {
      return (data != null ? _i4jng5j8.CityImpact.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_inzpjabo.CommutePlan?>()) {
      return (data != null ? _inzpjabo.CommutePlan.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3jf2iu1.Crew?>()) {
      return (data != null ? _i3jf2iu1.Crew.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iar7vmfg.Dashboard?>()) {
      return (data != null ? _iar7vmfg.Dashboard.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3t9u0j8.Dispute?>()) {
      return (data != null ? _i3t9u0j8.Dispute.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ix28q5s0.DisputeStatus?>()) {
      return (data != null ? _ix28q5s0.DisputeStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivb2azbi.DriverCard?>()) {
      return (data != null ? _ivb2azbi.DriverCard.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikad0745.DriverProfile?>()) {
      return (data != null ? _ikad0745.DriverProfile.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ix4iatm0.EmergencyContact?>()) {
      return (data != null ? _ix4iatm0.EmergencyContact.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iwv4gkec.Helpline?>()) {
      return (data != null ? _iwv4gkec.Helpline.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imo0i0bf.ImpactStats?>()) {
      return (data != null ? _imo0i0bf.ImpactStats.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iy9p32qd.InviteInfo?>()) {
      return (data != null ? _iy9p32qd.InviteInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iky4bv31.JoinRequest?>()) {
      return (data != null ? _iky4bv31.JoinRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikawkn1p.LeaderboardEntry?>()) {
      return (data != null ? _ikawkn1p.LeaderboardEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iyag24vw.LivePoolView?>()) {
      return (data != null ? _iyag24vw.LivePoolView.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ild3p8e7.LiveRequest?>()) {
      return (data != null ? _ild3p8e7.LiveRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iai9feud.MatchResult?>()) {
      return (data != null ? _iai9feud.MatchResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iolegqnm.MemberStatus?>()) {
      return (data != null ? _iolegqnm.MemberStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii805qkz.Nudge?>()) {
      return (data != null ? _ii805qkz.Nudge.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i39vs1pn.Org?>()) {
      return (data != null ? _i39vs1pn.Org.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_idkmmfoz.PlanRole?>()) {
      return (data != null ? _idkmmfoz.PlanRole.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0thmm5k.PlanType?>()) {
      return (data != null ? _i0thmm5k.PlanType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_if2q0175.PointsEntry?>()) {
      return (data != null ? _if2q0175.PointsEntry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_idr2ezaw.PoolUpException?>()) {
      return (data != null ? _idr2ezaw.PoolUpException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ik9j81j5.Quest?>()) {
      return (data != null ? _ik9j81j5.Quest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipwrhial.QuestProgress?>()) {
      return (data != null ? _ipwrhial.QuestProgress.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i0o5iace.Redemption?>()) {
      return (data != null ? _i0o5iace.Redemption.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_it4ykhj1.Reward?>()) {
      return (data != null ? _it4ykhj1.Reward.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igk99k6l.Ride?>()) {
      return (data != null ? _igk99k6l.Ride.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_id0d8094.RideMember?>()) {
      return (data != null ? _id0d8094.RideMember.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i68drtv8.RideStatus?>()) {
      return (data != null ? _i68drtv8.RideStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isdt0dzf.RideSummary?>()) {
      return (data != null ? _isdt0dzf.RideSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ip9hsy4o.Rider?>()) {
      return (data != null ? _ip9hsy4o.Rider.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7apsmnq.RiderBadge?>()) {
      return (data != null ? _i7apsmnq.RiderBadge.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilxjdb94.ScheduledTrip?>()) {
      return (data != null ? _ilxjdb94.ScheduledTrip.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i7f2funx.SosEvent?>()) {
      return (data != null ? _i7f2funx.SosEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0g7545w.SosResult?>()) {
      return (data != null ? _i0g7545w.SosResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixlvpu3w.Split?>()) {
      return (data != null ? _ixlvpu3w.Split.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iq9ucdy6.SplitStatus?>()) {
      return (data != null ? _iq9ucdy6.SplitStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igex4vmh.TransitOption?>()) {
      return (data != null ? _igex4vmh.TransitOption.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i34bvq9q.TripRequest?>()) {
      return (data != null ? _i34bvq9q.TripRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijyzq6lb.TripSafety?>()) {
      return (data != null ? _ijyzq6lb.TripSafety.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7nlz6n7.TripShare?>()) {
      return (data != null ? _i7nlz6n7.TripShare.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipxcwtjv.VehicleType?>()) {
      return (data != null ? _ipxcwtjv.VehicleType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifzfmkb5.VoicePrompt?>()) {
      return (data != null ? _ifzfmkb5.VoicePrompt.fromJson(data) : null) as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_ii805qkz.Nudge>) {
      return (data as List).map((e) => deserialize<_ii805qkz.Nudge>(e)).toList()
          as T;
    }
    if (t == List<_ipwrhial.QuestProgress>) {
      return (data as List)
              .map((e) => deserialize<_ipwrhial.QuestProgress>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_igex4vmh.TransitOption>) {
      return (data as List)
              .map((e) => deserialize<_igex4vmh.TransitOption>(e))
              .toList()
          as T;
    }
    if (t == List<_i55tj3uz.Badge>) {
      return (data as List).map((e) => deserialize<_i55tj3uz.Badge>(e)).toList()
          as T;
    }
    if (t == List<_i34bvq9q.TripRequest>) {
      return (data as List)
              .map((e) => deserialize<_i34bvq9q.TripRequest>(e))
              .toList()
          as T;
    }
    if (t == List<_ix4iatm0.EmergencyContact>) {
      return (data as List)
              .map((e) => deserialize<_ix4iatm0.EmergencyContact>(e))
              .toList()
          as T;
    }
    if (t == List<_iwv4gkec.Helpline>) {
      return (data as List)
              .map((e) => deserialize<_iwv4gkec.Helpline>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
          )
          as T;
    }
    if (t == List<_ipyy4s7z.Org>) {
      return (data as List).map((e) => deserialize<_ipyy4s7z.Org>(e)).toList()
          as T;
    }
    if (t == List<_iaet8gx5.JoinRequest>) {
      return (data as List)
              .map((e) => deserialize<_iaet8gx5.JoinRequest>(e))
              .toList()
          as T;
    }
    if (t == List<_idpqt5tx.Rider>) {
      return (data as List).map((e) => deserialize<_idpqt5tx.Rider>(e)).toList()
          as T;
    }
    if (t == List<_i74is5yo.PointsEntry>) {
      return (data as List)
              .map((e) => deserialize<_i74is5yo.PointsEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_ikzj8arw.RiderBadge>) {
      return (data as List)
              .map((e) => deserialize<_ikzj8arw.RiderBadge>(e))
              .toList()
          as T;
    }
    if (t == List<_id6k7sjm.Badge>) {
      return (data as List).map((e) => deserialize<_id6k7sjm.Badge>(e)).toList()
          as T;
    }
    if (t == List<_is8j8273.QuestProgress>) {
      return (data as List)
              .map((e) => deserialize<_is8j8273.QuestProgress>(e))
              .toList()
          as T;
    }
    if (t == List<_itkd9ibf.LeaderboardEntry>) {
      return (data as List)
              .map((e) => deserialize<_itkd9ibf.LeaderboardEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_iuooi4n2.Reward>) {
      return (data as List)
              .map((e) => deserialize<_iuooi4n2.Reward>(e))
              .toList()
          as T;
    }
    if (t == List<_irxq19tx.LivePoolView>) {
      return (data as List)
              .map((e) => deserialize<_irxq19tx.LivePoolView>(e))
              .toList()
          as T;
    }
    if (t == List<_ibnp59p5.Split>) {
      return (data as List).map((e) => deserialize<_ibnp59p5.Split>(e)).toList()
          as T;
    }
    if (t == List<_ip69cb0k.Dispute>) {
      return (data as List)
              .map((e) => deserialize<_ip69cb0k.Dispute>(e))
              .toList()
          as T;
    }
    if (t == List<_ihcx7epa.CommutePlan>) {
      return (data as List)
              .map((e) => deserialize<_ihcx7epa.CommutePlan>(e))
              .toList()
          as T;
    }
    if (t == List<_i8vot6v4.MatchResult>) {
      return (data as List)
              .map((e) => deserialize<_i8vot6v4.MatchResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i8gyabhw.RideSummary>) {
      return (data as List)
              .map((e) => deserialize<_i8gyabhw.RideSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i5f0dm2j.Ride>) {
      return (data as List).map((e) => deserialize<_i5f0dm2j.Ride>(e)).toList()
          as T;
    }
    if (t == List<_ihwbe0zi.RideMember>) {
      return (data as List)
              .map((e) => deserialize<_ihwbe0zi.RideMember>(e))
              .toList()
          as T;
    }
    if (t == List<_iciqi9jf.EmergencyContact>) {
      return (data as List)
              .map((e) => deserialize<_iciqi9jf.EmergencyContact>(e))
              .toList()
          as T;
    }
    if (t == List<_ih1jt17w.ScheduledTrip>) {
      return (data as List)
              .map((e) => deserialize<_ih1jt17w.ScheduledTrip>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ifhlu51x.AssistantMessage => 'AssistantMessage',
      _iomb4prw.AssistantReply => 'AssistantReply',
      _i55tj3uz.Badge => 'Badge',
      _i4jng5j8.CityImpact => 'CityImpact',
      _inzpjabo.CommutePlan => 'CommutePlan',
      _i3jf2iu1.Crew => 'Crew',
      _iar7vmfg.Dashboard => 'Dashboard',
      _i3t9u0j8.Dispute => 'Dispute',
      _ix28q5s0.DisputeStatus => 'DisputeStatus',
      _ivb2azbi.DriverCard => 'DriverCard',
      _ikad0745.DriverProfile => 'DriverProfile',
      _ix4iatm0.EmergencyContact => 'EmergencyContact',
      _iwv4gkec.Helpline => 'Helpline',
      _imo0i0bf.ImpactStats => 'ImpactStats',
      _iy9p32qd.InviteInfo => 'InviteInfo',
      _iky4bv31.JoinRequest => 'JoinRequest',
      _ikawkn1p.LeaderboardEntry => 'LeaderboardEntry',
      _iyag24vw.LivePoolView => 'LivePoolView',
      _ild3p8e7.LiveRequest => 'LiveRequest',
      _iai9feud.MatchResult => 'MatchResult',
      _iolegqnm.MemberStatus => 'MemberStatus',
      _ii805qkz.Nudge => 'Nudge',
      _i39vs1pn.Org => 'Org',
      _idkmmfoz.PlanRole => 'PlanRole',
      _i0thmm5k.PlanType => 'PlanType',
      _if2q0175.PointsEntry => 'PointsEntry',
      _idr2ezaw.PoolUpException => 'PoolUpException',
      _ik9j81j5.Quest => 'Quest',
      _ipwrhial.QuestProgress => 'QuestProgress',
      _i0o5iace.Redemption => 'Redemption',
      _it4ykhj1.Reward => 'Reward',
      _igk99k6l.Ride => 'Ride',
      _id0d8094.RideMember => 'RideMember',
      _i68drtv8.RideStatus => 'RideStatus',
      _isdt0dzf.RideSummary => 'RideSummary',
      _ip9hsy4o.Rider => 'Rider',
      _i7apsmnq.RiderBadge => 'RiderBadge',
      _ilxjdb94.ScheduledTrip => 'ScheduledTrip',
      _i7f2funx.SosEvent => 'SosEvent',
      _i0g7545w.SosResult => 'SosResult',
      _ixlvpu3w.Split => 'Split',
      _iq9ucdy6.SplitStatus => 'SplitStatus',
      _igex4vmh.TransitOption => 'TransitOption',
      _i34bvq9q.TripRequest => 'TripRequest',
      _ijyzq6lb.TripSafety => 'TripSafety',
      _i7nlz6n7.TripShare => 'TripShare',
      _ipxcwtjv.VehicleType => 'VehicleType',
      _ifzfmkb5.VoicePrompt => 'VoicePrompt',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('poolup.', '');
    }

    switch (data) {
      case _ifhlu51x.AssistantMessage():
        return 'AssistantMessage';
      case _iomb4prw.AssistantReply():
        return 'AssistantReply';
      case _i55tj3uz.Badge():
        return 'Badge';
      case _i4jng5j8.CityImpact():
        return 'CityImpact';
      case _inzpjabo.CommutePlan():
        return 'CommutePlan';
      case _i3jf2iu1.Crew():
        return 'Crew';
      case _iar7vmfg.Dashboard():
        return 'Dashboard';
      case _i3t9u0j8.Dispute():
        return 'Dispute';
      case _ix28q5s0.DisputeStatus():
        return 'DisputeStatus';
      case _ivb2azbi.DriverCard():
        return 'DriverCard';
      case _ikad0745.DriverProfile():
        return 'DriverProfile';
      case _ix4iatm0.EmergencyContact():
        return 'EmergencyContact';
      case _iwv4gkec.Helpline():
        return 'Helpline';
      case _imo0i0bf.ImpactStats():
        return 'ImpactStats';
      case _iy9p32qd.InviteInfo():
        return 'InviteInfo';
      case _iky4bv31.JoinRequest():
        return 'JoinRequest';
      case _ikawkn1p.LeaderboardEntry():
        return 'LeaderboardEntry';
      case _iyag24vw.LivePoolView():
        return 'LivePoolView';
      case _ild3p8e7.LiveRequest():
        return 'LiveRequest';
      case _iai9feud.MatchResult():
        return 'MatchResult';
      case _iolegqnm.MemberStatus():
        return 'MemberStatus';
      case _ii805qkz.Nudge():
        return 'Nudge';
      case _i39vs1pn.Org():
        return 'Org';
      case _idkmmfoz.PlanRole():
        return 'PlanRole';
      case _i0thmm5k.PlanType():
        return 'PlanType';
      case _if2q0175.PointsEntry():
        return 'PointsEntry';
      case _idr2ezaw.PoolUpException():
        return 'PoolUpException';
      case _ik9j81j5.Quest():
        return 'Quest';
      case _ipwrhial.QuestProgress():
        return 'QuestProgress';
      case _i0o5iace.Redemption():
        return 'Redemption';
      case _it4ykhj1.Reward():
        return 'Reward';
      case _igk99k6l.Ride():
        return 'Ride';
      case _id0d8094.RideMember():
        return 'RideMember';
      case _i68drtv8.RideStatus():
        return 'RideStatus';
      case _isdt0dzf.RideSummary():
        return 'RideSummary';
      case _ip9hsy4o.Rider():
        return 'Rider';
      case _i7apsmnq.RiderBadge():
        return 'RiderBadge';
      case _ilxjdb94.ScheduledTrip():
        return 'ScheduledTrip';
      case _i7f2funx.SosEvent():
        return 'SosEvent';
      case _i0g7545w.SosResult():
        return 'SosResult';
      case _ixlvpu3w.Split():
        return 'Split';
      case _iq9ucdy6.SplitStatus():
        return 'SplitStatus';
      case _igex4vmh.TransitOption():
        return 'TransitOption';
      case _i34bvq9q.TripRequest():
        return 'TripRequest';
      case _ijyzq6lb.TripSafety():
        return 'TripSafety';
      case _i7nlz6n7.TripShare():
        return 'TripShare';
      case _ipxcwtjv.VehicleType():
        return 'VehicleType';
      case _ifzfmkb5.VoicePrompt():
        return 'VoicePrompt';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AssistantMessage') {
      return deserialize<_ifhlu51x.AssistantMessage>(data['data']);
    }
    if (dataClassName == 'AssistantReply') {
      return deserialize<_iomb4prw.AssistantReply>(data['data']);
    }
    if (dataClassName == 'Badge') {
      return deserialize<_i55tj3uz.Badge>(data['data']);
    }
    if (dataClassName == 'CityImpact') {
      return deserialize<_i4jng5j8.CityImpact>(data['data']);
    }
    if (dataClassName == 'CommutePlan') {
      return deserialize<_inzpjabo.CommutePlan>(data['data']);
    }
    if (dataClassName == 'Crew') {
      return deserialize<_i3jf2iu1.Crew>(data['data']);
    }
    if (dataClassName == 'Dashboard') {
      return deserialize<_iar7vmfg.Dashboard>(data['data']);
    }
    if (dataClassName == 'Dispute') {
      return deserialize<_i3t9u0j8.Dispute>(data['data']);
    }
    if (dataClassName == 'DisputeStatus') {
      return deserialize<_ix28q5s0.DisputeStatus>(data['data']);
    }
    if (dataClassName == 'DriverCard') {
      return deserialize<_ivb2azbi.DriverCard>(data['data']);
    }
    if (dataClassName == 'DriverProfile') {
      return deserialize<_ikad0745.DriverProfile>(data['data']);
    }
    if (dataClassName == 'EmergencyContact') {
      return deserialize<_ix4iatm0.EmergencyContact>(data['data']);
    }
    if (dataClassName == 'Helpline') {
      return deserialize<_iwv4gkec.Helpline>(data['data']);
    }
    if (dataClassName == 'ImpactStats') {
      return deserialize<_imo0i0bf.ImpactStats>(data['data']);
    }
    if (dataClassName == 'InviteInfo') {
      return deserialize<_iy9p32qd.InviteInfo>(data['data']);
    }
    if (dataClassName == 'JoinRequest') {
      return deserialize<_iky4bv31.JoinRequest>(data['data']);
    }
    if (dataClassName == 'LeaderboardEntry') {
      return deserialize<_ikawkn1p.LeaderboardEntry>(data['data']);
    }
    if (dataClassName == 'LivePoolView') {
      return deserialize<_iyag24vw.LivePoolView>(data['data']);
    }
    if (dataClassName == 'LiveRequest') {
      return deserialize<_ild3p8e7.LiveRequest>(data['data']);
    }
    if (dataClassName == 'MatchResult') {
      return deserialize<_iai9feud.MatchResult>(data['data']);
    }
    if (dataClassName == 'MemberStatus') {
      return deserialize<_iolegqnm.MemberStatus>(data['data']);
    }
    if (dataClassName == 'Nudge') {
      return deserialize<_ii805qkz.Nudge>(data['data']);
    }
    if (dataClassName == 'Org') {
      return deserialize<_i39vs1pn.Org>(data['data']);
    }
    if (dataClassName == 'PlanRole') {
      return deserialize<_idkmmfoz.PlanRole>(data['data']);
    }
    if (dataClassName == 'PlanType') {
      return deserialize<_i0thmm5k.PlanType>(data['data']);
    }
    if (dataClassName == 'PointsEntry') {
      return deserialize<_if2q0175.PointsEntry>(data['data']);
    }
    if (dataClassName == 'PoolUpException') {
      return deserialize<_idr2ezaw.PoolUpException>(data['data']);
    }
    if (dataClassName == 'Quest') {
      return deserialize<_ik9j81j5.Quest>(data['data']);
    }
    if (dataClassName == 'QuestProgress') {
      return deserialize<_ipwrhial.QuestProgress>(data['data']);
    }
    if (dataClassName == 'Redemption') {
      return deserialize<_i0o5iace.Redemption>(data['data']);
    }
    if (dataClassName == 'Reward') {
      return deserialize<_it4ykhj1.Reward>(data['data']);
    }
    if (dataClassName == 'Ride') {
      return deserialize<_igk99k6l.Ride>(data['data']);
    }
    if (dataClassName == 'RideMember') {
      return deserialize<_id0d8094.RideMember>(data['data']);
    }
    if (dataClassName == 'RideStatus') {
      return deserialize<_i68drtv8.RideStatus>(data['data']);
    }
    if (dataClassName == 'RideSummary') {
      return deserialize<_isdt0dzf.RideSummary>(data['data']);
    }
    if (dataClassName == 'Rider') {
      return deserialize<_ip9hsy4o.Rider>(data['data']);
    }
    if (dataClassName == 'RiderBadge') {
      return deserialize<_i7apsmnq.RiderBadge>(data['data']);
    }
    if (dataClassName == 'ScheduledTrip') {
      return deserialize<_ilxjdb94.ScheduledTrip>(data['data']);
    }
    if (dataClassName == 'SosEvent') {
      return deserialize<_i7f2funx.SosEvent>(data['data']);
    }
    if (dataClassName == 'SosResult') {
      return deserialize<_i0g7545w.SosResult>(data['data']);
    }
    if (dataClassName == 'Split') {
      return deserialize<_ixlvpu3w.Split>(data['data']);
    }
    if (dataClassName == 'SplitStatus') {
      return deserialize<_iq9ucdy6.SplitStatus>(data['data']);
    }
    if (dataClassName == 'TransitOption') {
      return deserialize<_igex4vmh.TransitOption>(data['data']);
    }
    if (dataClassName == 'TripRequest') {
      return deserialize<_i34bvq9q.TripRequest>(data['data']);
    }
    if (dataClassName == 'TripSafety') {
      return deserialize<_ijyzq6lb.TripSafety>(data['data']);
    }
    if (dataClassName == 'TripShare') {
      return deserialize<_i7nlz6n7.TripShare>(data['data']);
    }
    if (dataClassName == 'VehicleType') {
      return deserialize<_ipxcwtjv.VehicleType>(data['data']);
    }
    if (dataClassName == 'VoicePrompt') {
      return deserialize<_ifzfmkb5.VoicePrompt>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ifhlu51x.AssistantMessage:
        return _ifhlu51x.AssistantMessage.t;
      case _i55tj3uz.Badge:
        return _i55tj3uz.Badge.t;
      case _inzpjabo.CommutePlan:
        return _inzpjabo.CommutePlan.t;
      case _i3jf2iu1.Crew:
        return _i3jf2iu1.Crew.t;
      case _i3t9u0j8.Dispute:
        return _i3t9u0j8.Dispute.t;
      case _ikad0745.DriverProfile:
        return _ikad0745.DriverProfile.t;
      case _ix4iatm0.EmergencyContact:
        return _ix4iatm0.EmergencyContact.t;
      case _iky4bv31.JoinRequest:
        return _iky4bv31.JoinRequest.t;
      case _ild3p8e7.LiveRequest:
        return _ild3p8e7.LiveRequest.t;
      case _i39vs1pn.Org:
        return _i39vs1pn.Org.t;
      case _if2q0175.PointsEntry:
        return _if2q0175.PointsEntry.t;
      case _ik9j81j5.Quest:
        return _ik9j81j5.Quest.t;
      case _i0o5iace.Redemption:
        return _i0o5iace.Redemption.t;
      case _it4ykhj1.Reward:
        return _it4ykhj1.Reward.t;
      case _igk99k6l.Ride:
        return _igk99k6l.Ride.t;
      case _id0d8094.RideMember:
        return _id0d8094.RideMember.t;
      case _ip9hsy4o.Rider:
        return _ip9hsy4o.Rider.t;
      case _i7apsmnq.RiderBadge:
        return _i7apsmnq.RiderBadge.t;
      case _i7f2funx.SosEvent:
        return _i7f2funx.SosEvent.t;
      case _ixlvpu3w.Split:
        return _ixlvpu3w.Split.t;
      case _i34bvq9q.TripRequest:
        return _i34bvq9q.TripRequest.t;
      case _ijyzq6lb.TripSafety:
        return _ijyzq6lb.TripSafety.t;
      case _i7nlz6n7.TripShare:
        return _i7nlz6n7.TripShare.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'poolup';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
