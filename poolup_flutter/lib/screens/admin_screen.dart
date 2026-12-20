import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/metro.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';
import '../l10n/locale_provider.dart';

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
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('d_admin_metrics'))),
      body: SafeArea(
        top: false,
        child: _loading
            ? const ListSkeleton(count: 4, itemHeight: 100)
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _load)
                : (_metrics == null || _metrics!.isEmpty)
                    ? const EmptyStateView(
                        icon: Icons.insights_rounded,
                        title: 'No metrics available',
                        subtitle: 'Run seed data on the backend first.',
                      )
                    : GridView.count(
                        padding: const EdgeInsets.fromLTRB(
                          Gap.screen,
                          Gap.s8,
                          Gap.screen,
                          Gap.s32,
                        ),
                        crossAxisCount: 2,
                        crossAxisSpacing: Gap.s12,
                        mainAxisSpacing: Gap.s12,
                        childAspectRatio: 1.25,
                        children: [
                          _MetricCard(
                            icon: Icons.directions_car_rounded,
                            label: 'Total rides',
                            value: _metrics!['rides'] ?? 0,
                            decimals: 0,
                          ),
                          _MetricCard(
                            icon: Icons.group_rounded,
                            label: 'Active riders',
                            value: _metrics!['activeRiders'] ?? 0,
                            decimals: 0,
                          ),
                          _MetricCard(
                            icon: Icons.event_busy_rounded,
                            label: 'No-show rate',
                            value: _metrics!['noShowRate'] ?? 0,
                            decimals: 1,
                            suffix: '%',
                          ),
                          _MetricCard(
                            icon: Icons.payments_rounded,
                            label: 'Settlement rate',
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
  final IconData icon;
  final String label;
  final double value;
  final int decimals;
  final String suffix;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.decimals,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: M.primaryInk),
          const SizedBox(height: Gap.s8),
          AnimatedDoubleCounter(
            value: value,
            decimals: decimals,
            suffix: suffix,
            style: AppText.title(context).copyWith(
              color: M.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: Gap.s4),
          Text(label, style: AppText.caption(context)),
        ],
      ),
    );
  }
}
