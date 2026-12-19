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
import 'package:poolup_client/src/protocol/dashboard.dart' as _ir1tm3cq;
import 'package:poolup_client/src/protocol/match_result.dart' as _ikf5d7f0;
import 'package:poolup_client/src/protocol/ride.dart' as _idum5y8f;
import 'package:poolup_client/src/protocol/ride_member.dart' as _i7ctujkf;
import 'package:poolup_client/src/protocol/ride_summary.dart' as _ipaorojb;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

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

  /// Members of a ride with their live status.
  _ida.Future<List<_i7ctujkf.RideMember>> members(int rideId) =>
      caller.callServerEndpoint<List<_i7ctujkf.RideMember>>(
        'ride',
        'members',
        {'rideId': rideId},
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

  late final EndpointRide ride = EndpointRide(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'ride': ride};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
