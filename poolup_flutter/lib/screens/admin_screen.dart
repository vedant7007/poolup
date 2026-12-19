import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  Map<String, double>? _metrics;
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
      final m = await ref.read(repoProvider).adminMetrics();
      if (!mounted) return;
      setState(() {
        _metrics = m;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Couldn\'t load admin metrics.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Metrics')),
      body: SafeArea(
        child: _loading
            ? const ListSkeleton(count: 4, itemHeight: 100)
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _load)
                : (_metrics == null || _metrics!.isEmpty)
                    ? const EmptyStateView(
                        icon: '📊',
                        title: 'No metrics available',
                        subtitle: 'Run seed data on the backend first.',
                      )
                    : GridView.count(
                        padding: const EdgeInsets.all(16),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          _MetricCard(
                            label: 'Total Rides',
                            value: _metrics!['rides'] ?? 0,
                            decimals: 0,
                          ),
                          _MetricCard(
                            label: 'Active Riders',
                            value: _metrics!['activeRiders'] ?? 0,
                            decimals: 0,
                          ),
                          _MetricCard(
                            label: 'No-Show Rate',
                            value: _metrics!['noShowRate'] ?? 0,
                            decimals: 1,
                            suffix: '%',
                          ),
                          _MetricCard(
                            label: 'Settlement Rate',
                            value: _metrics!['settlementRate'] ?? 0,
                            decimals: 1,
                            suffix: '%',
                          ),
                        ],
                      ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final double value;
  final int decimals;
  final String suffix;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.decimals,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedDoubleCounter(
              value: value,
              decimals: decimals,
              suffix: suffix,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: PoolUpColors.primaryGreenDark),
            ),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
