import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../features/tour/tour_target.dart';
import '../l10n/locale_provider.dart';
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

  int _req = 0;

  Future<void> _load({bool quiet = false}) async {
    // Only the newest request may update the list, so tapping tabs fast
    // never shows an older tab's ranks.
    final req = ++_req;
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final list = await ref
          .read(repoProvider)
          .leaderboard(_scope, riderId, weekly: _weekly);
      if (!mounted || req != _req) return;
      setState(() {
        _entries = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || req != _req) return;
      setState(() {
        _loading = false;
        _error = tr('c_err_leaderboard', ref.read(langProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ('orgs', ref.t('c_tab_orgs')),
      ('myOrg', ref.t('c_tab_my_org')),
      ('crews', ref.t('c_tab_crews')),
      ('city', ref.t('c_tab_city')),
    ];
    final unit = ref.t(_scope == 'crews' ? 'c_unit_days' : 'c_unit_pts');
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
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s16,
                Gap.screen,
                Gap.s12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      ref.t('c_leaderboard'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.title(context),
                    ),
                  ),
                  _Pill<bool>(
                    options: [
                      (true, ref.t('c_weekly')),
                      (false, ref.t('c_all_time')),
                    ],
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
              padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
              child: _Pill<String>(
                options: tabs,
                value: _scope,
                onChanged: (v) {
                  setState(() => _scope = v);
                  _load();
                },
              ),
            ),
            const SizedBox(height: Gap.s8),
            Expanded(
              child: _loading
                  ? const ListSkeleton(count: 5, itemHeight: 72)
                  : _error != null
                  ? ErrorStateView(title: _error!, onRetry: _load)
                  : entries.isEmpty
                  ? const _Empty()
                  : RefreshIndicator(
                      onRefresh: () => _load(quiet: true),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          Gap.screen,
                          Gap.s16,
                          Gap.screen,
                          Gap.s32,
                        ),
                        children: [
                          TourTarget(
                            id: 'leaderboard',
                            child: _Podium(
                              top: entries.take(podiumCount).toList(),
                              unit: unit,
                            ),
                          ),
                          const SizedBox(height: Gap.s24),
                          for (final (i, e)
                              in entries.skip(podiumCount).indexed)
                            Enter(
                              index: i,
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
            ),
            if (showStickyMe && !_loading && _error == null)
              Container(
                padding: const EdgeInsets.fromLTRB(
                  Gap.screen,
                  Gap.s12,
                  Gap.screen,
                  0,
                ),
                decoration: BoxDecoration(
                  color: M.background,
                  border: Border(top: BorderSide(color: M.cardBorder)),
                ),
                child: _RankTile(entry: meEntry, unit: unit),
              ),
          ],
        ),
      ),
    );
  }
}

/// Segmented control: raised track, card-coloured active segment.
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
      padding: const EdgeInsets.all(Gap.s4),
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(Gap.buttonRadius),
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
                  duration: Motion.medium,
                  curve: Motion.curve,
                  height: 40,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: Gap.s12),
                  decoration: BoxDecoration(
                    color: v == value ? M.card : M.raised,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: v == value ? M.cardShadow : null,
                  ),
                  child: Text(
                    label,
                    style: AppText.label(context).copyWith(
                      color: v == value ? M.ink : M.secondary,
                      fontWeight: v == value
                          ? FontWeight.w600
                          : FontWeight.w500,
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

class _Empty extends ConsumerWidget {
  const _Empty();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Gap.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.military_tech_rounded, size: 48, color: M.muted),
          const SizedBox(height: Gap.s16),
          Text(ref.t('c_no_rankings'), style: AppText.title(context)),
          const SizedBox(height: Gap.s8),
          Text(
            ref.t('c_no_rankings_body'),
            textAlign: TextAlign.center,
            style: AppText.body(context).copyWith(color: M.secondary),
          ),
        ],
      ),
    ),
  );
}

const _pillarHeight = [112.0, 84.0, 64.0];

class _Podium extends StatelessWidget {
  const _Podium({required this.top, required this.unit});
  final List<LeaderboardEntry> top;
  final String unit;

  @override
  Widget build(BuildContext context) {
    // Display order 2-1-3; missing places leave an empty slot.
    Widget slot(int i) => Expanded(
      child: i < top.length
          ? _PodiumCol(entry: top[i], place: i, unit: unit)
          : const SizedBox.shrink(),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        slot(1),
        const SizedBox(width: Gap.s8),
        slot(0),
        const SizedBox(width: Gap.s8),
        slot(2),
      ],
    );
  }
}

/// Static podium column: avatar, name, score, flat block with the place.
class _PodiumCol extends StatelessWidget {
  const _PodiumCol({
    required this.entry,
    required this.place,
    required this.unit,
  });
  final LeaderboardEntry entry;
  final int place;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final first = place == 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AvatarInitials(
          entry.name,
          size: first ? 56 : 44,
          color: first ? M.primaryGreenSoft : M.raised,
        ),
        const SizedBox(height: Gap.s8),
        Text(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppText.label(context).copyWith(
            color: entry.isMe ? M.primaryInk : M.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '${entry.value} $unit',
          style: AppText.caption(
            context,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        const SizedBox(height: Gap.s8),
        Container(
          height: _pillarHeight[place],
          width: double.infinity,
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: Gap.s12),
          decoration: BoxDecoration(
            color: first ? M.primaryGreenSoft : M.raised,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(Gap.s12),
            ),
            border: Border.all(
              color: first ? M.primaryInk.withAlpha(80) : M.cardBorder,
            ),
          ),
          child: Text(
            '${place + 1}',
            style: first
                ? AppText.heroNumber(size: 32, color: M.primaryInk)
                : AppText.title(context).copyWith(color: M.secondary),
          ),
        ),
      ],
    );
  }
}

class _RankTile extends ConsumerWidget {
  const _RankTile({required this.entry, required this.unit, this.onTap});
  final LeaderboardEntry entry;
  final String unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.s12),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.s16,
          vertical: Gap.s12,
        ),
        color: entry.isMe ? M.primaryGreenSoft : null,
        borderColor: entry.isMe ? M.primaryInk.withAlpha(80) : null,
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '${entry.rank}',
                style: AppText.headline(context).copyWith(
                  color: entry.isMe ? M.primaryInk : M.secondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            AvatarInitials(
              entry.name,
              size: 36,
              color: entry.isMe ? M.card : M.raised,
            ),
            const SizedBox(width: Gap.s12),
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
                          style: AppText.body(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (entry.isMe) ...[
                        const SizedBox(width: Gap.s8),
                        StatusChip(ref.t('c_you')),
                      ],
                    ],
                  ),
                  if (entry.subtitle.isNotEmpty)
                    Text(
                      entry.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(context),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Gap.s8),
            Text(
              '${entry.value}',
              style: AppText.body(context).copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: Gap.s4),
            Text(unit, style: AppText.caption(context)),
          ],
        ),
      ),
    );
  }
}
