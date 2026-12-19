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
import 'package:poolup_client/src/protocol/badge.dart' as _ig05wsoj;
import 'package:poolup_client/src/protocol/dispute.dart' as _iijctvkf;
import 'package:poolup_client/src/protocol/impact_stats.dart' as _ike5dra3;
import 'package:poolup_client/src/protocol/leaderboard_entry.dart' as _i140jrf8;
import 'package:poolup_client/src/protocol/points_entry.dart' as _irstatm8;
import 'package:poolup_client/src/protocol/quest_progress.dart' as _icfhm6vc;
import 'package:poolup_client/src/protocol/redemption.dart' as _i4t2yxma;
import 'package:poolup_client/src/protocol/reward.dart' as _i58v7jrb;
import 'package:poolup_client/src/protocol/rider.dart' as _igizvojt;
import 'package:poolup_client/src/protocol/rider_badge.dart' as _iv480llx;
import 'package:poolup_client/src/protocol/split.dart' as _i593yfo8;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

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
  /// Phones are NOT masked here on purpose: this is a server-to-server
  /// call for the voice agent, which needs the real number to dial.
  _ida.Future<List<_igizvojt.Rider>> remindersForTomorrow() =>
      caller.callServerEndpoint<List<_igizvojt.Rider>>(
        'voice',
        'remindersForTomorrow',
        {},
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

  late final EndpointGame game = EndpointGame(this);

  late final EndpointPayment payment = EndpointPayment(this);

  late final EndpointVoice voice = EndpointVoice(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'game': game,
    'payment': payment,
    'voice': voice,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
