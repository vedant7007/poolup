import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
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
    const tabs = [
      ('orgs', 'Colleges & Offices'),
      ('myOrg', 'My Org'),
      ('crews', 'Crews'),
      ('city', 'City'),
    ];
    final unit = _scope == 'crews' ? 'd' : 'pts';
    final entries = _entries ?? const <LeaderboardEntry>[];
    final podiumCount = entries.length < 3 ? entries.length : 3;
    final meEntry = entries.where((e) => e.isMe).firstOrNull;
    final showStickyMe = meEntry != null && meEntry.rank > 4;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('RANKS', style: overline(color: M.primaryGreen)),
                        const SizedBox(height: 4),
                        Text('Leaderboard', style: heading(28)),
                      ],
                    ),
                  ),
                  _Pill<bool>(
                    options: const [(true, 'Weekly'), (false, 'All-Time')],
                    value: _weekly,
                    onChanged: (v) {
                      setState(() => _weekly = v);
                      _load();
                    },
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Pill<String>(
                options: tabs,
                value: _scope,
                onChanged: (v) {
                  setState(() => _scope = v);
                  _load();
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const ListSkeleton(count: 5, itemHeight: 72)
                  : _error != null
                  ? ErrorStateView(title: _error!, onRetry: _load)
                  : entries.isEmpty
                  ? const _Empty()
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        showStickyMe ? 16 : 100,
                      ),
                      children: [
                        _Podium(top: entries.take(podiumCount).toList()),
                        const SizedBox(height: 20),
                        for (final (i, e) in entries.skip(podiumCount).indexed)
                          Enter(
                            index: i.clamp(0, 8),
                            child: _RankTile(
                              entry: e,
                              unit: unit,
                              onTap: _scope == 'orgs'
                                  ? () => context.push('/org/${e.id}')
                                  : null,
                            ),
                          ),
                      ],
                    ),
            ),
            if (showStickyMe && !_loading && _error == null)
              Container(
                margin: const EdgeInsets.only(bottom: 100),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: M.border)),
                ),
                child: _RankTile(entry: meEntry, unit: unit),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dark pill segmented control with a lime active segment.
class _Pill<T> extends StatelessWidget {
  const _Pill({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: M.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: M.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (v, label) in options)
            Semantics(
              button: true,
              selected: v == value,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: v == value ? null : () => onChanged(v),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: v == value ? M.primaryGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    label,
                    style: heading(
                      12,
                      color: v == value ? M.onLime : M.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.military_tech_rounded,
            size: 48,
            color: M.primaryGreen,
          ),
          const SizedBox(height: 14),
          Text('No rankings yet', style: heading(20)),
          const SizedBox(height: 8),
          Text(
            'Complete your first pool to rank up!',
            textAlign: TextAlign.center,
            style: heading(14, color: M.textMuted),
          ),
        ],
      ),
    ),
  );
}

const _medal = [M.primaryGreen, M.info, M.streakOrange];
const _pillarHeight = [150.0, 115.0, 90.0];

class _Podium extends StatelessWidget {
  const _Podium({required this.top});
  final List<LeaderboardEntry> top;

  @override
  Widget build(BuildContext context) {
    // Display order 2-1-3; missing places leave an empty slot.
    Widget slot(int i) => Expanded(
      child: i < top.length
          ? _PodiumCol(entry: top[i], place: i)
          : const SizedBox.shrink(),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        slot(1),
        const SizedBox(width: 6),
        slot(0),
        const SizedBox(width: 6),
        slot(2),
      ],
    );
  }
}

class _PodiumCol extends StatelessWidget {
  const _PodiumCol({required this.entry, required this.place});
  final LeaderboardEntry entry;
  final int place;

