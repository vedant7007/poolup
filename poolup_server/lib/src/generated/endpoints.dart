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
import 'package:poolup_server/src/generated/commute_plan.dart' as _ihcx7epa;
import 'package:poolup_server/src/generated/rider.dart' as _idpqt5tx;
import 'package:poolup_server/src/generated/vehicle_type.dart' as _i4lrdi8j;
import 'package:serverpod/serverpod.dart' as _is;
import '../endpoints/admin_endpoint.dart' as _i5t1w2d2;
import '../endpoints/auth_endpoint.dart' as _iyggisn2;
import '../endpoints/crew_endpoint.dart' as _i9rf49bq;
import '../endpoints/plan_endpoint.dart' as _ix8ykye2;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'admin': _i5t1w2d2.AdminEndpoint()
        ..initialize(
          server,
          'admin',
          null,
        ),
      'auth': _iyggisn2.AuthEndpoint()
        ..initialize(
          server,
          'auth',
          null,
        ),
      'crew': _i9rf49bq.CrewEndpoint()
        ..initialize(
          server,
          'crew',
          null,
        ),
      'plan': _ix8ykye2.PlanEndpoint()
        ..initialize(
          server,
          'plan',
          null,
        ),
    };
    connectors['admin'] = _is.EndpointConnector(
      name: 'admin',
      endpoint: endpoints['admin']!,
      methodConnectors: {
        'seed': _is.MethodConnector(
          name: 'seed',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i5t1w2d2.AdminEndpoint).seed(session),
        ),
        'metrics': _is.MethodConnector(
          name: 'metrics',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .metrics(session),
        ),
      },
    );
    connectors['auth'] = _is.EndpointConnector(
      name: 'auth',
      endpoint: endpoints['auth']!,
      methodConnectors: {
        'requestOtp': _is.MethodConnector(
          name: 'requestOtp',
          params: {
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _iyggisn2.AuthEndpoint).requestOtp(
                    session,
                    params['phone'],
                  ),
        ),
        'verifyOtp': _is.MethodConnector(
          name: 'verifyOtp',
          params: {
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'otp': _is.ParameterDescription(
              name: 'otp',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _iyggisn2.AuthEndpoint).verifyOtp(
                    session,
                    params['phone'],
                    params['otp'],
                  ),
        ),
        'register': _is.MethodConnector(
          name: 'register',
          params: {
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'orgId': _is.ParameterDescription(
              name: 'orgId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'vehicle': _is.ParameterDescription(
              name: 'vehicle',
              type: _is.getType<_i4lrdi8j.VehicleType>(),
              nullable: false,
            ),
            'mileageKmpl': _is.ParameterDescription(
              name: 'mileageKmpl',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'upiVpa': _is.ParameterDescription(
              name: 'upiVpa',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'referralCode': _is.ParameterDescription(
              name: 'referralCode',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint).register(
                session,
                params['phone'],
                params['name'],
                params['orgId'],
                params['vehicle'],
                params['mileageKmpl'],
                params['upiVpa'],
                params['referralCode'],
              ),
        ),
        'listOrgs': _is.MethodConnector(
          name: 'listOrgs',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint).listOrgs(
                session,
              ),
        ),
        'verifyOrgEmail': _is.MethodConnector(
          name: 'verifyOrgEmail',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _iyggisn2.AuthEndpoint).verifyOrgEmail(
                    session,
                    params['riderId'],
                    params['email'],
                  ),
        ),
        'updateProfile': _is.MethodConnector(
          name: 'updateProfile',
          params: {
            'rider': _is.ParameterDescription(
              name: 'rider',
              type: _is.getType<_idpqt5tx.Rider>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _iyggisn2.AuthEndpoint).updateProfile(
                    session,
                    params['rider'],
                  ),
        ),
      },
    );
    connectors['crew'] = _is.EndpointConnector(
      name: 'crew',
      endpoint: endpoints['crew']!,
      methodConnectors: {
        'createCrew': _is.MethodConnector(
          name: 'createCrew',
          params: {
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'planId': _is.ParameterDescription(
              name: 'planId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['crew'] as _i9rf49bq.CrewEndpoint).createCrew(
                    session,
                    params['driverId'],
                    params['planId'],
                    params['name'],
                  ),
        ),
        'requestJoin': _is.MethodConnector(
          name: 'requestJoin',
          params: {
            'crewId': _is.ParameterDescription(
              name: 'crewId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'planId': _is.ParameterDescription(
              name: 'planId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['crew'] as _i9rf49bq.CrewEndpoint).requestJoin(
                    session,
                    params['crewId'],
                    params['riderId'],
                    params['planId'],
                  ),
        ),
        'pendingRequests': _is.MethodConnector(
          name: 'pendingRequests',
          params: {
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
                  (endpoints['crew'] as _i9rf49bq.CrewEndpoint).pendingRequests(
                    session,
                    params['driverId'],
                  ),
        ),
        'respond': _is.MethodConnector(
          name: 'respond',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'accept': _is.ParameterDescription(
              name: 'accept',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['crew'] as _i9rf49bq.CrewEndpoint).respond(
                session,
                params['requestId'],
                params['accept'],
              ),
        ),
        'myCrew': _is.MethodConnector(
          name: 'myCrew',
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
              ) async => (endpoints['crew'] as _i9rf49bq.CrewEndpoint).myCrew(
                session,
                params['riderId'],
              ),
        ),
        'crewMembers': _is.MethodConnector(
          name: 'crewMembers',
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
                  (endpoints['crew'] as _i9rf49bq.CrewEndpoint).crewMembers(
                    session,
                    params['crewId'],
                  ),
        ),
        'leaveCrew': _is.MethodConnector(
          name: 'leaveCrew',
          params: {
            'crewId': _is.ParameterDescription(
              name: 'crewId',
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
              ) async =>
                  (endpoints['crew'] as _i9rf49bq.CrewEndpoint).leaveCrew(
                    session,
                    params['crewId'],
                    params['riderId'],
                  ),
        ),
      },
    );
    connectors['plan'] = _is.EndpointConnector(
      name: 'plan',
      endpoint: endpoints['plan']!,
      methodConnectors: {
        'savePlan': _is.MethodConnector(
          name: 'savePlan',
          params: {
            'plan': _is.ParameterDescription(
              name: 'plan',
              type: _is.getType<_ihcx7epa.CommutePlan>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['plan'] as _ix8ykye2.PlanEndpoint).savePlan(
                session,
                params['plan'],
              ),
        ),
        'myPlans': _is.MethodConnector(
          name: 'myPlans',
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
              ) async => (endpoints['plan'] as _ix8ykye2.PlanEndpoint).myPlans(
                session,
                params['riderId'],
              ),
        ),
        'deletePlan': _is.MethodConnector(
          name: 'deletePlan',
          params: {
            'planId': _is.ParameterDescription(
              name: 'planId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['plan'] as _ix8ykye2.PlanEndpoint).deletePlan(
                    session,
                    params['planId'],
                  ),
        ),
        'findMatches': _is.MethodConnector(
          name: 'findMatches',
          params: {
            'planId': _is.ParameterDescription(
              name: 'planId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['plan'] as _ix8ykye2.PlanEndpoint).findMatches(
                    session,
                    params['planId'],
                  ),
        ),
      },
    );
  }
}
