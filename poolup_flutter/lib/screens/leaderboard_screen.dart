import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  String _scope = 'orgs';
  bool _weekly = true;
  List<LeaderboardEntry>? _entries;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final list = await ref
          .read(repoProvider)
          .leaderboard(_scope, riderId, weekly: _weekly);
      if (!mounted) return;
      setState(() {
        _entries = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Couldn\'t load leaderboard.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ('orgs', 'Colleges & Offices'),
      ('myOrg', 'My Org'),
      ('crews', 'Crews'),
      ('city', 'City'),
    ];

    final meEntry = _entries?.where((e) => e.isMe).firstOrNull;
    final showStickyMe = meEntry != null && meEntry.rank > 4;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Weekly')),
                ButtonSegment(value: false, label: Text('All-Time')),
              ],
              selected: {_weekly},
              onSelectionChanged: (v) {
                setState(() => _weekly = v.first);
                _load();
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: tabs.map((t) {
                  final selected = _scope == t.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(t.$2),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _scope = t.$1);
                        _load();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: _loading
                  ? const ListSkeleton(count: 5, itemHeight: 72)
                  : _error != null
                      ? ErrorStateView(title: _error!, onRetry: _load)
                      : (_entries == null || _entries!.isEmpty)
                          ? const EmptyStateView(
                              icon: '🏆',
                              title: 'No rankings yet',
                              subtitle: 'Complete your first pool to rank up!',
                            )
                          : ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                if (_entries!.length >= 3)
                                  _Podium(top3: _entries!.take(3).toList()),
                                const SizedBox(height: 16),
                                ..._entries!.skip(3).map(
                                      (e) => _RankTile(
                                        entry: e,
                                        unit: _scope == 'crews' ? 'd' : 'pts',
                                        onTap: _scope == 'orgs'
                                            ? () => context.push('/org/${e.id}')
                                            : null,
                                      ),
                                    ),
                              ],
                            ),
            ),
            if (showStickyMe)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: PoolUpColors.primaryGreenSoft,
                  border: Border(top: BorderSide(color: PoolUpColors.border)),
                ),
                child: _RankTile(
                  entry: meEntry,
                  unit: _scope == 'crews' ? 'd' : 'pts',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  final List<LeaderboardEntry> top3;

  const _Podium({required this.top3});

  @override
  Widget build(BuildContext context) {
    final first = top3[0];
    final second = top3[1];
    final third = top3[2];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _PodiumCol(entry: second, medal: '🥈', height: 128)),
        const SizedBox(width: 8),
        Expanded(child: _PodiumCol(entry: first, medal: '🥇', height: 148)),
        const SizedBox(width: 8),
        Expanded(child: _PodiumCol(entry: third, medal: '🥉', height: 118)),
      ],
    );
  }
}

class _PodiumCol extends StatelessWidget {
  final LeaderboardEntry entry;
  final String medal;
  final double height;

  const _PodiumCol({
    required this.entry,
    required this.medal,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      height: height,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: entry.isMe ? PoolUpColors.primaryGreenSoft : PoolUpColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: entry.isMe ? PoolUpColors.primaryGreen : PoolUpColors.border,
          width: entry.isMe ? 1.6 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(medal, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            entry.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '${entry.value}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: PoolUpColors.primaryGreenDark,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final String unit;
  final VoidCallback? onTap;

  const _RankTile({required this.entry, required this.unit, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: entry.isMe ? PoolUpColors.primaryGreenSoft : PoolUpColors.surface,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: PoolUpColors.background,
          child: Text(
            '#${entry.rank}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                entry.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (entry.isMe) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: PoolUpColors.primaryGreen,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'You',
                  style: TextStyle(
                    fontSize: 10,
                    color: PoolUpColors.onLime,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(entry.subtitle),
        trailing: Text(
          '${entry.value} $unit',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: PoolUpColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }
}
