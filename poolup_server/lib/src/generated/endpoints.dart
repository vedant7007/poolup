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
import 'package:serverpod/serverpod.dart' as _is;
import '../endpoints/ride_endpoint.dart' as _irslfrr6;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'ride': _irslfrr6.RideEndpoint()
        ..initialize(
          server,
          'ride',
          null,
        ),
    };
    connectors['ride'] = _is.EndpointConnector(
      name: 'ride',
      endpoint: endpoints['ride']!,
      methodConnectors: {
        'dashboard': _is.MethodConnector(
          name: 'dashboard',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).dashboard(
                    session,
                    params['riderId'],
                  ),
        ),
        'todayRide': _is.MethodConnector(
          name: 'todayRide',
          params: {
            'crewId': _is.ParameterDescription(
              name: 'crewId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).todayRide(
                    session,
                    params['crewId'],
                  ),
        ),
        'confirmTomorrow': _is.MethodConnector(
          name: 'confirmTomorrow',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'coming': _is.ParameterDescription(
              name: 'coming',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'via': _is.ParameterDescription(
              name: 'via',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).confirmTomorrow(
                    session,
                    params['riderId'],
                    params['coming'],
                    params['via'],
                  ),
        ),
        'startRide': _is.MethodConnector(
          name: 'startRide',
          params: {
            'rideId': _is.ParameterDescription(
              name: 'rideId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).startRide(
                    session,
                    params['rideId'],
                    params['driverId'],
                  ),
        ),
        'checkIn': _is.MethodConnector(
          name: 'checkIn',
          params: {
            'rideId': _is.ParameterDescription(
              name: 'rideId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'pin': _is.ParameterDescription(
              name: 'pin',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).checkIn(
                session,
                params['rideId'],
                params['riderId'],
                params['pin'],
              ),
        ),
        'completeRide': _is.MethodConnector(
          name: 'completeRide',
          params: {
            'rideId': _is.ParameterDescription(
              name: 'rideId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'tollCost': _is.ParameterDescription(
              name: 'tollCost',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'detourKm': _is.ParameterDescription(
              name: 'detourKm',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).completeRide(
                    session,
                    params['rideId'],
                    params['driverId'],
                    params['tollCost'],
                    params['detourKm'],
                  ),
        ),
        'cancel': _is.MethodConnector(
          name: 'cancel',
          params: {
            'rideId': _is.ParameterDescription(
              name: 'rideId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).cancel(
                session,
                params['rideId'],
                params['riderId'],
              ),
        ),
        'markNoShow': _is.MethodConnector(
          name: 'markNoShow',
          params: {
            'rideId': _is.ParameterDescription(
              name: 'rideId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ride'] as _irslfrr6.RideEndpoint).markNoShow(
                    session,
                    params['rideId'],
                    params['riderId'],
                    params['driverId'],
                  ),
        ),
        'history': _is.MethodConnector(
          name: 'history',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).history(
                session,
                params['riderId'],
              ),
        ),
        'members': _is.MethodConnector(
          name: 'members',
          params: {
            'rideId': _is.ParameterDescription(
              name: 'rideId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).members(
                session,
                params['rideId'],
              ),
        ),
      },
    );
  }
}