  @override
  Widget build(BuildContext context) {
    final tint = _medal[place];
    final target = _pillarHeight[place];
    final still = reduceMotion(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.military_tech_rounded, color: tint, size: 22),
        const SizedBox(height: 4),
        _Avatar(name: entry.name, color: tint, size: place == 0 ? 48 : 40),
        const SizedBox(height: 6),
        Text(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: heading(
            13,
            color: entry.isMe ? M.primaryGreen : M.textPrimary,
          ),
        ),
        Text(
          '${entry.value}',
          style: displayStyle(13, color: tint),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? target : 0, end: target),
          duration: Duration(milliseconds: 700 + 120 * place),
          curve: Curves.easeOutCubic,
          builder: (_, h, _) => _Pillar(
            height: h,
            rank: place + 1,
            color: tint,
            first: place == 0,
          ),
        ),
      ],
    );
  }
}

/// Isometric block: front face + skewed lighter top + darker right side.
class _Pillar extends StatelessWidget {
  const _Pillar({
    required this.height,
    required this.rank,
    required this.color,
    required this.first,
  });
  final double height;
  final int rank;
  final Color color;
  final bool first;

  static const depth = 12.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height + depth,
      width: double.infinity,
      child: ClipRect(
        child: CustomPaint(
          painter: _PillarPainter(accent: color, first: first),
          child: Padding(
            padding: const EdgeInsets.only(top: depth + 12, right: depth),
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(
                '$rank',
                style: displayStyle(
                  40,
                  color: first ? M.primaryGreen : M.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillarPainter extends CustomPainter {
  _PillarPainter({required this.accent, required this.first});
  final Color accent;
  final bool first;

  @override
  void paint(Canvas canvas, Size s) {
    const d = _Pillar.depth;
    final w = s.width, h = s.height;
    final top = Path()
      ..moveTo(0, d)
      ..lineTo(d, 0)
      ..lineTo(w, 0)
      ..lineTo(w - d, d)
      ..close();
    final side = Path()
      ..moveTo(w - d, d)
      ..lineTo(w, 0)
      ..lineTo(w, h - d)
      ..lineTo(w - d, h)
      ..close();
    final front = Rect.fromLTRB(0, d, w - d, h);

    canvas.drawRect(front, Paint()..color = M.raised);
    canvas.drawPath(
      top,
      Paint()..color = Color.lerp(M.raised, accent, first ? 0.35 : 0.18)!,
    );
    canvas.drawPath(
      side,
      Paint()..color = Color.lerp(M.raised, M.background, 0.55)!,
    );

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = M.border;
    canvas.drawRect(front, line);
    canvas.drawPath(side, line);
    canvas.drawPath(top, line..color = accent.withAlpha(first ? 200 : 110));
  }

  @override
  bool shouldRepaint(_PillarPainter o) =>
      o.accent != accent || o.first != first;
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.color, this.size = 40});
  final String name;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        shape: BoxShape.circle,
        border: Border.all(color: color.withAlpha(140)),
      ),
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: heading(size * 0.34, color: color),
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  const _RankTile({required this.entry, required this.unit, this.onTap});
  final LeaderboardEntry entry;
  final String unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HairCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        color: entry.isMe ? M.primaryGreenSoft : M.surface,
        borderColor: entry.isMe ? M.primaryGreen : null,
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '${entry.rank}',
                style: displayStyle(
                  16,
                  color: entry.isMe ? M.primaryGreen : M.textMuted,
                ),
              ),
            ),
            _Avatar(
              name: entry.name,
              color: entry.isMe ? M.primaryGreen : M.textMuted,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: heading(15),
                        ),
                      ),
                      if (entry.isMe) ...[
                        const SizedBox(width: 6),
                        const SignalChip('You'),
                      ],
                    ],
                  ),
                  if (entry.subtitle.isNotEmpty)
                    Text(
                      entry.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: heading(12, color: M.textMuted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${entry.value}',
              style: heading(
                15,
                color: M.primaryGreen,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(width: 3),
            Text(unit, style: overline()),
          ],
        ),
      ),
    );
  }
}
