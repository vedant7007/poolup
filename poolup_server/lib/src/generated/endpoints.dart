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
import '../endpoints/game_endpoint.dart' as _iqgqz3a4;
import '../endpoints/payment_endpoint.dart' as _i529mnhp;
import '../endpoints/voice_endpoint.dart' as _iq0gswfc;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'game': _iqgqz3a4.GameEndpoint()
        ..initialize(
          server,
          'game',
          null,
        ),
      'payment': _i529mnhp.PaymentEndpoint()
        ..initialize(
          server,
          'payment',
          null,
        ),
      'voice': _iq0gswfc.VoiceEndpoint()
        ..initialize(
          server,
          'voice',
          null,
        ),
    };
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
