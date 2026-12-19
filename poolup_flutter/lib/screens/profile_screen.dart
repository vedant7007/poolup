import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../models/models.dart' as m;
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  List<m.Badge> _allBadges = [];
  List<m.RiderBadge> _earned = [];
  List<m.PointsEntry> _pointsHistory = [];
  bool _loadingExtras = true;

  @override
  void initState() {
    super.initState();
    _loadExtras();
  }

  Future<void> _loadExtras() async {
    try {
      final repo = ref.read(repoProvider);
      final riderId = ref.read(sessionProvider).riderId ?? 1;
      final badges = await repo.allBadges();
      final earned = await repo.riderBadges(riderId);
      final history = await repo.pointsHistory(riderId);
      if (!mounted) return;
      setState(() {
        _allBadges = badges;
        _earned = earned;
        _pointsHistory = history;
        _loadingExtras = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingExtras = false);
    }
  }

  Future<void> _editSettings(m.Rider rider) async {
    final upiCtrl = TextEditingController(text: rider.upiVpa ?? '');
    var vehicle = rider.vehicle;
    var womenOnly = rider.womenOnly;
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profile Settings',
                    style: Theme.of(ctx).textTheme.headlineMedium),
                const SizedBox(height: 14),
                TextFormField(
                  controller: upiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'UPI ID',
                    hintText: 'ravi.kumar@okaxis',
                  ),
                  validator: (v) {
                    if (v != null && v.trim().isNotEmpty && !v.contains('@')) {
                      return 'Enter a valid UPI ID (e.g. name@bank)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Text('Vehicle', style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: m.VehicleType.values.map((v) {
                    return ChoiceChip(
                      label: Text(v.name.toUpperCase()),
                      selected: vehicle == v,
                      onSelected: (_) => setModalState(() => vehicle = v),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Women-only pooling preference'),
                  value: womenOnly,
                  onChanged: (v) => setModalState(() => womenOnly = v),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(ctx).pop(true);
                    }
                  },
                  child: const Text('Save settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      await ref.read(repoProvider).updateProfile(
            rider.copyWith(
              upiVpa: upiCtrl.text.trim(),
              vehicle: vehicle,
              womenOnly: womenOnly,
            ),
          );
      ref.invalidate(dashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings updated')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Admin metrics',
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => context.push('/admin'),
          ),
        ],
      ),
      body: SafeArea(
        child: dashAsync.when(
          loading: () => const DashboardSkeleton(),
          error: (_, __) => ErrorStateView(
            title: 'Couldn\'t load profile',
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (dash) {
            final r = dash.rider;
            final tierProgress =
                (r.lifetimePoints / dash.nextTierAt).clamp(0.0, 1.0);
            final earnedCodes = _earned.map((e) => e.badgeCode).toSet();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: PoolUpColors.primaryGreenSoft,
                              child: Text(
                                r.name.substring(0, 1),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: PoolUpColors.primaryGreenDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          r.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                      ),
                                      if (r.orgVerified) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.verified_rounded,
                                            size: 18,
                                            color: PoolUpColors.primaryGreen),
                                      ],
                                    ],
                                  ),
                                  InkWell(
                                    onTap: () =>
                                        context.push('/org/${r.orgId ?? 1}'),
                                    child: const Text(
                                      'CMR Technical Campus · View Org',
                                      style: TextStyle(
                                        color: PoolUpColors.primaryGreenDark,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Tier: ${dash.tier}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${r.lifetimePoints} / ${dash.nextTierAt} pts',
                              style: const TextStyle(
                                fontSize: 12,
                                color: PoolUpColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: tierProgress,
                            minHeight: 8,
                            backgroundColor: PoolUpColors.background,
                            color: PoolUpColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: r.reliability / 100,
                                strokeWidth: 7,
                                backgroundColor: PoolUpColors.background,
                                color: PoolUpColors.primaryGreen,
                                strokeCap: StrokeCap.round,
                              ),
                              Text(
                                '${r.reliability}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reliability: ${r.reliability} / 100',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'On-time check-ins (+2) build trust. Late cancels (−5) and no-shows (−10) reduce matching priority.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Refer & Earn',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(
                          'Share your code ${r.referralCode} with fellow commuters.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: PoolUpColors.primaryGreenSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  r.referralCode,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: PoolUpColors.primaryGreenDark,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              tooltip: 'Copy',
                              onPressed: () {
                                Clipboard.setData(
                                    ClipboardData(text: r.referralCode));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Referral code copied!')),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded),
                            ),
                            IconButton.filled(
                              tooltip: 'Share',
                              onPressed: () async {
                                final msg =
                                    'Join me on PoolUp, code ${r.referralCode}. We both get +100 points when eligible.';
                                try {
                                  await SharePlus.instance
                                      .share(ShareParams(text: msg));
                                } catch (_) {
                                  await Clipboard.setData(
                                      ClipboardData(text: msg));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Invite message copied to clipboard!')),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.share_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Badges', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                if (_loadingExtras)
                  const SkeletonBox(height: 120)
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _allBadges.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 0.85,
                    ),
                    itemBuilder: (context, i) {
                      final b = _allBadges[i];
                      final unlocked = earnedCodes.contains(b.code);
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('${b.icon} ${b.title}'),
                              content: Text(
                                '${b.description}\n\nRequirement: ${b.requirement ?? 'Complete rides'}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Opacity(
                          opacity: unlocked ? 1.0 : 0.35,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: PoolUpColors.raised,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: unlocked
                                    ? PoolUpColors.primaryGreen
                                    : PoolUpColors.border,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(b.icon,
                                    style: const TextStyle(fontSize: 26)),
                                const SizedBox(height: 4),
                                Text(
                                  b.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 18),
                Text('Points History',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ..._pointsHistory.map((p) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        dense: true,
                        title: Text(p.reason),
                        trailing: Text(
                          '+${p.delta}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: PoolUpColors.primaryGreenDark,
                          ),
                        ),
                      ),
                    )),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _editSettings(r),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Settings (UPI, Vehicle, Preferences)'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(sessionProvider.notifier).logout();
                    if (!context.mounted) return;
                    context.go('/intro');
                  },
                  icon: const Icon(Icons.logout_rounded,
                      color: PoolUpColors.danger),
                  label: const Text(
                    'Log out',
                    style: TextStyle(color: PoolUpColors.danger),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
