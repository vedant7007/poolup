import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';
import '../l10n/locale_provider.dart';

class BackupMatchesScreen extends ConsumerStatefulWidget {
  final int rideId;
  final BackupCancelResult? initialResult;

  const BackupMatchesScreen({
    super.key,
    required this.rideId,
    this.initialResult,
  });

  @override
  ConsumerState<BackupMatchesScreen> createState() =>
      _BackupMatchesScreenState();
}

class _BackupMatchesScreenState extends ConsumerState<BackupMatchesScreen> {
  bool _searching = true;
  BackupCancelResult? _result;
  String? _error;
  final Set<int> _notifiedIds = {};

  @override
  void initState() {
    super.initState();
    _initSearch();
  }

  Future<void> _initSearch() async {
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      await Future.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      if (widget.initialResult != null) {
        setState(() {
          _result = widget.initialResult;
          _searching = false;
        });
        return;
      }
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final res =
          await ref.read(repoProvider).cancelRide(widget.rideId, riderId);
      if (!mounted) return;
      setState(() {
        _result = res;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = tr('mq_err_backup', ref.read(langProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('m_backup_matches'))),
      body: SafeArea(
        top: false,
        child: _searching
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(Gap.screen),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: M.primaryInk,
                        ),
                      ),
                      const SizedBox(height: Gap.s16),
                      Text(
                        ref.t('mq_finding_backup'),
                        style: AppText.headline(context).copyWith(color: M.ink),
                      ),
                      const SizedBox(height: Gap.s4),
                      Text(
                        ref.t('mq_checking_nearby'),
                        textAlign: TextAlign.center,
                        style:
                            AppText.body(context).copyWith(color: M.secondary),
                      ),
                    ],
                  ),
                ),
              )
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _initSearch)
                : _result == null
                    ? EmptyStateView(
                        icon: Icons.search_rounded,
                        title: ref.t('mq_no_backup'),
                        subtitle: ref.t('mq_will_notify_crew'),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          Gap.screen,
                          Gap.s8,
                          Gap.screen,
                          Gap.s32,
                        ),
                        children: [
                          AppCard(
                            color: M.dangerSoft,
                            borderColor: M.dangerSoft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.trending_down_rounded,
                                    color: M.danger),
                                const SizedBox(width: Gap.s12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ref.t('mq_reliability', {'n': _result!.reliabilityDelta}),
                                        style: AppText.headline(context)
                                            .copyWith(color: M.danger),
                                      ),
                                      const SizedBox(height: Gap.s4),
                                      Text(
                                        '${_result!.reason} ${ref.t('mq_new_score', {'n': _result!.newReliability})}',
                                        style: AppText.body(context)
                                            .copyWith(color: M.ink),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Gap.s24),
                          SectionHeader(ref.t('mq_suggested_backup')),
                          if (_result!.matches.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: Gap.s12),
                              child: Text(
                                ref.t('mq_will_notify_crew'),
                                style: AppText.body(context)
                                    .copyWith(color: M.secondary),
                              ),
                            ),
                          for (final (i, m) in _result!.matches.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: Gap.s12),
                              child: Enter(index: i, child: _backupCard(m)),
                            ),
                          const SizedBox(height: Gap.s12),
                          SecondaryButton(
                            label: ref.t('mq_back_home'),
                            onPressed: () => context.go('/home'),
                          ),
                        ],
                      ),
      ),
    );
  }

  Widget _backupCard(MatchResult m) {
    final notified = _notifiedIds.contains(m.plan.id);
    return AppCard(
      child: Row(
        children: [
          AvatarInitials(m.rider.name),
          const SizedBox(width: Gap.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.rider.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headline(context).copyWith(color: M.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  ref.t('mq_match_line', {
                    'score': m.score,
                    'rel': m.rider.reliability,
                    'min': m.timeDiffMin,
                  }),
                  style: AppText.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.s8),
          SizedBox(
            width: 116,
            child: notified
                ? SecondaryButton(
                    label: ref.t('mq_notified'),
                    icon: Icons.check_rounded,
                    onPressed: null,
                  )
                : PrimaryButton(
                    label: ref.t('mq_notify'),
                    onPressed: () {
                      setState(() => _notifiedIds.add(m.plan.id));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ref.t('mq_notified_crew', {'name': m.rider.name}),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
