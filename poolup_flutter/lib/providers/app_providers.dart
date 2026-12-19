import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repo.dart';
import '../models/models.dart';

final repoProvider = Provider<Repo>((ref) => createRepo());

const _kRiderIdKey = 'poolup_rider_id';

class SessionState {
  final int? riderId;
  final bool initialized;

  const SessionState({this.riderId, this.initialized = false});

  bool get isLoggedIn => riderId != null;
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    _restore();
    return const SessionState(initialized: false);
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_kRiderIdKey);
    state = SessionState(riderId: id, initialized: true);
  }

  Future<void> login(int riderId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kRiderIdKey, riderId);
    state = SessionState(riderId: riderId, initialized: true);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kRiderIdKey);
    state = const SessionState(riderId: null, initialized: true);
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

final dashboardProvider = FutureProvider<Dashboard>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session.riderId == null) return Completer<Dashboard>().future;
  final repo = ref.watch(repoProvider);
  return repo.dashboard(session.riderId!);
});

final orgsProvider = FutureProvider<List<Org>>((ref) async {
  return ref.watch(repoProvider).listOrgs();
});

final myCrewProvider = FutureProvider<Crew?>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session.riderId == null) return Completer<Crew?>().future;
  return ref.watch(repoProvider).myCrew(session.riderId!);
});

final mySplitsProvider = FutureProvider<List<Split>>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session.riderId == null) return Completer<List<Split>>().future;
  return ref.watch(repoProvider).mySplits(session.riderId!);
});

final myDisputesProvider = FutureProvider<List<Dispute>>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session.riderId == null) return Completer<List<Dispute>>().future;
  return ref.watch(repoProvider).myDisputes(session.riderId!);
});

final rewardsProvider = FutureProvider<List<Reward>>((ref) async {
  return ref.watch(repoProvider).rewards();
});

final pendingRequestsProvider = FutureProvider<List<JoinRequest>>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session.riderId == null) return Completer<List<JoinRequest>>().future;
  return ref.watch(repoProvider).pendingRequests(session.riderId!);
});
