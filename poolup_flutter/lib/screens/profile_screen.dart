import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../design/glyphs.dart';
import '../design/metro.dart';
import '../features/tour/tour_target.dart';
import '../l10n/locale_provider.dart';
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

  String _t(String k, [Map<String, Object> a = const {}]) =>
      tr(k, ref.read(langProvider), a);

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  bool _savingWomenOnly = false;

  Future<void> _setWomenOnly(m.Rider rider, bool v) async {
    if (_savingWomenOnly) return;
    HapticFeedback.selectionClick();
    setState(() => _savingWomenOnly = true);
    try {
      await ref.read(repoProvider).updateProfile(rider.copyWith(womenOnly: v));
      ref.invalidate(dashboardProvider);
    } catch (_) {
      if (mounted) _snack(_t('m_save_failed'));
    } finally {
      if (mounted) setState(() => _savingWomenOnly = false);
    }
  }

  Future<void> _verifyOrg(m.Rider rider) async {
    final ctrl = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('d_verify_org_email')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'you@college.edu'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(_t('d_cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: Text(_t('d_verify')),
          ),
        ],
      ),
    );
    if (email == null || !email.contains('@') || !mounted) return;
    try {
      await ref.read(repoProvider).verifyOrgEmail(rider.id, email);
      ref.invalidate(dashboardProvider);
      if (mounted) _snack(_t('d_org_email_verified'));
    } catch (_) {
      if (mounted) _snack(_t('d_err_verify_email'));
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
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            Gap.screen,
            Gap.s24,
            Gap.screen,
            MediaQuery.of(ctx).viewInsets.bottom + Gap.s24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_t('d_profile_settings'), style: AppText.title(ctx)),
                const SizedBox(height: Gap.s16),
                TextFormField(
                  controller: upiCtrl,
                  decoration: InputDecoration(
                    labelText: _t('d_upi_id'),
                    hintText: 'ravi.kumar@okaxis',
                  ),
                  validator: (v) {
                    if (v != null && v.trim().isNotEmpty && !v.contains('@')) {
                      return _t('d_err_upi');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: Gap.s16),
                Text(_t('d_vehicle'), style: AppText.label(ctx)),
                const SizedBox(height: Gap.s8),
                Wrap(
                  spacing: Gap.s8,
                  runSpacing: Gap.s8,
                  children: m.VehicleType.values.map((v) {
                    return ChoiceChip(
                      label: Text(_t('d_vehicle_${v.name}')),
                      selected: vehicle == v,
                      showCheckmark: false,
                      selectedColor: M.primaryGreenSoft,
                      side: BorderSide(
                        color: vehicle == v ? M.primaryInk : M.cardBorder,
                      ),
                      labelStyle: AppText.label(ctx).copyWith(
                        color: vehicle == v ? M.primaryInk : M.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setModalState(() => vehicle = v),
                    );
                  }).toList(),
                ),
                const SizedBox(height: Gap.s8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_t('d_women_only'), style: AppText.body(ctx)),
                  value: womenOnly,
                  activeThumbColor: M.onPrimary,
                  activeTrackColor: M.primary,
                  onChanged: (v) => setModalState(() => womenOnly = v),
                ),
                const SizedBox(height: Gap.s16),
                PrimaryButton(
                  label: _t('d_save_settings'),
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(ctx).pop(true);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      try {
        await ref
            .read(repoProvider)
            .updateProfile(
              rider.copyWith(
                upiVpa: upiCtrl.text.trim(),
                vehicle: vehicle,
                womenOnly: womenOnly,
              ),
            );
        ref.invalidate(dashboardProvider);
        if (mounted) _snack(_t('d_settings_updated'));
      } catch (_) {
        if (mounted) _snack(_t('m_save_failed'));
      }
    }
  }

  void _showBadge(m.Badge b) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: GlyphBadge(b.icon, size: 56),
        title: Text(b.title),
        content: Text(
          '${b.description}\n\n${_t('d_requirement', {'req': b.requirement ?? _t('d_complete_rides')})}',
          style: AppText.body(ctx).copyWith(color: M.secondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(_t('close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(ref.t('nav_profile')),
        actions: [
          IconButton(
            tooltip: ref.t('d_admin_metrics'),
            icon: Icon(Icons.analytics_outlined, color: M.secondary),
            onPressed: () => context.push('/admin'),
          ),
          const SizedBox(width: Gap.s8),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: dashAsync.when(
          loading: () => const DashboardSkeleton(),
          error: (_, _) => ErrorStateView(
            title: ref.t('d_err_profile'),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (dash) {
            final r = dash.rider;
            final tierProgress = (r.lifetimePoints / dash.nextTierAt).clamp(
              0.0,
              1.0,
            );
            final earnedCodes = _earned.map((e) => e.badgeCode).toSet();
            final relColor = r.reliability >= 80
                ? M.primaryInk
                : r.reliability >= 50
                ? M.streakOrange
                : M.danger;
            final orgName =
                ref
                    .watch(orgsProvider)
                    .value
                    ?.where((o) => o.id == r.orgId)
                    .firstOrNull
                    ?.name ??
                ref.t('d_your_org');

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s8,
                Gap.screen,
                Gap.s32,
              ),
              children: [
                // Header
                Enter(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AvatarInitials(r.name, size: 64),
                            const SizedBox(width: Gap.s16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.title(context),
                                  ),
                                  const SizedBox(height: Gap.s4),
                                  Wrap(
                                    spacing: Gap.s8,
                                    runSpacing: Gap.s4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () => context.push(
                                          '/org/${r.orgId ?? 1}',
                                        ),
                                        child: Text(
                                          orgName,
                                          style: AppText.label(
                                            context,
                                          ).copyWith(color: M.secondary),
                                        ),
                                      ),
                                      if (r.orgVerified)
                                        StatusChip(
                                          ref.t('d_verified'),
                                          color: M.info,
                                          icon: Icons.verified_rounded,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Gap.s16),
                        Row(
                          children: [
                            Flexible(child: StatusChip(dash.tier)),
                            const Spacer(),
                            Text(
                              ref.t('d_pts_progress', {
                                'a': r.lifetimePoints,
                                'b': dash.nextTierAt,
                              }),
                              style: AppText.caption(context).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Gap.s8),
                        ProgressBar(value: tierProgress),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Gap.s12),
                // Reliability gauge
                Enter(
                  index: 1,
                  child: TourTarget(
                    id: 'reliability_profile',
                    child: AppCard(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 88,
                            height: 88,
                            child: CustomPaint(
                              painter: _ArcPainter(
                                progress: r.reliability / 100,
                                color: relColor,
                                track: M.raised,
                                stroke: 8,
                              ),
                              child: Center(
                                child: Text(
                                  '${r.reliability}',
                                  style: AppText.title(context).copyWith(
                                    color: relColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: Gap.s16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ref.t('d_reliability'),
                                  style: AppText.headline(context),
                                ),
                                const SizedBox(height: Gap.s4),
                                Text(
                                  ref.t('d_reliability_body'),
                                  style: AppText.caption(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Gap.s24),
                // Impact
                SectionHeader(ref.t('d_impact')),
                Row(
                  children: [
                    _ImpactTile(
                      value: '₹${r.moneySaved.round()}',
                      label: ref.t('d_saved'),
                      icon: Icons.savings_outlined,
                    ),
                    const SizedBox(width: Gap.s12),
                    _ImpactTile(
                      value: r.co2SavedKg.toStringAsFixed(1),
                      label: ref.t('d_kg_co2_saved'),
                      icon: Icons.eco_outlined,
                    ),
                    const SizedBox(width: Gap.s12),
                    _ImpactTile(
                      value: '${r.kmPooled.round()}',
                      label: ref.t('d_km_pooled'),
                      icon: Icons.route_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: Gap.s24),
                // Badges
                SectionHeader(ref.t('d_badges')),
                if (_loadingExtras)
                  const SkeletonBox(height: 120)
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: _allBadges.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: Gap.s8,
                          mainAxisSpacing: Gap.s8,
                          mainAxisExtent: 108,
                        ),
                    itemBuilder: (context, i) {
                      final b = _allBadges[i];
                      final unlocked = earnedCodes.contains(b.code);
                      return PressScale(
                        onTap: () => _showBadge(b),
                        child: Container(
                          padding: const EdgeInsets.all(Gap.s8),
                          decoration: BoxDecoration(
                            color: M.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: unlocked
                                  ? M.primaryInk.withAlpha(90)
                                  : M.cardBorder,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GlyphBadge(b.icon, size: 40, dimmed: !unlocked),
                              const SizedBox(height: Gap.s8),
                              Text(
                                b.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: AppText.caption(context).copyWith(
                                  fontSize: 11,
                                  height: 14 / 11,
                                  color: unlocked ? M.ink : M.muted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: Gap.s24),
                // Referral
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ref.t('d_refer_earn'),
                        style: AppText.headline(context),
                      ),
                      const SizedBox(height: Gap.s4),
                      Text(
                        ref.t('d_refer_body'),
                        style: AppText.caption(context),
                      ),
                      const SizedBox(height: Gap.s12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: Gap.minTap,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: Gap.s16,
                              ),
                              decoration: BoxDecoration(
                                color: M.raised,
                                borderRadius: BorderRadius.circular(
                                  Gap.buttonRadius,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  r.referralCode,
                                  style: AppText.headline(context).copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: Gap.s8),
                          IconButton.outlined(
                            tooltip: ref.t('d_copy'),
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(Gap.minTap),
                              foregroundColor: M.ink,
                              side: BorderSide(color: M.cardBorder),
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: r.referralCode),
                              );
                              _snack(_t('d_code_copied'));
                            },
                            icon: const Icon(Icons.copy_rounded, size: 20),
                          ),
                          const SizedBox(width: Gap.s4),
                          IconButton.filled(
                            tooltip: ref.t('d_share'),
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(Gap.minTap),
                              backgroundColor: M.primary,
                              foregroundColor: M.onPrimary,
                            ),
                            onPressed: () async {
                              final msg = _t('d_invite_msg', {
                                'code': r.referralCode,
                              });
                              try {
                                await SharePlus.instance.share(
                                  ShareParams(text: msg),
                                );
                              } catch (_) {
                                await Clipboard.setData(
                                  ClipboardData(text: msg),
                                );
                                if (context.mounted) {
                                  _snack(_t('d_invite_copied'));
                                }
                              }
                            },
                            icon: const Icon(Icons.share_rounded, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_pointsHistory.isNotEmpty) ...[
                  const SizedBox(height: Gap.s24),
                  SectionHeader(ref.t('d_points_history')),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.s16,
                      vertical: Gap.s4,
                    ),
                    child: Column(
                      children: [
                        for (final (i, p) in _pointsHistory.indexed)
                          Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            alignment: Alignment.centerLeft,
                            decoration: BoxDecoration(
                              border: i == _pointsHistory.length - 1
                                  ? null
                                  : Border(
                                      bottom: BorderSide(color: M.cardBorder),
                                    ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.reason,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.body(context),
                                  ),
                                ),
                                Text(
                                  '+${p.delta}',
                                  style: AppText.body(context).copyWith(
                                    color: M.primaryInk,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: Gap.s24),
                // Settings
                SectionHeader(ref.t('d_settings')),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingRow(
                        icon: Icons.shield_moon_outlined,
                        title: ref.t('d_women_only'),
                        trailing: Switch(
                          value: r.womenOnly,
                          activeThumbColor: M.onPrimary,
                          activeTrackColor: M.primary,
                          onChanged: _savingWomenOnly
                              ? null
                              : (v) => _setWomenOnly(r, v),
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.alternate_email_rounded,
                        title: r.orgVerified
                            ? ref.t('d_org_email_verified')
                            : ref.t('d_verify_org_email'),
                        trailing: r.orgVerified
                            ? Icon(
                                Icons.verified_rounded,
                                color: M.info,
                                size: 20,
                              )
                            : null,
                        onTap: r.orgVerified ? null : () => _verifyOrg(r),
                      ),
                      _SettingRow(
                        icon: M.isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        title: ref.t('d_theme'),
                        trailing: DropdownButtonHideUnderline(
                          child: DropdownButton<ThemeMode>(
                            value: ref.watch(themeModeProvider),
                            borderRadius: BorderRadius.circular(
                              Gap.buttonRadius,
                            ),
                            dropdownColor: M.card,
                            itemHeight: 48,
                            style: AppText.body(
                              context,
                            ).copyWith(color: M.secondary),
                            iconEnabledColor: M.muted,
                            onChanged: (m) {
                              if (m != null) {
                                ref.read(themeModeProvider.notifier).set(m);
                              }
                            },
                            items: [
                              DropdownMenuItem(
                                value: ThemeMode.system,
                                child: Text(ref.t('d_system')),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.light,
                                child: Text(ref.t('d_light')),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.dark,
                                child: Text(ref.t('d_dark')),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.translate_rounded,
                        title: ref.t('d_language'),
                        trailing: DropdownButtonHideUnderline(
                          child: DropdownButton<AppLang>(
                            value: ref.watch(langProvider),
                            borderRadius: BorderRadius.circular(
                              Gap.buttonRadius,
                            ),
                            dropdownColor: M.card,
                            itemHeight: 48,
                            style: AppText.body(
                              context,
                            ).copyWith(color: M.secondary),
                            iconEnabledColor: M.muted,
                            onChanged: (l) {
                              if (l != null) {
                                ref.read(langProvider.notifier).set(l);
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: AppLang.en,
                                child: Text('English'),
                              ),
                              DropdownMenuItem(
                                value: AppLang.te,
                                child: Text('తెలుగు'),
                              ),
                              DropdownMenuItem(
                                value: AppLang.hi,
                                child: Text('हिंदी'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.text_increase_rounded,
                        title: ref.t('m_large_text'),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref
                              .read(largeTextProvider.notifier)
                              .set(!ref.read(largeTextProvider));
                        },
                        trailing: Switch(
                          value: ref.watch(largeTextProvider),
                          activeThumbColor: M.onPrimary,
                          activeTrackColor: M.primary,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            ref.read(largeTextProvider.notifier).set(v);
                          },
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.tune_rounded,
                        title: ref.t('d_upi_vehicle_prefs'),
                        onTap: () => _editSettings(r),
                      ),
                      _SettingRow(
                        icon: Icons.shield_outlined,
                        title: ref.t('f_safety'),
                        onTap: () => context.push('/safety'),
                      ),
                      _SettingRow(
                        icon: Icons.directions_car_outlined,
                        title: ref.t('f_ride_now'),
                        onTap: () => context.push('/live'),
                      ),
                      _SettingRow(
                        icon: Icons.group_add_outlined,
                        title: ref.t('f_invite'),
                        onTap: () => context.push('/invite'),
                      ),
                      _SettingRow(
                        icon: Icons.apartment_rounded,
                        title: ref.t('d_view_org'),
                        onTap: () => context.push('/org/${r.orgId ?? 1}'),
                      ),
                      _SettingRow(
                        icon: Icons.logout_rounded,
                        title: ref.t('d_sign_out'),
                        color: M.danger,
                        last: true,
                        onTap: () async {
                          await ref.read(sessionProvider.notifier).logout();
                          if (!context.mounted) return;
                          context.go('/intro');
                        },
                      ),
                    ],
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

class _ImpactTile extends StatelessWidget {
  const _ImpactTile({
    required this.value,
    required this.label,
    required this.icon,
  });
  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Expanded(
    child: AppCard(
      padding: const EdgeInsets.all(Gap.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: M.secondary),
          const SizedBox(height: Gap.s8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppText.title(context).copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: Gap.s4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(context),
          ),
        ],
      ),
    ),
  );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.color,
    this.last = false,
  });
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;
  final bool last;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(
        horizontal: Gap.s16,
        vertical: Gap.s4,
      ),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: M.cardBorder)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: color ?? M.secondary),
          const SizedBox(width: Gap.s12),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(context).copyWith(
                color: color ?? M.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          trailing ??
              (onTap != null
                  ? Icon(Icons.chevron_right_rounded, color: M.muted)
                  : const SizedBox.shrink()),
        ],
      ),
    ),
  );
}

/// 270 degree gauge ring.
class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.stroke,
  });
  final double progress;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2 + 2);
    const start = math.pi * 0.75;
    const sweep = math.pi * 1.5;
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, p(track));
    final v = sweep * progress.clamp(0.0, 1.0);
    if (v > 0) canvas.drawArc(rect, start, v, false, p(color));
  }

  @override
  bool shouldRepaint(_ArcPainter o) =>
      o.progress != progress || o.color != color || o.track != track;
}
