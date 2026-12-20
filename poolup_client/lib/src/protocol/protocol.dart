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
import 'package:poolup_client/src/protocol/badge.dart' as _ig05wsoj;
import 'package:poolup_client/src/protocol/commute_plan.dart' as _i51d3sal;
import 'package:poolup_client/src/protocol/dispute.dart' as _iijctvkf;
import 'package:poolup_client/src/protocol/emergency_contact.dart' as _i3828ffl;
import 'package:poolup_client/src/protocol/join_request.dart' as _iicwvbtt;
import 'package:poolup_client/src/protocol/leaderboard_entry.dart' as _i140jrf8;
import 'package:poolup_client/src/protocol/live_pool_view.dart' as _ijpzt3rz;
import 'package:poolup_client/src/protocol/match_result.dart' as _ikf5d7f0;
import 'package:poolup_client/src/protocol/org.dart' as _ia2uuooz;
import 'package:poolup_client/src/protocol/points_entry.dart' as _irstatm8;
import 'package:poolup_client/src/protocol/quest_progress.dart' as _icfhm6vc;
import 'package:poolup_client/src/protocol/reward.dart' as _i58v7jrb;
import 'package:poolup_client/src/protocol/ride.dart' as _idum5y8f;
import 'package:poolup_client/src/protocol/ride_member.dart' as _i7ctujkf;
import 'package:poolup_client/src/protocol/ride_summary.dart' as _ipaorojb;
import 'package:poolup_client/src/protocol/rider.dart' as _igizvojt;
import 'package:poolup_client/src/protocol/rider_badge.dart' as _iv480llx;
import 'package:poolup_client/src/protocol/scheduled_trip.dart' as _i62b4vr3;
import 'package:poolup_client/src/protocol/split.dart' as _i593yfo8;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ifhlu51x.AssistantMessage>,
          _isc.getType<_iomb4prw.AssistantReply>,
          _isc.getType<_i55tj3uz.Badge>,
          _isc.getType<_i4jng5j8.CityImpact>,
          _isc.getType<_inzpjabo.CommutePlan>,
          _isc.getType<_i3jf2iu1.Crew>,
          _isc.getType<_iar7vmfg.Dashboard>,
          _isc.getType<_i3t9u0j8.Dispute>,
          _isc.getType<_ix28q5s0.DisputeStatus>,
          _isc.getType<_ivb2azbi.DriverCard>,
          _isc.getType<_ikad0745.DriverProfile>,
          _isc.getType<_ix4iatm0.EmergencyContact>,
          _isc.getType<_iwv4gkec.Helpline>,
          _isc.getType<_imo0i0bf.ImpactStats>,
          _isc.getType<_iy9p32qd.InviteInfo>,
          _isc.getType<_iky4bv31.JoinRequest>,
          _isc.getType<_ikawkn1p.LeaderboardEntry>,
          _isc.getType<_iyag24vw.LivePoolView>,
          _isc.getType<_ild3p8e7.LiveRequest>,
          _isc.getType<_iai9feud.MatchResult>,
          _isc.getType<_iolegqnm.MemberStatus>,
          _isc.getType<_ii805qkz.Nudge>,
          _isc.getType<_i39vs1pn.Org>,
          _isc.getType<_idkmmfoz.PlanRole>,
          _isc.getType<_i0thmm5k.PlanType>,
          _isc.getType<_if2q0175.PointsEntry>,
          _isc.getType<_idr2ezaw.PoolUpException>,
          _isc.getType<_ik9j81j5.Quest>,
          _isc.getType<_ipwrhial.QuestProgress>,
          _isc.getType<_i0o5iace.Redemption>,
          _isc.getType<_it4ykhj1.Reward>,
          _isc.getType<_igk99k6l.Ride>,
          _isc.getType<_id0d8094.RideMember>,
          _isc.getType<_i68drtv8.RideStatus>,
          _isc.getType<_isdt0dzf.RideSummary>,
          _isc.getType<_ip9hsy4o.Rider>,
          _isc.getType<_i7apsmnq.RiderBadge>,
          _isc.getType<_ilxjdb94.ScheduledTrip>,
          _isc.getType<_i7f2funx.SosEvent>,
          _isc.getType<_i0g7545w.SosResult>,
          _isc.getType<_ixlvpu3w.Split>,
          _isc.getType<_iq9ucdy6.SplitStatus>,
          _isc.getType<_igex4vmh.TransitOption>,
          _isc.getType<_i34bvq9q.TripRequest>,
          _isc.getType<_ijyzq6lb.TripSafety>,
          _isc.getType<_i7nlz6n7.TripShare>,
          _isc.getType<_ipxcwtjv.VehicleType>,
          _isc.getType<_ifzfmkb5.VoicePrompt>,
          _isc.getType<_ifhlu51x.AssistantMessage?>,
          _isc.getType<_iomb4prw.AssistantReply?>,
          _isc.getType<_i55tj3uz.Badge?>,
          _isc.getType<_i4jng5j8.CityImpact?>,
          _isc.getType<_inzpjabo.CommutePlan?>,
          _isc.getType<_i3jf2iu1.Crew?>,
          _isc.getType<_iar7vmfg.Dashboard?>,
          _isc.getType<_i3t9u0j8.Dispute?>,
          _isc.getType<_ix28q5s0.DisputeStatus?>,
          _isc.getType<_ivb2azbi.DriverCard?>,
          _isc.getType<_ikad0745.DriverProfile?>,
          _isc.getType<_ix4iatm0.EmergencyContact?>,
          _isc.getType<_iwv4gkec.Helpline?>,
          _isc.getType<_imo0i0bf.ImpactStats?>,
          _isc.getType<_iy9p32qd.InviteInfo?>,
          _isc.getType<_iky4bv31.JoinRequest?>,
          _isc.getType<_ikawkn1p.LeaderboardEntry?>,
          _isc.getType<_iyag24vw.LivePoolView?>,
          _isc.getType<_ild3p8e7.LiveRequest?>,
          _isc.getType<_iai9feud.MatchResult?>,
          _isc.getType<_iolegqnm.MemberStatus?>,
          _isc.getType<_ii805qkz.Nudge?>,
          _isc.getType<_i39vs1pn.Org?>,
          _isc.getType<_idkmmfoz.PlanRole?>,
          _isc.getType<_i0thmm5k.PlanType?>,
          _isc.getType<_if2q0175.PointsEntry?>,
          _isc.getType<_idr2ezaw.PoolUpException?>,
          _isc.getType<_ik9j81j5.Quest?>,
          _isc.getType<_ipwrhial.QuestProgress?>,
          _isc.getType<_i0o5iace.Redemption?>,
          _isc.getType<_it4ykhj1.Reward?>,
          _isc.getType<_igk99k6l.Ride?>,
          _isc.getType<_id0d8094.RideMember?>,
          _isc.getType<_i68drtv8.RideStatus?>,
          _isc.getType<_isdt0dzf.RideSummary?>,
          _isc.getType<_ip9hsy4o.Rider?>,
          _isc.getType<_i7apsmnq.RiderBadge?>,
          _isc.getType<_ilxjdb94.ScheduledTrip?>,
          _isc.getType<_i7f2funx.SosEvent?>,
          _isc.getType<_i0g7545w.SosResult?>,
          _isc.getType<_ixlvpu3w.Split?>,
          _isc.getType<_iq9ucdy6.SplitStatus?>,
          _isc.getType<_igex4vmh.TransitOption?>,
          _isc.getType<_i34bvq9q.TripRequest?>,
          _isc.getType<_ijyzq6lb.TripSafety?>,
          _isc.getType<_i7nlz6n7.TripShare?>,
          _isc.getType<_ipxcwtjv.VehicleType?>,
          _isc.getType<_ifzfmkb5.VoicePrompt?>,
          _isc.getType<List<int>>,
          _isc.getType<List<_ii805qkz.Nudge>>,
          _isc.getType<List<_ipwrhial.QuestProgress>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_igex4vmh.TransitOption>>,
          _isc.getType<List<_i55tj3uz.Badge>>,
          _isc.getType<List<_i34bvq9q.TripRequest>>,
          _isc.getType<List<_ix4iatm0.EmergencyContact>>,
          _isc.getType<List<_iwv4gkec.Helpline>>,
          _isc.getType<List<String>?>,
          _isc.getType<Map<String, double>>,
          _isc.getType<List<_ia2uuooz.Org>>,
          _isc.getType<List<_iicwvbtt.JoinRequest>>,
          _isc.getType<List<_igizvojt.Rider>>,
          _isc.getType<List<_irstatm8.PointsEntry>>,
          _isc.getType<List<_iv480llx.RiderBadge>>,
          _isc.getType<List<_ig05wsoj.Badge>>,
          _isc.getType<List<_icfhm6vc.QuestProgress>>,
          _isc.getType<List<_i140jrf8.LeaderboardEntry>>,
          _isc.getType<List<_i58v7jrb.Reward>>,
          _isc.getType<List<_ijpzt3rz.LivePoolView>>,
          _isc.getType<List<_i593yfo8.Split>>,
          _isc.getType<List<_iijctvkf.Dispute>>,
          _isc.getType<List<_i51d3sal.CommutePlan>>,
          _isc.getType<List<_ikf5d7f0.MatchResult>>,
          _isc.getType<List<_ipaorojb.RideSummary>>,
          _isc.getType<List<_idum5y8f.Ride>>,
          _isc.getType<List<_i7ctujkf.RideMember>>,
          _isc.getType<List<_i3828ffl.EmergencyContact>>,
          _isc.getType<List<_i62b4vr3.ScheduledTrip>>,
        ],
        modules: const [],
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_ifhlu51x.AssistantMessage?>()) {
      return (data != null ? _ifhlu51x.AssistantMessage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iomb4prw.AssistantReply?>()) {
      return (data != null ? _iomb4prw.AssistantReply.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i55tj3uz.Badge?>()) {
      return (data != null ? _i55tj3uz.Badge.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4jng5j8.CityImpact?>()) {
      return (data != null ? _i4jng5j8.CityImpact.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_inzpjabo.CommutePlan?>()) {
      return (data != null ? _inzpjabo.CommutePlan.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3jf2iu1.Crew?>()) {
      return (data != null ? _i3jf2iu1.Crew.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iar7vmfg.Dashboard?>()) {
      return (data != null ? _iar7vmfg.Dashboard.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3t9u0j8.Dispute?>()) {
      return (data != null ? _i3t9u0j8.Dispute.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ix28q5s0.DisputeStatus?>()) {
      return (data != null ? _ix28q5s0.DisputeStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ivb2azbi.DriverCard?>()) {
      return (data != null ? _ivb2azbi.DriverCard.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikad0745.DriverProfile?>()) {
      return (data != null ? _ikad0745.DriverProfile.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ix4iatm0.EmergencyContact?>()) {
      return (data != null ? _ix4iatm0.EmergencyContact.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwv4gkec.Helpline?>()) {
      return (data != null ? _iwv4gkec.Helpline.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imo0i0bf.ImpactStats?>()) {
      return (data != null ? _imo0i0bf.ImpactStats.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iy9p32qd.InviteInfo?>()) {
      return (data != null ? _iy9p32qd.InviteInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iky4bv31.JoinRequest?>()) {
      return (data != null ? _iky4bv31.JoinRequest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikawkn1p.LeaderboardEntry?>()) {
      return (data != null ? _ikawkn1p.LeaderboardEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyag24vw.LivePoolView?>()) {
      return (data != null ? _iyag24vw.LivePoolView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ild3p8e7.LiveRequest?>()) {
      return (data != null ? _ild3p8e7.LiveRequest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iai9feud.MatchResult?>()) {
      return (data != null ? _iai9feud.MatchResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iolegqnm.MemberStatus?>()) {
      return (data != null ? _iolegqnm.MemberStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii805qkz.Nudge?>()) {
      return (data != null ? _ii805qkz.Nudge.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i39vs1pn.Org?>()) {
      return (data != null ? _i39vs1pn.Org.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idkmmfoz.PlanRole?>()) {
      return (data != null ? _idkmmfoz.PlanRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0thmm5k.PlanType?>()) {
      return (data != null ? _i0thmm5k.PlanType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if2q0175.PointsEntry?>()) {
      return (data != null ? _if2q0175.PointsEntry.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idr2ezaw.PoolUpException?>()) {
      return (data != null ? _idr2ezaw.PoolUpException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ik9j81j5.Quest?>()) {
      return (data != null ? _ik9j81j5.Quest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipwrhial.QuestProgress?>()) {
      return (data != null ? _ipwrhial.QuestProgress.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0o5iace.Redemption?>()) {
      return (data != null ? _i0o5iace.Redemption.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it4ykhj1.Reward?>()) {
      return (data != null ? _it4ykhj1.Reward.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igk99k6l.Ride?>()) {
      return (data != null ? _igk99k6l.Ride.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_id0d8094.RideMember?>()) {
      return (data != null ? _id0d8094.RideMember.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i68drtv8.RideStatus?>()) {
      return (data != null ? _i68drtv8.RideStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isdt0dzf.RideSummary?>()) {
      return (data != null ? _isdt0dzf.RideSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ip9hsy4o.Rider?>()) {
      return (data != null ? _ip9hsy4o.Rider.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7apsmnq.RiderBadge?>()) {
      return (data != null ? _i7apsmnq.RiderBadge.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilxjdb94.ScheduledTrip?>()) {
      return (data != null ? _ilxjdb94.ScheduledTrip.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i7f2funx.SosEvent?>()) {
      return (data != null ? _i7f2funx.SosEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0g7545w.SosResult?>()) {
      return (data != null ? _i0g7545w.SosResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixlvpu3w.Split?>()) {
      return (data != null ? _ixlvpu3w.Split.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iq9ucdy6.SplitStatus?>()) {
      return (data != null ? _iq9ucdy6.SplitStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igex4vmh.TransitOption?>()) {
      return (data != null ? _igex4vmh.TransitOption.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i34bvq9q.TripRequest?>()) {
      return (data != null ? _i34bvq9q.TripRequest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijyzq6lb.TripSafety?>()) {
      return (data != null ? _ijyzq6lb.TripSafety.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7nlz6n7.TripShare?>()) {
      return (data != null ? _i7nlz6n7.TripShare.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipxcwtjv.VehicleType?>()) {
      return (data != null ? _ipxcwtjv.VehicleType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifzfmkb5.VoicePrompt?>()) {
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
    if (t == _isc.getType<List<String>?>()) {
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
    if (t == List<_ia2uuooz.Org>) {
      return (data as List).map((e) => deserialize<_ia2uuooz.Org>(e)).toList()
          as T;
    }
    if (t == List<_iicwvbtt.JoinRequest>) {
      return (data as List)
              .map((e) => deserialize<_iicwvbtt.JoinRequest>(e))
              .toList()
          as T;
    }
    if (t == List<_igizvojt.Rider>) {
      return (data as List).map((e) => deserialize<_igizvojt.Rider>(e)).toList()
          as T;
    }
    if (t == List<_irstatm8.PointsEntry>) {
      return (data as List)
              .map((e) => deserialize<_irstatm8.PointsEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_iv480llx.RiderBadge>) {
      return (data as List)
              .map((e) => deserialize<_iv480llx.RiderBadge>(e))
              .toList()
          as T;
    }
    if (t == List<_ig05wsoj.Badge>) {
      return (data as List).map((e) => deserialize<_ig05wsoj.Badge>(e)).toList()
          as T;
    }
    if (t == List<_icfhm6vc.QuestProgress>) {
      return (data as List)
              .map((e) => deserialize<_icfhm6vc.QuestProgress>(e))
              .toList()
          as T;
    }
    if (t == List<_i140jrf8.LeaderboardEntry>) {
      return (data as List)
              .map((e) => deserialize<_i140jrf8.LeaderboardEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i58v7jrb.Reward>) {
      return (data as List)
              .map((e) => deserialize<_i58v7jrb.Reward>(e))
              .toList()
          as T;
    }
    if (t == List<_ijpzt3rz.LivePoolView>) {
      return (data as List)
              .map((e) => deserialize<_ijpzt3rz.LivePoolView>(e))
              .toList()
          as T;
    }
    if (t == List<_i593yfo8.Split>) {
      return (data as List).map((e) => deserialize<_i593yfo8.Split>(e)).toList()
          as T;
    }
    if (t == List<_iijctvkf.Dispute>) {
      return (data as List)
              .map((e) => deserialize<_iijctvkf.Dispute>(e))
              .toList()
          as T;
    }
    if (t == List<_i51d3sal.CommutePlan>) {
      return (data as List)
              .map((e) => deserialize<_i51d3sal.CommutePlan>(e))
              .toList()
          as T;
    }
    if (t == List<_ikf5d7f0.MatchResult>) {
      return (data as List)
              .map((e) => deserialize<_ikf5d7f0.MatchResult>(e))
              .toList()
          as T;
    }
    if (t == List<_ipaorojb.RideSummary>) {
      return (data as List)
              .map((e) => deserialize<_ipaorojb.RideSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_idum5y8f.Ride>) {
      return (data as List).map((e) => deserialize<_idum5y8f.Ride>(e)).toList()
          as T;
    }
    if (t == List<_i7ctujkf.RideMember>) {
      return (data as List)
              .map((e) => deserialize<_i7ctujkf.RideMember>(e))
              .toList()
          as T;
    }
    if (t == List<_i3828ffl.EmergencyContact>) {
      return (data as List)
              .map((e) => deserialize<_i3828ffl.EmergencyContact>(e))
              .toList()
          as T;
    }
    if (t == List<_i62b4vr3.ScheduledTrip>) {
      return (data as List)
              .map((e) => deserialize<_i62b4vr3.ScheduledTrip>(e))
              .toList()
          as T;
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
    return super.deserializeByClassName(data);
  }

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
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
