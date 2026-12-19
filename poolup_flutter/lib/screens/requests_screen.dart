import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
                ? 'Accepted ${req.rider?.name ?? 'rider'} into your crew!'
                : 'Rejected request.'),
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
      appBar: AppBar(title: const Text('Join Requests')),
      body: SafeArea(
        child: reqsAsync.when(
          loading: () => const ListSkeleton(count: 3, itemHeight: 112),
          error: (_, __) => ErrorStateView(
            title: 'Couldn\'t load requests',
            onRetry: () => ref.invalidate(pendingRequestsProvider),
          ),
          data: (reqs) {
            if (reqs.isEmpty) {
              return const EmptyStateView(
                icon: '📬',
                title: 'No pending requests',
                subtitle: 'Incoming requests from riders will appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reqs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final req = reqs[i];
                final busy = _busyIds.contains(req.id);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: PoolUpColors.primaryGreenSoft,
                              child: Text(
                                (req.rider?.name ?? 'R').substring(0, 1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: PoolUpColors.primaryGreenDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        req.rider?.name ?? 'Rider',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      if (req.rider?.orgVerified ?? false) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.verified_rounded,
                                            size: 16,
                                            color: PoolUpColors.primaryGreen),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    '${req.orgName ?? 'CMRTC'} · ⭐ ${req.rider?.reliability ?? 80} · ${req.matchScore ?? 85}% match',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: busy
                                    ? null
                                    : () => _respond(req, false),
                                child: const Text('Reject'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed:
                                    busy ? null : () => _respond(req, true),
                                child: const Text('Accept'),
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
