import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../data/errors.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  final Set<int> _busyIds = {};

  Future<void> _respond(JoinRequest req, bool accept) async {
    if (_busyIds.contains(req.id)) return;
    HapticFeedback.mediumImpact();
    final lang = ref.read(langProvider);
    setState(() => _busyIds.add(req.id));
    try {
      await ref.read(repoProvider).respondJoinRequest(req.id, accept);
      ref.invalidate(pendingRequestsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept
                ? tr('m_accepted_into_crew', lang,
                    {'name': req.rider?.name ?? tr('m_rider', lang)})
                : tr('m_request_declined', lang)),
          ),
        );
      }
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) setState(() => _busyIds.remove(req.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reqsAsync = ref.watch(pendingRequestsProvider);

    return Scaffold(
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('m_join_requests'))),
      body: SafeArea(
        top: false,
        child: reqsAsync.when(
          loading: () => const ListSkeleton(count: 3, itemHeight: 136),
          error: (_, _) => ErrorStateView(
            title: ref.t('m_err_requests'),
            onRetry: () => ref.invalidate(pendingRequestsProvider),
          ),
          data: (reqs) {
            if (reqs.isEmpty) {
              return EmptyStateView(
                icon: Icons.inbox_rounded,
                title: ref.t('m_no_requests'),
                subtitle: ref.t('m_no_requests_body'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s8,
                Gap.screen,
                Gap.s32,
              ),
              itemCount: reqs.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.s12),
              itemBuilder: (context, i) {
                final req = reqs[i];
                final busy = _busyIds.contains(req.id);
                final name = req.rider?.name ?? ref.t('m_rider');
                return Enter(
                  index: i,
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            AvatarInitials(name),
                            const SizedBox(width: Gap.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          name,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.headline(context)
                                              .copyWith(color: M.ink),
                                        ),
                                      ),
                                      if (req.rider?.orgVerified ?? false) ...[
                                        const SizedBox(width: Gap.s4),
                                        Icon(Icons.verified_rounded,
                                            size: 16, color: M.info),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    ref.t('m_reliability_n', {
                                      'org': req.orgName ?? 'CMRTC',
                                      'n': req.rider?.reliability ?? 80,
                                    }),
                                    style: AppText.caption(context),
                                  ),
                                ],
                              ),
                            ),
                            StatusChip(
                              ref.t('m_match_n', {'n': req.matchScore ?? 85}),
                              color: M.primaryInk,
                            ),
                          ],
                        ),
                        const SizedBox(height: Gap.s16),
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: ref.t('e_decline'),
                                onPressed:
                                    busy ? null : () => _respond(req, false),
                              ),
                            ),
                            const SizedBox(width: Gap.s12),
                            Expanded(
                              child: PrimaryButton(
                                label: ref.t('e_accept'),
                                loading: busy,
                                onPressed: () => _respond(req, true),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
