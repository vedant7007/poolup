import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  final Set<int> _busyIds = {};

  Future<void> _respond(JoinRequest req, bool accept) async {
    setState(() => _busyIds.add(req.id));
    try {
      await ref.read(repoProvider).respondJoinRequest(req.id, accept);
      ref.invalidate(pendingRequestsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept
                ? 'Accepted ${req.rider?.name ?? 'rider'} into your crew'
                : 'Request declined'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busyIds.remove(req.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reqsAsync = ref.watch(pendingRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Join requests')),
      body: SafeArea(
        top: false,
        child: reqsAsync.when(
          loading: () => const ListSkeleton(count: 3, itemHeight: 136),
          error: (_, _) => ErrorStateView(
            title: 'Couldn\'t load requests',
            onRetry: () => ref.invalidate(pendingRequestsProvider),
          ),
          data: (reqs) {
            if (reqs.isEmpty) {
              return const EmptyStateView(
                icon: Icons.inbox_rounded,
                title: 'No pending requests',
                subtitle: 'Incoming requests from riders will appear here.',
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
                final name = req.rider?.name ?? 'Rider';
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
                                    '${req.orgName ?? 'CMRTC'} · ${req.rider?.reliability ?? 80} reliability',
                                    style: AppText.caption(context),
                                  ),
                                ],
                              ),
                            ),
                            StatusChip(
                              '${req.matchScore ?? 85}% match',
                              color: M.primaryInk,
                            ),
                          ],
                        ),
                        const SizedBox(height: Gap.s16),
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: 'Decline',
                                onPressed:
                                    busy ? null : () => _respond(req, false),
                              ),
                            ),
                            const SizedBox(width: Gap.s12),
                            Expanded(
                              child: PrimaryButton(
                                label: 'Accept',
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
