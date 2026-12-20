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
        _error = 'Couldn\'t find backup commuters.';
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
                        'Finding backup commuters',
                        style: AppText.headline(context).copyWith(color: M.ink),
                      ),
                      const SizedBox(height: Gap.s4),
                      Text(
                        'Checking nearby verified riders on your route',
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
                    ? const EmptyStateView(
                        icon: Icons.search_rounded,
                        title: 'No backup commuters found',
                        subtitle: 'We\'ll notify your crew.',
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
                                        'Reliability ${_result!.reliabilityDelta}',
                                        style: AppText.headline(context)
                                            .copyWith(color: M.danger),
                                      ),
                                      const SizedBox(height: Gap.s4),
                                      Text(
                                        '${_result!.reason} New score: ${_result!.newReliability}/100.',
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
                          const SectionHeader('Suggested backup commuters'),
                          for (final (i, m) in _result!.matches.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: Gap.s12),
                              child: Enter(index: i, child: _backupCard(m)),
                            ),
                          const SizedBox(height: Gap.s12),
                          SecondaryButton(
                            label: 'Back to home',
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
                  '${m.score}% match · ${m.rider.reliability} reliability · ±${m.timeDiffMin} min',
                  style: AppText.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.s8),
          SizedBox(
            width: 116,
            child: notified
                ? const SecondaryButton(
                    label: 'Notified',
                    icon: Icons.check_rounded,
                    onPressed: null,
                  )
                : PrimaryButton(
                    label: 'Notify',
                    onPressed: () {
                      setState(() => _notifiedIds.add(m.plan.id));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Notified crew and ${m.rider.name}'),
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
