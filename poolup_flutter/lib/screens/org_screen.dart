import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/metro.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';
import '../l10n/locale_provider.dart';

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
    final num = AppText.title(context).copyWith(
      color: M.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Scaffold(
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('m_organisation'))),
      body: SafeArea(
        top: false,
        child: _loading
            ? const ListSkeleton(count: 3, itemHeight: 120)
            : _error != null
                ? ErrorStateView(title: _error!, onRetry: _load)
                : _org == null
                    ? const EmptyStateView(
                        icon: Icons.account_balance_rounded,
                        title: 'Organisation not found',
                        subtitle: 'Select a valid college or office.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          Gap.screen,
                          Gap.s8,
                          Gap.screen,
                          Gap.s32,
                        ),
                        children: [
                          Enter(
                            child: AppCard(
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: M.primaryGreenSoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(Icons.account_balance_rounded,
                                        color: M.primaryInk),
                                  ),
                                  const SizedBox(width: Gap.s12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                _org!.name,
                                                style: AppText.headline(context)
                                                    .copyWith(color: M.ink),
                                              ),
                                            ),
                                            const SizedBox(width: Gap.s4),
                                            Icon(Icons.verified_rounded,
                                                size: 16, color: M.info),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${_sentence(_org!.type)} · ${_org!.area} · @${_org!.emailDomain}',
                                          style: AppText.caption(context),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_impact != null) ...[
                            const SizedBox(height: Gap.s24),
                            const SectionHeader('Campus impact'),
                            Enter(
                              index: 1,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _stat(
                                      context,
                                      Icons.directions_car_rounded,
                                      AnimatedIntCounter(
                                        value: _impact!.rides,
                                        style: num,
                                      ),
                                      'Pooled rides',
                                    ),
                                  ),
                                  const SizedBox(width: Gap.s12),
                                  Expanded(
                                    child: _stat(
                                      context,
                                      Icons.eco_rounded,
                                      AnimatedDoubleCounter(
                                        value: _impact!.co2SavedKg,
                                        decimals: 1,
                                        suffix: ' kg',
                                        style: num,
                                      ),
                                      'CO₂ avoided',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: Gap.s12),
                            Enter(
                              index: 2,
                              child: _stat(
                                context,
                                Icons.savings_rounded,
                                AnimatedDoubleCounter(
                                  value: _impact!.moneySaved,
                                  prefix: '₹',
                                  style: num,
                                ),
                                'Total saved by campus',
                              ),
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }

  static String _sentence(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

  Widget _stat(
    BuildContext context,
    IconData icon,
    Widget value,
    String label,
  ) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: M.primaryInk),
        const SizedBox(height: Gap.s8),
        value,
        const SizedBox(height: Gap.s4),
        Text(label, style: AppText.caption(context)),
      ],
    ),
  );
}
