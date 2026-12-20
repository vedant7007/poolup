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
import '../endpoints/assistant_endpoint.dart' as _i09qcvze;
import '../endpoints/auth_endpoint.dart' as _iyggisn2;
import '../endpoints/crew_endpoint.dart' as _i9rf49bq;
import '../endpoints/game_endpoint.dart' as _iqgqz3a4;
import '../endpoints/live_endpoint.dart' as _ixgr9pqx;
import '../endpoints/payment_endpoint.dart' as _i529mnhp;
import '../endpoints/plan_endpoint.dart' as _ix8ykye2;
import '../endpoints/ride_endpoint.dart' as _irslfrr6;
import '../endpoints/safety_endpoint.dart' as _ipwa84iq;
import '../endpoints/schedule_endpoint.dart' as _iywcnzta;
import '../endpoints/voice_endpoint.dart' as _iq0gswfc;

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
      'assistant': _i09qcvze.AssistantEndpoint()
        ..initialize(
          server,
          'assistant',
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
      'game': _iqgqz3a4.GameEndpoint()
        ..initialize(
          server,
          'game',
          null,
        ),
      'live': _ixgr9pqx.LiveEndpoint()
        ..initialize(
          server,
          'live',
          null,
        ),
      'payment': _i529mnhp.PaymentEndpoint()
        ..initialize(
          server,
          'payment',
          null,
        ),
      'plan': _ix8ykye2.PlanEndpoint()
        ..initialize(
          server,
          'plan',
          null,
        ),
      'ride': _irslfrr6.RideEndpoint()
        ..initialize(
          server,
          'ride',
          null,
        ),
      'safety': _ipwa84iq.SafetyEndpoint()
        ..initialize(
          server,
          'safety',
          null,
        ),
      'schedule': _iywcnzta.ScheduleEndpoint()
        ..initialize(
          server,
          'schedule',
          null,
        ),
      'voice': _iq0gswfc.VoiceEndpoint()
        ..initialize(
          server,
          'voice',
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
    connectors['assistant'] = _is.EndpointConnector(
      name: 'assistant',
      endpoint: endpoints['assistant']!,
      methodConnectors: {
        'chat': _is.MethodConnector(
          name: 'chat',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['assistant'] as _i09qcvze.AssistantEndpoint).chat(
                    session,
                    params['riderId'],
                    params['text'],
                    params['language'],
                    params['lat'],
                    params['lng'],
                  ),
        ),
        'reset': _is.MethodConnector(
          name: 'reset',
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
                  (endpoints['assistant'] as _i09qcvze.AssistantEndpoint).reset(
                    session,
                    params['riderId'],
                  ),
        ),
        'speak': _is.MethodConnector(
          name: 'speak',
          params: {
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['assistant'] as _i09qcvze.AssistantEndpoint).speak(
                    session,
                    params['text'],
                    params['language'],
                  ),
        ),
        'listen': _is.MethodConnector(
          name: 'listen',
          params: {
            'audioBase64': _is.ParameterDescription(
              name: 'audioBase64',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'mimeType': _is.ParameterDescription(
              name: 'mimeType',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['assistant'] as _i09qcvze.AssistantEndpoint)
                  .listen(
                    session,
                    params['audioBase64'],
                    params['mimeType'],
                    params['language'],
                  ),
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
        'getRider': _is.MethodConnector(
          name: 'getRider',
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
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint).getRider(
                session,
                params['riderId'],
              ),
        ),
        'getOrg': _is.MethodConnector(
          name: 'getOrg',
          params: {
            'orgId': _is.ParameterDescription(
              name: 'orgId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint).getOrg(
                session,
                params['orgId'],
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
        'getCrew': _is.MethodConnector(
          name: 'getCrew',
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
              ) async => (endpoints['crew'] as _i9rf49bq.CrewEndpoint).getCrew(
                session,
                params['crewId'],
              ),
        ),
      },
    );
    connectors['game'] = _is.EndpointConnector(
      name: 'game',
      endpoint: endpoints['game']!,
      methodConnectors: {
        'points': _is.MethodConnector(
          name: 'points',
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
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint).points(
                session,
                params['riderId'],
              ),
        ),
        'badges': _is.MethodConnector(
          name: 'badges',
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
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint).badges(
                session,
                params['riderId'],
              ),
        ),
        'allBadges': _is.MethodConnector(
          name: 'allBadges',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint)
                  .allBadges(session),
        ),
        'quests': _is.MethodConnector(
          name: 'quests',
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
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint).quests(
                session,
                params['riderId'],
              ),
        ),
        'leaderboard': _is.MethodConnector(
          name: 'leaderboard',
          params: {
            'scope': _is.ParameterDescription(
              name: 'scope',
              type: _is.getType<String>(),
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
                  (endpoints['game'] as _iqgqz3a4.GameEndpoint).leaderboard(
                    session,
                    params['scope'],
                    params['riderId'],
                  ),
        ),
        'rewards': _is.MethodConnector(
          name: 'rewards',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint).rewards(
                session,
              ),
        ),
        'redeem': _is.MethodConnector(
          name: 'redeem',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'rewardId': _is.ParameterDescription(
              name: 'rewardId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint).redeem(
                session,
                params['riderId'],
                params['rewardId'],
              ),
        ),
        'impact': _is.MethodConnector(
          name: 'impact',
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
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint).impact(
                session,
                params['riderId'],
              ),
        ),
        'orgImpact': _is.MethodConnector(
          name: 'orgImpact',
          params: {
            'orgId': _is.ParameterDescription(
              name: 'orgId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['game'] as _iqgqz3a4.GameEndpoint).orgImpact(
                    session,
                    params['orgId'],
                  ),
        ),
        'referralStats': _is.MethodConnector(
          name: 'referralStats',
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
                  (endpoints['game'] as _iqgqz3a4.GameEndpoint).referralStats(
                    session,
                    params['riderId'],
                  ),
        ),
        'cityImpact': _is.MethodConnector(
          name: 'cityImpact',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _iqgqz3a4.GameEndpoint)
                  .cityImpact(session),
        ),
      },
    );
    connectors['live'] = _is.EndpointConnector(
      name: 'live',
      endpoint: endpoints['live']!,
      methodConnectors: {
        'requestNow': _is.MethodConnector(
          name: 'requestNow',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'fromLabel': _is.ParameterDescription(
              name: 'fromLabel',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fromLat': _is.ParameterDescription(
              name: 'fromLat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'fromLng': _is.ParameterDescription(
              name: 'fromLng',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'toLabel': _is.ParameterDescription(
              name: 'toLabel',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'toLat': _is.ParameterDescription(
              name: 'toLat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'toLng': _is.ParameterDescription(
              name: 'toLng',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['live'] as _ixgr9pqx.LiveEndpoint).requestNow(
                    session,
                    params['riderId'],
                    params['fromLabel'],
                    params['fromLat'],
                    params['fromLng'],
                    params['toLabel'],
                    params['toLat'],
                    params['toLng'],
                  ),
        ),
        'status': _is.MethodConnector(
          name: 'status',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).status(
                session,
                params['riderId'],
                params['requestId'],
              ),
        ),
        'current': _is.MethodConnector(
          name: 'current',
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
              ) async => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).current(
                session,
                params['riderId'],
              ),
        ),
        'cancel': _is.MethodConnector(
          name: 'cancel',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).cancel(
                session,
                params['riderId'],
                params['requestId'],
              ),
        ),
        'setDrivingNow': _is.MethodConnector(
          name: 'setDrivingNow',
          params: {
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'on': _is.ParameterDescription(
              name: 'on',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['live'] as _ixgr9pqx.LiveEndpoint).setDrivingNow(
                    session,
                    params['driverId'],
                    params['on'],
                  ),
        ),
        'openForDriver': _is.MethodConnector(
          name: 'openForDriver',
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
                  (endpoints['live'] as _ixgr9pqx.LiveEndpoint).openForDriver(
                    session,
                    params['driverId'],
                  ),
        ),
        'accept': _is.MethodConnector(
          name: 'accept',
          params: {
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).accept(
                session,
                params['driverId'],
                params['requestId'],
              ),
        ),
        'driving': _is.MethodConnector(
          name: 'driving',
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
              ) async => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).driving(
                session,
                params['driverId'],
              ),
        ),
        'complete': _is.MethodConnector(
          name: 'complete',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['live'] as _ixgr9pqx.LiveEndpoint).complete(
                session,
                params['riderId'],
                params['requestId'],
              ),
        ),
        'rateDriver': _is.MethodConnector(
          name: 'rateDriver',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'stars': _is.ParameterDescription(
              name: 'stars',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['live'] as _ixgr9pqx.LiveEndpoint).rateDriver(
                    session,
                    params['riderId'],
                    params['requestId'],
                    params['stars'],
                  ),
        ),
      },
    );
    connectors['payment'] = _is.EndpointConnector(
      name: 'payment',
      endpoint: endpoints['payment']!,
      methodConnectors: {
        'mySplits': _is.MethodConnector(
          name: 'mySplits',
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
                  (endpoints['payment'] as _i529mnhp.PaymentEndpoint).mySplits(
                    session,
                    params['riderId'],
                  ),
        ),
        'markPaid': _is.MethodConnector(
          name: 'markPaid',
          params: {
            'splitId': _is.ParameterDescription(
              name: 'splitId',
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
                  (endpoints['payment'] as _i529mnhp.PaymentEndpoint).markPaid(
                    session,
                    params['splitId'],
                    params['riderId'],
                  ),
        ),
        'confirmReceived': _is.MethodConnector(
          name: 'confirmReceived',
          params: {
            'splitId': _is.ParameterDescription(
              name: 'splitId',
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
              ) async => (endpoints['payment'] as _i529mnhp.PaymentEndpoint)
                  .confirmReceived(
                    session,
                    params['splitId'],
                    params['driverId'],
                  ),
        ),
        'raiseDispute': _is.MethodConnector(
          name: 'raiseDispute',
          params: {
            'splitId': _is.ParameterDescription(
              name: 'splitId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['payment'] as _i529mnhp.PaymentEndpoint)
                  .raiseDispute(
                    session,
                    params['splitId'],
                    params['riderId'],
                    params['reason'],
                    params['note'],
                  ),
        ),
        'respondDispute': _is.MethodConnector(
          name: 'respondDispute',
          params: {
            'disputeId': _is.ParameterDescription(
              name: 'disputeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'accept': _is.ParameterDescription(
              name: 'accept',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'resolution': _is.ParameterDescription(
              name: 'resolution',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['payment'] as _i529mnhp.PaymentEndpoint)
                  .respondDispute(
                    session,
                    params['disputeId'],
                    params['accept'],
                    params['resolution'],
                  ),
        ),
        'myDisputes': _is.MethodConnector(
          name: 'myDisputes',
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
              ) async => (endpoints['payment'] as _i529mnhp.PaymentEndpoint)
                  .myDisputes(
                    session,
                    params['riderId'],
                  ),
        ),
        'getSplit': _is.MethodConnector(
          name: 'getSplit',
          params: {
            'splitId': _is.ParameterDescription(
              name: 'splitId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['payment'] as _i529mnhp.PaymentEndpoint).getSplit(
                    session,
                    params['splitId'],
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
        'getRide': _is.MethodConnector(
          name: 'getRide',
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
              ) async => (endpoints['ride'] as _irslfrr6.RideEndpoint).getRide(
                session,
                params['rideId'],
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
    connectors['safety'] = _is.EndpointConnector(
      name: 'safety',
      endpoint: endpoints['safety']!,
      methodConnectors: {
        'contacts': _is.MethodConnector(
          name: 'contacts',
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
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).contacts(
                    session,
                    params['riderId'],
                  ),
        ),
        'addContact': _is.MethodConnector(
          name: 'addContact',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'relation': _is.ParameterDescription(
              name: 'relation',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).addContact(
                    session,
                    params['riderId'],
                    params['name'],
                    params['phone'],
                    params['relation'],
                  ),
        ),
        'removeContact': _is.MethodConnector(
          name: 'removeContact',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'contactId': _is.ParameterDescription(
              name: 'contactId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['safety'] as _ipwa84iq.SafetyEndpoint)
                  .removeContact(
                    session,
                    params['riderId'],
                    params['contactId'],
                  ),
        ),
        'sos': _is.MethodConnector(
          name: 'sos',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'tripKey': _is.ParameterDescription(
              name: 'tripKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).sos(
                session,
                params['riderId'],
                params['tripKey'],
                params['lat'],
                params['lng'],
              ),
        ),
        'shareTrip': _is.MethodConnector(
          name: 'shareTrip',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'tripKey': _is.ParameterDescription(
              name: 'tripKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).shareTrip(
                    session,
                    params['riderId'],
                    params['tripKey'],
                  ),
        ),
        'stopShare': _is.MethodConnector(
          name: 'stopShare',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).stopShare(
                    session,
                    params['riderId'],
                    params['token'],
                  ),
        ),
        'ping': _is.MethodConnector(
          name: 'ping',
          params: {
            'driverId': _is.ParameterDescription(
              name: 'driverId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'tripKey': _is.ParameterDescription(
              name: 'tripKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'speedKmh': _is.ParameterDescription(
              name: 'speedKmh',
              type: _is.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).ping(
                session,
                params['driverId'],
                params['tripKey'],
                params['lat'],
                params['lng'],
                params['speedKmh'],
              ),
        ),
        'tripSafety': _is.MethodConnector(
          name: 'tripSafety',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'tripKey': _is.ParameterDescription(
              name: 'tripKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).tripSafety(
                    session,
                    params['riderId'],
                    params['tripKey'],
                  ),
        ),
        'driverCard': _is.MethodConnector(
          name: 'driverCard',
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
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).driverCard(
                    session,
                    params['driverId'],
                  ),
        ),
        'invite': _is.MethodConnector(
          name: 'invite',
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
                  (endpoints['safety'] as _ipwa84iq.SafetyEndpoint).invite(
                    session,
                    params['riderId'],
                  ),
        ),
      },
    );
    connectors['schedule'] = _is.EndpointConnector(
      name: 'schedule',
      endpoint: endpoints['schedule']!,
      methodConnectors: {
        'saveTrip': _is.MethodConnector(
          name: 'saveTrip',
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
              ) async => (endpoints['schedule'] as _iywcnzta.ScheduleEndpoint)
                  .saveTrip(
                    session,
                    params['plan'],
                  ),
        ),
        'upcoming': _is.MethodConnector(
          name: 'upcoming',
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
              ) async => (endpoints['schedule'] as _iywcnzta.ScheduleEndpoint)
                  .upcoming(
                    session,
                    params['riderId'],
                  ),
        ),
        'matches': _is.MethodConnector(
          name: 'matches',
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
                  (endpoints['schedule'] as _iywcnzta.ScheduleEndpoint).matches(
                    session,
                    params['planId'],
                  ),
        ),
        'requestSeat': _is.MethodConnector(
          name: 'requestSeat',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'myPlanId': _is.ParameterDescription(
              name: 'myPlanId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'theirPlanId': _is.ParameterDescription(
              name: 'theirPlanId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['schedule'] as _iywcnzta.ScheduleEndpoint)
                  .requestSeat(
                    session,
                    params['riderId'],
                    params['myPlanId'],
                    params['theirPlanId'],
                  ),
        ),
        'respond': _is.MethodConnector(
          name: 'respond',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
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
              ) async =>
                  (endpoints['schedule'] as _iywcnzta.ScheduleEndpoint).respond(
                    session,
                    params['riderId'],
                    params['requestId'],
                    params['accept'],
                  ),
        ),
        'cancelTrip': _is.MethodConnector(
          name: 'cancelTrip',
          params: {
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
              ) async => (endpoints['schedule'] as _iywcnzta.ScheduleEndpoint)
                  .cancelTrip(
                    session,
                    params['riderId'],
                    params['planId'],
                  ),
        ),
      },
    );
    connectors['voice'] = _is.EndpointConnector(
      name: 'voice',
      endpoint: endpoints['voice']!,
      methodConnectors: {
        'remindersForTomorrow': _is.MethodConnector(
          name: 'remindersForTomorrow',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['voice'] as _iq0gswfc.VoiceEndpoint)
                  .remindersForTomorrow(session),
        ),
        'reminderScript': _is.MethodConnector(
          name: 'reminderScript',
          params: {
            'riderId': _is.ParameterDescription(
              name: 'riderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['voice'] as _iq0gswfc.VoiceEndpoint)
                  .reminderScript(
                    session,
                    params['riderId'],
                    params['language'],
                  ),
        ),
        'confirm': _is.MethodConnector(
          name: 'confirm',
          params: {
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'answer': _is.ParameterDescription(
              name: 'answer',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['voice'] as _iq0gswfc.VoiceEndpoint).confirm(
                    session,
                    params['phone'],
                    params['answer'],
                  ),
        ),
      },
    );
  }
}
