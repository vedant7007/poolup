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
  final repo = ref.watch(repoProvider);
  return repo.dashboard(session.riderId ?? 1);
});

final orgsProvider = FutureProvider<List<Org>>((ref) async {
  return ref.watch(repoProvider).listOrgs();
});

final myCrewProvider = FutureProvider<Crew?>((ref) async {
  final session = ref.watch(sessionProvider);
  return ref.watch(repoProvider).myCrew(session.riderId ?? 1);
});

final mySplitsProvider = FutureProvider<List<Split>>((ref) async {
  final session = ref.watch(sessionProvider);
  return ref.watch(repoProvider).mySplits(session.riderId ?? 1);
});

final myDisputesProvider = FutureProvider<List<Dispute>>((ref) async {
  final session = ref.watch(sessionProvider);
  return ref.watch(repoProvider).myDisputes(session.riderId ?? 1);
});

final rewardsProvider = FutureProvider<List<Reward>>((ref) async {
  return ref.watch(repoProvider).rewards();
});

final pendingRequestsProvider = FutureProvider<List<JoinRequest>>((ref) async {
  final session = ref.watch(sessionProvider);
  return ref.watch(repoProvider).pendingRequests(session.riderId ?? 1);
});
