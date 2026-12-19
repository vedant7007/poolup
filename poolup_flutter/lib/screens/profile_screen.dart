import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../design/glyphs.dart';
import '../design/metro.dart';
import '../models/models.dart' as m;
import '../providers/app_providers.dart';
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

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _setWomenOnly(m.Rider rider, bool v) async {
    await ref.read(repoProvider).updateProfile(rider.copyWith(womenOnly: v));
    ref.invalidate(dashboardProvider);
  }

  Future<void> _verifyOrg(m.Rider rider) async {
    final ctrl = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: M.surface,
        title: Text('Verify org email', style: heading(18)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'you@college.edu'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: heading(14, color: M.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: Text('Verify', style: heading(14, color: M.limeInk)),
          ),
        ],
      ),
    );
    if (email == null || !email.contains('@') || !mounted) return;
    try {
      await ref.read(repoProvider).verifyOrgEmail(rider.id, email);
      ref.invalidate(dashboardProvider);
      if (mounted) _snack('Org email verified');
    } catch (_) {
      if (mounted) _snack('Couldn\'t verify that email');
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
      backgroundColor: M.surface,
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
                Text('Profile settings', style: heading(22)),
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
                Text('VEHICLE', style: overline()),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: m.VehicleType.values.map((v) {
                    return ChoiceChip(
                      label: Text(v.name.toUpperCase()),
                      selected: vehicle == v,
                      selectedColor: M.primaryGreen,
                      labelStyle: overline(
                        color: vehicle == v ? M.onLime : M.textMuted,
                      ),
                      onSelected: (_) => setModalState(() => vehicle = v),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Women-only pooling', style: heading(15)),
                  value: womenOnly,
                  activeThumbColor: M.onLime,
                  activeTrackColor: M.primaryGreen,
                  onChanged: (v) => setModalState(() => womenOnly = v),
                ),
                const SizedBox(height: 14),
                LimeButton(
                  label: 'Save settings',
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
      if (mounted) _snack('Settings updated');
    }
  }

  void _showBadge(m.Badge b) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: M.surface,
        icon: GlyphBadge(b.icon, size: 56),
        title: Text(b.title, style: heading(18)),
        content: Text(
          '${b.description}\n\nRequirement: ${b.requirement ?? 'Complete rides'}',
          style: heading(14, color: M.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Close', style: heading(14, color: M.limeInk)),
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
        backgroundColor: Colors.transparent,
        title: Text('Profile', style: heading(20)),
        actions: [
          IconButton(
            tooltip: 'Admin metrics',
            icon: Icon(Icons.analytics_outlined, color: M.textMuted),
            onPressed: () => context.push('/admin'),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: dashAsync.when(
          loading: () => const DashboardSkeleton(),
          error: (_, _) => ErrorStateView(
            title: 'Couldn\'t load profile',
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
                ? M.limeInk
                : r.reliability >= 50
                ? M.streakOrange
                : M.danger;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                // Header
                Enter(
                  child: HairCard(
                    glow: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 76,
                              height: 76,
                              child: CustomPaint(
                                painter: _ArcPainter(
                                  progress: tierProgress,
                                  color: M.limeInk,
                                  stroke: 4,
                                ),
                                child: Center(
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: M.raised,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      _initials(r.name),
                                      style: displayStyle(
                                        20,
                                        color: M.limeInk,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: heading(22),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () => context.push(
                                          '/org/${r.orgId ?? 1}',
                                        ),
                                        child: Text(
                                          ref
                                                  .watch(orgsProvider)
                                                  .value
                                                  ?.where(
                                                    (o) => o.id == r.orgId,
                                                  )
                                                  .firstOrNull
                                                  ?.name ??
                                              'Your organisation',
                                          style: heading(
                                            13,
                                            color: M.textMuted,
                                          ),
                                        ),
                                      ),
                                      if (r.orgVerified)
                                        SignalChip(
                                          'Verified',
                                          color: M.info,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Flexible(child: SignalChip(dash.tier)),
                            const Spacer(),
                            Text(
                              '${r.lifetimePoints} / ${dash.nextTierAt}',
                              style: displayStyle(14, color: M.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Reliability gauge
                Enter(
                  index: 1,
                  child: HairCard(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: CustomPaint(
                            painter: _ArcPainter(
                              progress: r.reliability / 100,
                              color: relColor,
                              stroke: 8,
                              gauge: true,
                            ),
                            child: Center(
                              child: Text(
                                '${r.reliability}',
                                style: displayStyle(26, color: relColor),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('RELIABILITY', style: overline()),
                              const SizedBox(height: 6),
                              Text(
                                'On-time check-ins (+2) build trust. Late cancels (−5) and no-shows (−10) reduce matching priority.',
                                style: heading(12, color: M.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                // Impact
                Text('IMPACT', style: overline()),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _ImpactTile(
                      value: '₹${r.moneySaved.round()}',
                      label: 'SAVED',
                      color: M.limeInk,
                    ),
                    const SizedBox(width: 10),
                    _ImpactTile(
                      value: r.co2SavedKg.toStringAsFixed(1),
                      label: 'KG CO₂',
                      color: M.info,
                    ),
                    const SizedBox(width: 10),
                    _ImpactTile(
                      value: '${r.kmPooled.round()}',
                      label: 'KM POOLED',
                      color: M.streakOrange,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                // Badges
                Text('BADGES', style: overline()),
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
                          mainAxisExtent: 104,
                        ),
                    itemBuilder: (context, i) {
                      final b = _allBadges[i];
                      final unlocked = earnedCodes.contains(b.code);
                      return PressScale(
                        onTap: () => _showBadge(b),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: M.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: unlocked
                                  ? M.primaryGreen.withAlpha(120)
                                  : M.border,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GlyphBadge(b.icon, size: 40, dimmed: !unlocked),
                              const SizedBox(height: 6),
                              Text(
                                b.title.toUpperCase(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: overline(
                                  color: unlocked
                                      ? M.textPrimary
                                      : M.textMuted,
                                ).copyWith(fontSize: 9, letterSpacing: 0.8),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 22),
                // Referral
                HairCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('REFER & EARN', style: overline()),
                      const SizedBox(height: 6),
                      Text(
                        'You both get +100 points when eligible.',
                        style: heading(13, color: M.textMuted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: M.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: M.border),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  r.referralCode,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: M.limeInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: 'Copy',
                            style: IconButton.styleFrom(
                              foregroundColor: M.textPrimary,
                              side: BorderSide(color: M.border),
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: r.referralCode),
                              );
                              _snack('Referral code copied!');
                            },
                            icon: const Icon(Icons.copy_rounded),
                          ),
                          IconButton.filled(
                            tooltip: 'Share',
                            style: IconButton.styleFrom(
                              backgroundColor: M.primaryGreen,
                              foregroundColor: M.onLime,
                            ),
                            onPressed: () async {
                              final msg =
                                  'Join me on PoolUp, code ${r.referralCode}. We both get +100 points when eligible.';
                              try {
                                await SharePlus.instance.share(
                                  ShareParams(text: msg),
                                );
                              } catch (_) {
                                await Clipboard.setData(
                                  ClipboardData(text: msg),
                                );
                                if (context.mounted) {
                                  _snack('Invite message copied to clipboard!');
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
                if (_pointsHistory.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text('POINTS HISTORY', style: overline()),
                  const SizedBox(height: 10),
                  HairCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (final p in _pointsHistory)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.reason,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: heading(14),
                                  ),
                                ),
                                Text(
                                  '+${p.delta}',
                                  style: displayStyle(
                                    14,
                                    color: M.limeInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                // Settings
                Text('SETTINGS', style: overline()),
                const SizedBox(height: 10),
                HairCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingRow(
                        icon: Icons.shield_moon_rounded,
                        title: 'Women-only pooling',
                        trailing: Switch(
                          value: r.womenOnly,
                          activeThumbColor: M.onLime,
                          activeTrackColor: M.primaryGreen,
                          inactiveTrackColor: M.raised,
                          onChanged: (v) => _setWomenOnly(r, v),
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.alternate_email_rounded,
                        title: r.orgVerified
                            ? 'Org email verified'
                            : 'Verify org email',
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
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        title: 'Theme',
                        trailing: DropdownButtonHideUnderline(
                          child: DropdownButton<ThemeMode>(
                            value: ref.watch(themeModeProvider),
                            borderRadius: BorderRadius.circular(14),
                            dropdownColor: M.surface,
                            itemHeight: 48,
                            style: heading(14, color: M.textSecondary),
                            iconEnabledColor: M.textMuted,
                            onChanged: (m) {
                              if (m != null) {
                                ref.read(themeModeProvider.notifier).set(m);
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: ThemeMode.system,
                                child: Text('System'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.light,
                                child: Text('Light'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.dark,
                                child: Text('Dark'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.tune_rounded,
                        title: 'UPI, vehicle & preferences',
                        onTap: () => _editSettings(r),
                      ),
                      _SettingRow(
                        icon: Icons.apartment_rounded,
                        title: 'View organisation',
                        onTap: () => context.push('/org/${r.orgId ?? 1}'),
                      ),
                      _SettingRow(
                        icon: Icons.logout_rounded,
                        title: 'Sign out',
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

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  final s = parts.take(2).map((p) => p[0].toUpperCase()).join();
  return s.isEmpty ? '?' : s;
}

class _ImpactTile extends StatelessWidget {
  const _ImpactTile({
    required this.value,
    required this.label,
    required this.color,
  });
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: HairCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: displayStyle(24, color: color)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: overline().copyWith(fontSize: 10, letterSpacing: 1),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: M.border)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? M.textMuted),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: heading(15, color: color))),
          trailing ??
              (onTap != null
                  ? Icon(Icons.chevron_right_rounded, color: M.textMuted)
                  : const SizedBox.shrink()),
        ],
      ),
    ),
  );
}

/// Ring progress: full circle, or a 270° gauge with a glow when [gauge].
class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.progress,
    required this.color,
    required this.stroke,
    this.gauge = false,
  });
  final double progress;
  final Color color;
  final double stroke;
  final bool gauge;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2 + 2);
    final start = gauge ? math.pi * 0.75 : -math.pi / 2;
    final sweep = gauge ? math.pi * 1.5 : math.pi * 2;
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, p(M.border));
    final v = sweep * progress.clamp(0.0, 1.0);
    if (v <= 0) return;
    if (gauge) {
      canvas.drawArc(
        rect,
        start,
        v,
        false,
        p(color.withAlpha(90))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawArc(rect, start, v, false, p(color));
  }

  @override
  bool shouldRepaint(_ArcPainter o) =>
      o.progress != progress || o.color != color;
}
