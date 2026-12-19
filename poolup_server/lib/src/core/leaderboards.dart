import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo.dart';
import 'rules.dart';
import 'errors.dart';

/// Leaderboards (PRD 6.9). Every board returns the top [topN] plus the
/// caller's own entry with its real rank when it falls outside the top.
class Leaderboards {
  static const topN = 50;
  static const scopes = {'orgs', 'myOrg', 'crews', 'city'};

  static Future<List<LeaderboardEntry>> build(
    Session session,
    String scope,
    int riderId,
  ) async {
    final me = await Rider.db.findById(session, riderId);
    switch (scope) {
      case 'orgs':
        return _orgs(session, me);
      case 'myOrg':
        final orgId = me?.orgId;
        if (orgId == null) return [];
        return _riders(
          session,
          riderId,
          await Rider.db.find(session, where: (t) => t.orgId.equals(orgId)),
        );
      case 'crews':
        return _crews(session, riderId);
      case 'city':
        return _riders(session, riderId, await Rider.db.find(session));
      default:
        throw invalid(
          'Unknown leaderboard scope "$scope"; use one of ${scopes.join(', ')}',
        );
    }
  }

  static Future<List<LeaderboardEntry>> _orgs(
    Session session,
    Rider? me,
  ) async {
    final orgs = await Org.db.find(session);
    final riders = await Rider.db.find(
      session,
      where: (t) => t.orgId.notEquals(null),
    );
    final rows = <({Org org, int rides, int members, double co2})>[];
    for (final o in orgs) {
      final mine = riders.where((r) => r.orgId == o.id).toList();
      rows.add((
        org: o,
        rides: mine.fold(0, (a, r) => a + r.ridesCompleted),
        members: mine.length,
        co2: mine.fold(0.0, (a, r) => a + r.co2SavedKg),
      ));
    }
    rows.sort((a, b) {
      final c = b.rides.compareTo(a.rides);
      return c != 0 ? c : a.org.id!.compareTo(b.org.id!);
    });
    return _cut([
      for (final (i, r) in rows.indexed)
        LeaderboardEntry(
          rank: i + 1,
          id: r.org.id!,
          name: r.org.name,
          subtitle: '${r.members} riders · ${_kg(r.co2)} kg CO₂',
          value: r.rides,
          isMe: me?.orgId != null && me!.orgId == r.org.id,
        ),
    ]);
  }

  static List<LeaderboardEntry> _riders(
    Session session,
    int riderId,
    List<Rider> riders,
  ) {
    riders.sort((a, b) {
      final c = b.lifetimePoints.compareTo(a.lifetimePoints);
      return c != 0 ? c : a.id!.compareTo(b.id!);
    });
    return _cut([
      for (final (i, r) in riders.indexed)
        LeaderboardEntry(
          rank: i + 1,
          id: r.id!,
          name: r.name,
          subtitle:
              '${Rules.tier(r.lifetimePoints)} · ${r.currentStreak}-day streak',
          value: r.lifetimePoints,
          isMe: r.id == riderId,
        ),
    ]);
  }

  static Future<List<LeaderboardEntry>> _crews(
    Session session,
    int riderId,
  ) async {
    final crews = await Crew.db.find(
      session,
      where: (t) => t.active.equals(true),
    );
    crews.sort((a, b) {
      final c = b.streak.compareTo(a.streak);
      return c != 0 ? c : a.id!.compareTo(b.id!);
    });
    return _cut([
      for (final (i, c) in crews.indexed)
        LeaderboardEntry(
          rank: i + 1,
          id: c.id!,
          name: c.name,
          subtitle: 'Best streak ${c.bestStreak}',
          value: c.streak,
          isMe: c.driverId == riderId || c.memberIds.contains(riderId),
        ),
    ]);
  }

  /// Top [topN], plus the first "me" entry below the cut.
  static List<LeaderboardEntry> _cut(List<LeaderboardEntry> all) {
    if (all.length <= topN) return all;
    final top = all.take(topN).toList();
    if (!top.any((e) => e.isMe)) {
      for (final e in all.skip(topN)) {
        if (e.isMe) {
          top.add(e);
          break;
        }
      }
    }
    return top;
  }

  static String _kg(double v) {
    final r = round2(v);
    return r == r.roundToDouble() ? r.toInt().toString() : r.toStringAsFixed(1);
  }
}
