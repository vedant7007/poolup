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
import 'package:poolup_client/src/protocol/commute_plan.dart' as _i51d3sal;
import 'package:poolup_client/src/protocol/crew.dart' as _igshvjrx;
import 'package:poolup_client/src/protocol/join_request.dart' as _iicwvbtt;
import 'package:poolup_client/src/protocol/match_result.dart' as _ikf5d7f0;
import 'package:poolup_client/src/protocol/org.dart' as _ia2uuooz;
import 'package:poolup_client/src/protocol/rider.dart' as _igizvojt;
import 'package:poolup_client/src/protocol/vehicle_type.dart' as _ik1qp4d9;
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

  late final EndpointAuth auth = EndpointAuth(this);

  late final EndpointCrew crew = EndpointCrew(this);

  late final EndpointPlan plan = EndpointPlan(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'admin': admin,
    'auth': auth,
    'crew': crew,
    'plan': plan,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
