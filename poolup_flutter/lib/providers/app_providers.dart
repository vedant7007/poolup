import 'dart:async';

import 'package:flutter/material.dart' show SnackBar, Text, ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/errors.dart';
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
    var id = prefs.getInt(_kRiderIdKey);
    if (id != null) {
      try {
        await ref.read(repoProvider).getRider(id);
      } catch (e) {
        // Saved id from before a re-seed: drop it. Network errors keep it.
        if (isRiderGone(e)) {
          await prefs.remove(_kRiderIdKey);
          id = null;
        }
      }
    }
    state = SessionState(riderId: id, initialized: true);
  }

  /// Called when any request says the signed-in rider no longer exists.
  Future<void> expire() async {
    if (state.riderId == null) return;
    await logout();
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Session expired, please sign in again')),
    );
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

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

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

const _kThemeKey = 'poolup_theme';

/// 'system' | 'light' | 'dark', persisted. Defaults to light.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _restore();
    return ThemeMode.light;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = ThemeMode.values.asNameMap()[prefs.getString(_kThemeKey)];
    if (saved != null) state = saved;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Crew members (driver included) for the crew line.
final crewMembersProvider = FutureProvider.family<List<Rider>, int>((
  ref,
  crewId,
) async {
  return ref.watch(repoProvider).crewMembers(crewId);
});

/// Today's ride members with their confirm / check-in status.
final rideMembersProvider = FutureProvider.family<List<RideMember>, int>((
  ref,
  rideId,
) async {
  return ref.watch(repoProvider).rideMembers(rideId);
});

const _kLargeTextKey = 'poolup_large_text';

/// "Large text" accessibility setting: scales every text in the app by
/// [LargeTextNotifier.factor] on top of the phone's own setting. Persisted.
class LargeTextNotifier extends Notifier<bool> {
  static const factor = 1.2;

  @override
  bool build() {
    _restore();
    return false;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(_kLargeTextKey);
    if (saved != null && ref.mounted) state = saved;
  }

  Future<void> set(bool on) async {
    state = on;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLargeTextKey, on);
  }
}

final largeTextProvider = NotifierProvider<LargeTextNotifier, bool>(
  LargeTextNotifier.new,
);
