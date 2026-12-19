import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';

class OrgScreen extends ConsumerStatefulWidget {
  final int orgId;

  const OrgScreen({super.key, required this.orgId});

  @override
  ConsumerState<OrgScreen> createState() => _OrgScreenState();
}

class _OrgScreenState extends ConsumerState<OrgScreen> {
  Org? _org;
  ImpactStats? _impact;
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
      final repo = ref.read(repoProvider);
      final org = await repo.getOrg(widget.orgId);
      final impact = await repo.orgImpact(widget.orgId);
      if (!mounted) return;
      setState(() {
        _org = org;
        _impact = impact;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Couldn\'t load organisation.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Organisation')),
      body: SafeArea(
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 120)
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _load)
                : _org == null
                    ? const EmptyStateView(
                        icon: '🏛️',
                        title: 'Organisation not found',
                        subtitle: 'Select a valid college or office.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _org!.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium,
                                        ),
                                      ),
                                      const Icon(Icons.verified_rounded,
                                          color: PoolUpColors.primaryGreen),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${_org!.type.toUpperCase()} · ${_org!.area} · @${_org!.emailDomain}',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_impact != null) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AnimatedIntCounter(
                                            value: _impact!.rides,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge,
                                          ),
                                          const Text('Pooled Rides'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AnimatedDoubleCounter(
                                            value: _impact!.co2SavedKg,
                                            decimals: 1,
                                            suffix: ' kg',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                    color: PoolUpColors
                                                        .primaryGreenDark),
                                          ),
                                          const Text('CO₂ Avoided'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Total ₹ Saved by Campus'),
                                    AnimatedDoubleCounter(
                                      value: _impact!.moneySaved,
                                      prefix: '₹',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                              color: PoolUpColors
                                                  .primaryGreenDark),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }
}
