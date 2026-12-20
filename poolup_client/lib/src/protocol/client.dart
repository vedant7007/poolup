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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:poolup_client/src/protocol/assistant_reply.dart' as _i2x3mycy;
import 'package:poolup_client/src/protocol/badge.dart' as _ig05wsoj;
import 'package:poolup_client/src/protocol/city_impact.dart' as _i0x47m2z;
import 'package:poolup_client/src/protocol/commute_plan.dart' as _i51d3sal;
import 'package:poolup_client/src/protocol/crew.dart' as _igshvjrx;
import 'package:poolup_client/src/protocol/dashboard.dart' as _ir1tm3cq;
import 'package:poolup_client/src/protocol/dispute.dart' as _iijctvkf;
import 'package:poolup_client/src/protocol/driver_card.dart' as _i9ky0jb5;
import 'package:poolup_client/src/protocol/driver_profile.dart' as _i6v189m3;
import 'package:poolup_client/src/protocol/emergency_contact.dart' as _i3828ffl;
import 'package:poolup_client/src/protocol/impact_stats.dart' as _ike5dra3;
import 'package:poolup_client/src/protocol/invite_info.dart' as _itckfs0h;
import 'package:poolup_client/src/protocol/join_request.dart' as _iicwvbtt;
import 'package:poolup_client/src/protocol/leaderboard_entry.dart' as _i140jrf8;
import 'package:poolup_client/src/protocol/live_pool_view.dart' as _ijpzt3rz;
import 'package:poolup_client/src/protocol/live_request.dart' as _ikh1sggp;
import 'package:poolup_client/src/protocol/match_result.dart' as _ikf5d7f0;
import 'package:poolup_client/src/protocol/org.dart' as _ia2uuooz;
import 'package:poolup_client/src/protocol/points_entry.dart' as _irstatm8;
import 'package:poolup_client/src/protocol/quest_progress.dart' as _icfhm6vc;
import 'package:poolup_client/src/protocol/redemption.dart' as _i4t2yxma;
import 'package:poolup_client/src/protocol/reward.dart' as _i58v7jrb;
import 'package:poolup_client/src/protocol/ride.dart' as _idum5y8f;
import 'package:poolup_client/src/protocol/ride_member.dart' as _i7ctujkf;
import 'package:poolup_client/src/protocol/ride_summary.dart' as _ipaorojb;
import 'package:poolup_client/src/protocol/rider.dart' as _igizvojt;
import 'package:poolup_client/src/protocol/rider_badge.dart' as _iv480llx;
import 'package:poolup_client/src/protocol/scheduled_trip.dart' as _i62b4vr3;
import 'package:poolup_client/src/protocol/sos_result.dart' as _izrxo454;
import 'package:poolup_client/src/protocol/split.dart' as _i593yfo8;
import 'package:poolup_client/src/protocol/trip_request.dart' as _i8nvtaal;
import 'package:poolup_client/src/protocol/trip_safety.dart' as _iu5y5ttf;
import 'package:poolup_client/src/protocol/trip_share.dart' as _i8ud1nmd;
import 'package:poolup_client/src/protocol/vehicle_type.dart' as _ik1qp4d9;
import 'package:poolup_client/src/protocol/voice_prompt.dart' as _iw0ry7qo;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Demo admin tools: reload the Hyderabad demo data and read KPIs.
/// {@category Endpoint}
class EndpointAdmin extends _isc.EndpointRef {
  EndpointAdmin(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'admin';

  /// Wipes every PoolUp table and loads the demo data.
  _ida.Future<bool> seed() => caller.callServerEndpoint<bool>(
    'admin',
    'seed',
    {},
  );

  /// rides, activeRiders, noShowRate, settlementRate, co2SavedKg,
  /// moneySaved.
  _ida.Future<Map<String, double>> metrics() =>
      caller.callServerEndpoint<Map<String, double>>(
        'admin',
        'metrics',
        {},
      );
}

/// Conversational assistant for the app (voice and text).
/// {@category Endpoint}
class EndpointAssistant extends _isc.EndpointRef {
  EndpointAssistant(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'assistant';

  _ida.Future<_i2x3mycy.AssistantReply> chat(
    int riderId,
    String text,
    String language,
    double? lat,
    double? lng,
  ) => caller.callServerEndpoint<_i2x3mycy.AssistantReply>(
    'assistant',
    'chat',
    {
      'riderId': riderId,
      'text': text,
      'language': language,
      'lat': lat,
      'lng': lng,
    },
  );

  /// Clears the app conversation (new chat).
  _ida.Future<void> reset(int riderId) => caller.callServerEndpoint<void>(
    'assistant',
    'reset',
    {'riderId': riderId},
  );

  /// Natural Indian-language voice for [text] (Gnani Timbre TTS).
  /// Returns base64 WAV, or an empty string when unavailable so the app
  /// falls back to the device voice.
  _ida.Future<String> speak(
    String text,
    String language,
  ) => caller.callServerEndpoint<String>(
    'assistant',
    'speak',
    {
      'text': text,
      'language': language,
    },
  );

  /// Transcribes a short recording (max 30 s) with Gnani Prisma STT.
  /// Returns the transcript, or an empty string on failure.
  _ida.Future<String> listen(
    String audioBase64,
    String mimeType,
    String language,
  ) => caller.callServerEndpoint<String>(
    'assistant',
    'listen',
    {
      'audioBase64': audioBase64,
      'mimeType': mimeType,
      'language': language,
    },
  );
}

/// Demo phone login, sign-up, org verification and profile edits.
/// {@category Endpoint}
class EndpointAuth extends _isc.EndpointRef {
  EndpointAuth(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'auth';

  /// Demo: no SMS is sent, the OTP is always [Rules.demoOtp].
  _ida.Future<bool> requestOtp(String phone) => caller.callServerEndpoint<bool>(
    'auth',
    'requestOtp',
    {'phone': phone},
  );

  /// Returns the existing rider, or null when the phone is new.
  _ida.Future<_igizvojt.Rider?> verifyOtp(
    String phone,
    String otp,
  ) => caller.callServerEndpoint<_igizvojt.Rider?>(
    'auth',
    'verifyOtp',
    {
      'phone': phone,
      'otp': otp,
    },
  );

  _ida.Future<_igizvojt.Rider> register(
    String phone,
    String name,
    int? orgId,
    _ik1qp4d9.VehicleType vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? referralCode,
  ) => caller.callServerEndpoint<_igizvojt.Rider>(
    'auth',
    'register',
    {
      'phone': phone,
      'name': name,
      'orgId': orgId,
      'vehicle': vehicle,
      'mileageKmpl': mileageKmpl,
      'upiVpa': upiVpa,
      'referralCode': referralCode,
    },
  );

  _ida.Future<List<_ia2uuooz.Org>> listOrgs() =>
      caller.callServerEndpoint<List<_ia2uuooz.Org>>(
        'auth',
        'listOrgs',
        {},
      );

  /// Marks the rider's org as verified when the email domain matches.
  _ida.Future<_igizvojt.Rider> verifyOrgEmail(
    int riderId,
    String email,
  ) => caller.callServerEndpoint<_igizvojt.Rider>(
    'auth',
    'verifyOrgEmail',
    {
      'riderId': riderId,
      'email': email,
    },
  );

  /// Updates only the fields a rider may edit. Points, streaks,
  /// reliability and impact stats are never taken from the client.
  _ida.Future<_igizvojt.Rider> updateProfile(_igizvojt.Rider rider) =>
      caller.callServerEndpoint<_igizvojt.Rider>(
        'auth',
        'updateProfile',
        {'rider': rider},
      );

  _ida.Future<_igizvojt.Rider> getRider(int riderId) =>
      caller.callServerEndpoint<_igizvojt.Rider>(
        'auth',
        'getRider',
        {'riderId': riderId},
      );

  _ida.Future<_ia2uuooz.Org> getOrg(int orgId) =>
      caller.callServerEndpoint<_ia2uuooz.Org>(
        'auth',
        'getOrg',
        {'orgId': orgId},
      );
}

/// A crew is one driver's offering plan plus the riders who joined it.
/// {@category Endpoint}
class EndpointCrew extends _isc.EndpointRef {
  EndpointCrew(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'crew';

  /// Creates the crew for the driver's offering plan, or returns the
  /// active crew that already exists for that plan.
  _ida.Future<_igshvjrx.Crew> createCrew(
    int driverId,
    int planId,
    String? name,
  ) => caller.callServerEndpoint<_igshvjrx.Crew>(
    'crew',
    'createCrew',
    {
      'driverId': driverId,
      'planId': planId,
      'name': name,
    },
  );

  _ida.Future<_iicwvbtt.JoinRequest> requestJoin(
    int crewId,
    int riderId,
    int planId,
  ) => caller.callServerEndpoint<_iicwvbtt.JoinRequest>(
    'crew',
    'requestJoin',
    {
      'crewId': crewId,
      'riderId': riderId,
      'planId': planId,
    },
  );

  /// Pending requests for every active crew the rider drives.
  _ida.Future<List<_iicwvbtt.JoinRequest>> pendingRequests(int driverId) =>
      caller.callServerEndpoint<List<_iicwvbtt.JoinRequest>>(
        'crew',
        'pendingRequests',
        {'driverId': driverId},
      );

  _ida.Future<_iicwvbtt.JoinRequest> respond(
    int requestId,
    bool accept,
  ) => caller.callServerEndpoint<_iicwvbtt.JoinRequest>(
    'crew',
    'respond',
    {
      'requestId': requestId,
      'accept': accept,
    },
  );

  /// The rider's active crew, as driver first, else as member.
  _ida.Future<_igshvjrx.Crew?> myCrew(int riderId) =>
      caller.callServerEndpoint<_igshvjrx.Crew?>(
        'crew',
        'myCrew',
        {'riderId': riderId},
      );

  /// Driver first, then members, with phones masked.
  _ida.Future<List<_igizvojt.Rider>> crewMembers(int crewId) =>
      caller.callServerEndpoint<List<_igizvojt.Rider>>(
        'crew',
        'crewMembers',
        {'crewId': crewId},
      );

  /// A member leaves; if the driver leaves, the crew closes.
  _ida.Future<bool> leaveCrew(
    int crewId,
    int riderId,
  ) => caller.callServerEndpoint<bool>(
    'crew',
    'leaveCrew',
    {
      'crewId': crewId,
      'riderId': riderId,
    },
  );

  _ida.Future<_igshvjrx.Crew> getCrew(int crewId) =>
      caller.callServerEndpoint<_igshvjrx.Crew>(
        'crew',
        'getCrew',
        {'crewId': crewId},
      );
}

/// PoolPoints, badges, quests, leaderboards, rewards and impact
/// (PRD 6.8 and 6.9).
/// {@category Endpoint}
class EndpointGame extends _isc.EndpointRef {
  EndpointGame(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'game';

  /// Points ledger, newest first, at most 100 rows.
  _ida.Future<List<_irstatm8.PointsEntry>> points(int riderId) =>
      caller.callServerEndpoint<List<_irstatm8.PointsEntry>>(
        'game',
        'points',
        {'riderId': riderId},
      );

  _ida.Future<List<_iv480llx.RiderBadge>> badges(int riderId) =>
      caller.callServerEndpoint<List<_iv480llx.RiderBadge>>(
        'game',
        'badges',
        {'riderId': riderId},
      );

  _ida.Future<List<_ig05wsoj.Badge>> allBadges() =>
      caller.callServerEndpoint<List<_ig05wsoj.Badge>>(
        'game',
        'allBadges',
        {},
      );

  _ida.Future<List<_icfhm6vc.QuestProgress>> quests(int riderId) =>
      caller.callServerEndpoint<List<_icfhm6vc.QuestProgress>>(
        'game',
        'quests',
        {'riderId': riderId},
      );

  /// scope: orgs | myOrg | crews | city. Unknown scopes throw.
  _ida.Future<List<_i140jrf8.LeaderboardEntry>> leaderboard(
    String scope,
    int riderId,
  ) => caller.callServerEndpoint<List<_i140jrf8.LeaderboardEntry>>(
    'game',
    'leaderboard',
    {
      'scope': scope,
      'riderId': riderId,
    },
  );

  _ida.Future<List<_i58v7jrb.Reward>> rewards() =>
      caller.callServerEndpoint<List<_i58v7jrb.Reward>>(
        'game',
        'rewards',
        {},
      );

  _ida.Future<_i4t2yxma.Redemption> redeem(
    int riderId,
    int rewardId,
  ) => caller.callServerEndpoint<_i4t2yxma.Redemption>(
    'game',
    'redeem',
    {
      'riderId': riderId,
      'rewardId': rewardId,
    },
  );

  _ida.Future<_ike5dra3.ImpactStats> impact(int riderId) =>
      caller.callServerEndpoint<_ike5dra3.ImpactStats>(
        'game',
        'impact',
        {'riderId': riderId},
      );

  _ida.Future<_ike5dra3.ImpactStats> orgImpact(int orgId) =>
      caller.callServerEndpoint<_ike5dra3.ImpactStats>(
        'game',
        'orgImpact',
        {'orgId': orgId},
      );

  _ida.Future<int> referralStats(int riderId) => caller.callServerEndpoint<int>(
    'game',
    'referralStats',
    {'riderId': riderId},
  );

  /// City-wide impact: ₹ saved, CO₂ cut, car trips avoided, cars off the
  /// road per day, tree equivalent. Public, no rider needed.
  _ida.Future<_i0x47m2z.CityImpact> cityImpact() =>
      caller.callServerEndpoint<_i0x47m2z.CityImpact>(
        'game',
        'cityImpact',
        {},
      );
}

/// Live pool: "I missed my bus, is anyone driving my way now?"
/// {@category Endpoint}
class EndpointLive extends _isc.EndpointRef {
  EndpointLive(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'live';

  /// Posts a live request valid for 20 minutes. A rider has at most one
  /// open request; posting again replaces the old one.
  _ida.Future<_ijpzt3rz.LivePoolView> requestNow(
    int riderId,
    String fromLabel,
    double fromLat,
    double fromLng,
    String toLabel,
    double toLat,
    double toLng,
  ) => caller.callServerEndpoint<_ijpzt3rz.LivePoolView>(
    'live',
    'requestNow',
    {
      'riderId': riderId,
      'fromLabel': fromLabel,
      'fromLat': fromLat,
      'fromLng': fromLng,
      'toLabel': toLabel,
      'toLat': toLat,
      'toLng': toLng,
    },
  );

  /// Rider polls this every few seconds.
  _ida.Future<_ijpzt3rz.LivePoolView> status(
    int riderId,
    int requestId,
  ) => caller.callServerEndpoint<_ijpzt3rz.LivePoolView>(
    'live',
    'status',
    {
      'riderId': riderId,
      'requestId': requestId,
    },
  );

  /// The rider's latest live request from the last hour, if any.
  _ida.Future<_ijpzt3rz.LivePoolView?> current(int riderId) =>
      caller.callServerEndpoint<_ijpzt3rz.LivePoolView?>(
        'live',
        'current',
        {'riderId': riderId},
      );

  _ida.Future<_ijpzt3rz.LivePoolView> cancel(
    int riderId,
    int requestId,
  ) => caller.callServerEndpoint<_ijpzt3rz.LivePoolView>(
    'live',
    'cancel',
    {
      'riderId': riderId,
      'requestId': requestId,
    },
  );

  /// Driver: switch "driving now" on for 60 minutes, or off. While on,
  /// live requests along any of the driver's offering routes show up.
  _ida.Future<_i6v189m3.DriverProfile> setDrivingNow(
    int driverId,
    bool on,
  ) => caller.callServerEndpoint<_i6v189m3.DriverProfile>(
    'live',
    'setDrivingNow',
    {
      'driverId': driverId,
      'on': on,
    },
  );

  /// Driver: open live requests this driver can take right now.
  _ida.Future<List<_ijpzt3rz.LivePoolView>> openForDriver(int driverId) =>
      caller.callServerEndpoint<List<_ijpzt3rz.LivePoolView>>(
        'live',
        'openForDriver',
        {'driverId': driverId},
      );

  /// Driver accepts. First accept wins: the update only succeeds while the
  /// request is still searching and unexpired, in one SQL statement.
  _ida.Future<_ijpzt3rz.LivePoolView> accept(
    int driverId,
    int requestId,
  ) => caller.callServerEndpoint<_ijpzt3rz.LivePoolView>(
    'live',
    'accept',
    {
      'driverId': driverId,
      'requestId': requestId,
    },
  );

  /// The driver's accepted live trip from the last 2 hours, if any, with
  /// the rider's card, so the driver sees who to pick up and where.
  _ida.Future<_ijpzt3rz.LivePoolView?> driving(int driverId) =>
      caller.callServerEndpoint<_ijpzt3rz.LivePoolView?>(
        'live',
        'driving',
        {'driverId': driverId},
      );

  /// Driver (or rider) marks the live trip done. Ends sharing.
  _ida.Future<_ikh1sggp.LiveRequest> complete(
    int riderId,
    int requestId,
  ) => caller.callServerEndpoint<_ikh1sggp.LiveRequest>(
    'live',
    'complete',
    {
      'riderId': riderId,
      'requestId': requestId,
    },
  );

  /// Rider rates the driver after a live trip (1 to 5).
  _ida.Future<_i9ky0jb5.DriverCard> rateDriver(
    int riderId,
    int requestId,
    int stars,
  ) => caller.callServerEndpoint<_i9ky0jb5.DriverCard>(
    'live',
    'rateDriver',
    {
      'riderId': riderId,
      'requestId': requestId,
      'stars': stars,
    },
  );
}

/// Splits, "I paid" / "received" confirmation and disputes (PRD 6.6).
/// {@category Endpoint}
class EndpointPayment extends _isc.EndpointRef {
  EndpointPayment(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'payment';

  /// Every split where the rider is the payer or the payee, newest first.
  _ida.Future<List<_i593yfo8.Split>> mySplits(int riderId) =>
      caller.callServerEndpoint<List<_i593yfo8.Split>>(
        'payment',
        'mySplits',
        {'riderId': riderId},
      );

  /// The payer says they paid. unpaid → paidClaimed.
  _ida.Future<_i593yfo8.Split> markPaid(
    int splitId,
    int riderId,
  ) => caller.callServerEndpoint<_i593yfo8.Split>(
    'payment',
    'markPaid',
    {
      'splitId': splitId,
      'riderId': riderId,
    },
  );

  /// The driver confirms the money arrived. unpaid / paidClaimed → settled.
  _ida.Future<_i593yfo8.Split> confirmReceived(
    int splitId,
    int driverId,
  ) => caller.callServerEndpoint<_i593yfo8.Split>(
    'payment',
    'confirmReceived',
    {
      'splitId': splitId,
      'driverId': driverId,
    },
  );

  _ida.Future<_iijctvkf.Dispute> raiseDispute(
    int splitId,
    int riderId,
    String reason,
    String? note,
  ) => caller.callServerEndpoint<_iijctvkf.Dispute>(
    'payment',
    'raiseDispute',
    {
      'splitId': splitId,
      'riderId': riderId,
      'reason': reason,
      'note': note,
    },
  );

  /// Accept recalculates the split (see [Payments.resolvedAmount]);
  /// reject puts the split back to unpaid.
  _ida.Future<_iijctvkf.Dispute> respondDispute(
    int disputeId,
    bool accept,
    String? resolution,
  ) => caller.callServerEndpoint<_iijctvkf.Dispute>(
    'payment',
    'respondDispute',
    {
      'disputeId': disputeId,
      'accept': accept,
      'resolution': resolution,
    },
  );

  /// Disputes I raised, plus disputes on splits where I am payer or payee.
  _ida.Future<List<_iijctvkf.Dispute>> myDisputes(int riderId) =>
      caller.callServerEndpoint<List<_iijctvkf.Dispute>>(
        'payment',
        'myDisputes',
        {'riderId': riderId},
      );

  _ida.Future<_i593yfo8.Split> getSplit(int splitId) =>
      caller.callServerEndpoint<_i593yfo8.Split>(
        'payment',
        'getSplit',
        {'splitId': splitId},
      );
}

/// Commute plans (offer or seek a seat) and matching.
/// {@category Endpoint}
class EndpointPlan extends _isc.EndpointRef {
  EndpointPlan(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'plan';

  /// Inserts a new plan, or updates it when [plan.id] is set and owned by
  /// the same rider. The server computes distanceKm.
  _ida.Future<_i51d3sal.CommutePlan> savePlan(_i51d3sal.CommutePlan plan) =>
      caller.callServerEndpoint<_i51d3sal.CommutePlan>(
        'plan',
        'savePlan',
        {'plan': plan},
      );

  /// The rider's active plans.
  _ida.Future<List<_i51d3sal.CommutePlan>> myPlans(int riderId) =>
      caller.callServerEndpoint<List<_i51d3sal.CommutePlan>>(
        'plan',
        'myPlans',
        {'riderId': riderId},
      );

  /// Soft delete: the plan stops matching but history keeps it.
  _ida.Future<bool> deletePlan(int planId) => caller.callServerEndpoint<bool>(
    'plan',
    'deletePlan',
    {'planId': planId},
  );

  /// Best matches first, at most 20.
  _ida.Future<List<_ikf5d7f0.MatchResult>> findMatches(int planId) =>
      caller.callServerEndpoint<List<_ikf5d7f0.MatchResult>>(
        'plan',
        'findMatches',
        {'planId': planId},
      );
}

/// Daily rides, check-in, completion and the home dashboard.
/// See docs/API_CONTRACT.md, RideEndpoint.
/// {@category Endpoint}
class EndpointRide extends _isc.EndpointRef {
  EndpointRide(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'ride';

  /// Home screen in one call.
  _ida.Future<_ir1tm3cq.Dashboard> dashboard(int riderId) =>
      caller.callServerEndpoint<_ir1tm3cq.Dashboard>(
        'ride',
        'dashboard',
        {'riderId': riderId},
      );

  /// Finds or creates today's ride for the crew, with a new PIN.
  _ida.Future<_idum5y8f.Ride> todayRide(int crewId) =>
      caller.callServerEndpoint<_idum5y8f.Ride>(
        'ride',
        'todayRide',
        {'crewId': crewId},
      );

  /// "I'm in for tomorrow" (or not), from the app or the voice agent.
  _ida.Future<_i7ctujkf.RideMember> confirmTomorrow(
    int riderId,
    bool coming,
    String via,
  ) => caller.callServerEndpoint<_i7ctujkf.RideMember>(
    'ride',
    'confirmTomorrow',
    {
      'riderId': riderId,
      'coming': coming,
      'via': via,
    },
  );

  /// Driver starts the ride.
  _ida.Future<_idum5y8f.Ride> startRide(
    int rideId,
    int driverId,
  ) => caller.callServerEndpoint<_idum5y8f.Ride>(
    'ride',
    'startRide',
    {
      'rideId': rideId,
      'driverId': driverId,
    },
  );

  /// Rider checks in with the driver's 4-digit PIN.
  _ida.Future<_i7ctujkf.RideMember> checkIn(
    int rideId,
    int riderId,
    String pin,
  ) => caller.callServerEndpoint<_i7ctujkf.RideMember>(
    'ride',
    'checkIn',
    {
      'rideId': rideId,
      'riderId': riderId,
      'pin': pin,
    },
  );

  /// Driver completes the ride: split, points, streaks, badges, impact.
  _ida.Future<List<_ipaorojb.RideSummary>> completeRide(
    int rideId,
    int driverId,
    double tollCost,
    double detourKm,
  ) => caller.callServerEndpoint<List<_ipaorojb.RideSummary>>(
    'ride',
    'completeRide',
    {
      'rideId': rideId,
      'driverId': driverId,
      'tollCost': tollCost,
      'detourKm': detourKm,
    },
  );

  /// Cancel (rider or driver). Applies the penalty and returns backups.
  _ida.Future<List<_ikf5d7f0.MatchResult>> cancel(
    int rideId,
    int riderId,
  ) => caller.callServerEndpoint<List<_ikf5d7f0.MatchResult>>(
    'ride',
    'cancel',
    {
      'rideId': rideId,
      'riderId': riderId,
    },
  );

  /// Driver marks a member as a no-show.
  _ida.Future<_i7ctujkf.RideMember> markNoShow(
    int rideId,
    int riderId,
    int driverId,
  ) => caller.callServerEndpoint<_i7ctujkf.RideMember>(
    'ride',
    'markNoShow',
    {
      'rideId': rideId,
      'riderId': riderId,
      'driverId': driverId,
    },
  );

  /// Rides of every crew the rider drives or belongs to, newest first.
  _ida.Future<List<_idum5y8f.Ride>> history(int riderId) =>
      caller.callServerEndpoint<List<_idum5y8f.Ride>>(
        'ride',
        'history',
        {'riderId': riderId},
      );

  _ida.Future<_idum5y8f.Ride> getRide(int rideId) =>
      caller.callServerEndpoint<_idum5y8f.Ride>(
        'ride',
        'getRide',
        {'rideId': rideId},
      );

  /// Members of a ride with their live status.
  _ida.Future<List<_i7ctujkf.RideMember>> members(int rideId) =>
      caller.callServerEndpoint<List<_i7ctujkf.RideMember>>(
        'ride',
        'members',
        {'rideId': rideId},
      );
}

/// Safety: SOS, emergency contacts, live trip share, speed pings, driver
/// cards and the invite screen.
/// {@category Endpoint}
class EndpointSafety extends _isc.EndpointRef {
  EndpointSafety(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'safety';

  _ida.Future<List<_i3828ffl.EmergencyContact>> contacts(int riderId) =>
      caller.callServerEndpoint<List<_i3828ffl.EmergencyContact>>(
        'safety',
        'contacts',
        {'riderId': riderId},
      );

  /// Adds an emergency contact. At most 3 per rider; same phone twice is
  /// rejected.
  _ida.Future<List<_i3828ffl.EmergencyContact>> addContact(
    int riderId,
    String name,
    String phone,
    String? relation,
  ) => caller.callServerEndpoint<List<_i3828ffl.EmergencyContact>>(
    'safety',
    'addContact',
    {
      'riderId': riderId,
      'name': name,
      'phone': phone,
      'relation': relation,
    },
  );

  _ida.Future<List<_i3828ffl.EmergencyContact>> removeContact(
    int riderId,
    int contactId,
  ) => caller.callServerEndpoint<List<_i3828ffl.EmergencyContact>>(
    'safety',
    'removeContact',
    {
      'riderId': riderId,
      'contactId': contactId,
    },
  );

  /// SOS on a trip ("ride:ID" or "live:ID"). Records the event, flags the
  /// trip, makes sure a share link exists, and returns who to call. The
  /// app shows call buttons; it never dials by itself.
  _ida.Future<_izrxo454.SosResult> sos(
    int riderId,
    String tripKey,
    double lat,
    double lng,
  ) => caller.callServerEndpoint<_izrxo454.SosResult>(
    'safety',
    'sos',
    {
      'riderId': riderId,
      'tripKey': tripKey,
      'lat': lat,
      'lng': lng,
    },
  );

  /// Share link token for a live trip. The plain JSON view is served at
  /// GET /share?token=... and stops working when the trip ends.
  _ida.Future<_i8ud1nmd.TripShare> shareTrip(
    int riderId,
    String tripKey,
  ) => caller.callServerEndpoint<_i8ud1nmd.TripShare>(
    'safety',
    'shareTrip',
    {
      'riderId': riderId,
      'tripKey': tripKey,
    },
  );

  _ida.Future<void> stopShare(
    int riderId,
    String token,
  ) => caller.callServerEndpoint<void>(
    'safety',
    'stopShare',
    {
      'riderId': riderId,
      'token': token,
    },
  );

  /// Driver app sends position and speed every few seconds. Over 80 km/h
  /// for more than 10 s counts as one overspeed event and lowers the
  /// driver's safety score.
  _ida.Future<_iu5y5ttf.TripSafety> ping(
    int driverId,
    String tripKey,
    double lat,
    double lng,
    double speedKmh,
  ) => caller.callServerEndpoint<_iu5y5ttf.TripSafety>(
    'safety',
    'ping',
    {
      'driverId': driverId,
      'tripKey': tripKey,
      'lat': lat,
      'lng': lng,
      'speedKmh': speedKmh,
    },
  );

  /// Current safety state of a trip (for the rider screen).
  _ida.Future<_iu5y5ttf.TripSafety?> tripSafety(
    int riderId,
    String tripKey,
  ) => caller.callServerEndpoint<_iu5y5ttf.TripSafety?>(
    'safety',
    'tripSafety',
    {
      'riderId': riderId,
      'tripKey': tripKey,
    },
  );

  _ida.Future<_i9ky0jb5.DriverCard> driverCard(int driverId) =>
      caller.callServerEndpoint<_i9ky0jb5.DriverCard>(
        'safety',
        'driverCard',
        {'driverId': driverId},
      );

  /// Invite screen: referral code, share text and progress. Rewards are
  /// PoolPoints for both people, never cash.
  _ida.Future<_itckfs0h.InviteInfo> invite(int riderId) =>
      caller.callServerEndpoint<_itckfs0h.InviteInfo>(
        'safety',
        'invite',
        {'riderId': riderId},
      );
}

/// Scheduled pooling: one-time future trips ("Sat 6 PM, Kompally to the
/// airport") as a rider seeking a seat or a driver offering seats.
/// {@category Endpoint}
class EndpointSchedule extends _isc.EndpointRef {
  EndpointSchedule(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'schedule';

  /// Saves a one-time trip. The server forces the plan type and checks
  /// the date is today (IST) or up to 30 days ahead.
  _ida.Future<_i51d3sal.CommutePlan> saveTrip(_i51d3sal.CommutePlan plan) =>
      caller.callServerEndpoint<_i51d3sal.CommutePlan>(
        'schedule',
        'saveTrip',
        {'plan': plan},
      );

  /// The rider's upcoming trips, soonest first, with their seat requests.
  _ida.Future<List<_i62b4vr3.ScheduledTrip>> upcoming(int riderId) =>
      caller.callServerEndpoint<List<_i62b4vr3.ScheduledTrip>>(
        'schedule',
        'upcoming',
        {'riderId': riderId},
      );

  /// Matching trips on the same date: 3 km pickup and drop, overlapping
  /// time windows, safety filters, and only drivers with a free seat.
  _ida.Future<List<_ikf5d7f0.MatchResult>> matches(int planId) =>
      caller.callServerEndpoint<List<_ikf5d7f0.MatchResult>>(
        'schedule',
        'matches',
        {'planId': planId},
      );

  /// Asks to pair [myPlanId] with [theirPlanId] (either role).
  _ida.Future<_i8nvtaal.TripRequest> requestSeat(
    int riderId,
    int myPlanId,
    int theirPlanId,
  ) => caller.callServerEndpoint<_i8nvtaal.TripRequest>(
    'schedule',
    'requestSeat',
    {
      'riderId': riderId,
      'myPlanId': myPlanId,
      'theirPlanId': theirPlanId,
    },
  );

  /// The owner of the requested trip accepts or declines.
  _ida.Future<_i8nvtaal.TripRequest> respond(
    int riderId,
    int requestId,
    bool accept,
  ) => caller.callServerEndpoint<_i8nvtaal.TripRequest>(
    'schedule',
    'respond',
    {
      'riderId': riderId,
      'requestId': requestId,
      'accept': accept,
    },
  );

  /// Cancels the rider's trip and every open request on it.
  _ida.Future<bool> cancelTrip(
    int riderId,
    int planId,
  ) => caller.callServerEndpoint<bool>(
    'schedule',
    'cancelTrip',
    {
      'riderId': riderId,
      'planId': planId,
    },
  );
}

/// Gnani.ai voice agent integration (PRD 6.11). The same logic is also
/// exposed as a plain JSON webhook at POST /voice/confirm and
/// GET /voice/reminders (see web/routes/voice_webhook_route.dart).
/// {@category Endpoint}
class EndpointVoice extends _isc.EndpointRef {
  EndpointVoice(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'voice';

  /// Riders (drivers and members) to call tonight about tomorrow's ride.
  ///
  /// Phones are masked here because this endpoint is public. The voice
  /// agent gets real numbers from GET /voice/reminders, which is protected
  /// by the gnaniWebhookSecret header when that secret is set.
  _ida.Future<List<_igizvojt.Rider>> remindersForTomorrow() =>
      caller.callServerEndpoint<List<_igizvojt.Rider>>(
        'voice',
        'remindersForTomorrow',
        {},
      );

  /// In-app voice reminder: the text the app speaks with the phone's own
  /// text-to-speech (no Gnani credits used). language: en, hi or te.
  _ida.Future<_iw0ry7qo.VoicePrompt> reminderScript(
    int riderId,
    String language,
  ) => caller.callServerEndpoint<_iw0ry7qo.VoicePrompt>(
    'voice',
    'reminderScript',
    {
      'riderId': riderId,
      'language': language,
    },
  );

  /// Applies a spoken yes / no (English, Hindi or Telugu) to tomorrow's
  /// ride with confirmedVia 'voice'. Returns true if the answer was
  /// understood and applied.
  _ida.Future<bool> confirm(
    String phone,
    String answer,
  ) => caller.callServerEndpoint<bool>(
    'voice',
    'confirm',
    {
      'phone': phone,
      'answer': answer,
    },
  );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointAdmin admin = EndpointAdmin(this);

  late final EndpointAssistant assistant = EndpointAssistant(this);

  late final EndpointAuth auth = EndpointAuth(this);

  late final EndpointCrew crew = EndpointCrew(this);

  late final EndpointGame game = EndpointGame(this);

  late final EndpointLive live = EndpointLive(this);

  late final EndpointPayment payment = EndpointPayment(this);

  late final EndpointPlan plan = EndpointPlan(this);

  late final EndpointRide ride = EndpointRide(this);

  late final EndpointSafety safety = EndpointSafety(this);

  late final EndpointSchedule schedule = EndpointSchedule(this);

  late final EndpointVoice voice = EndpointVoice(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'admin': admin,
    'assistant': assistant,
    'auth': auth,
    'crew': crew,
    'game': game,
    'live': live,
    'payment': payment,
    'plan': plan,
    'ride': ride,
    'safety': safety,
    'schedule': schedule,
    'voice': voice,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
