import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/glyphs.dart';
import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';

/// Static placeholder block. No shimmer: nothing loops forever.
class SkeletonBox extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const SkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = Gap.cardRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: M.raised,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Gap.screen,
        Gap.s16,
        Gap.screen,
        Gap.s32,
      ),
      children: const [
        SkeletonBox(height: 56, radius: Gap.buttonRadius),
        SizedBox(height: Gap.s16),
        SkeletonBox(height: 170),
        SizedBox(height: Gap.s12),
        SkeletonBox(height: 150),
        SizedBox(height: Gap.s12),
        SkeletonBox(height: 84),
        SizedBox(height: Gap.s12),
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 88)),
            SizedBox(width: Gap.s12),
            Expanded(child: SkeletonBox(height: 88)),
            SizedBox(width: Gap.s12),
            Expanded(child: SkeletonBox(height: 88)),
          ],
        ),
      ],
    );
  }
}

class ListSkeleton extends StatelessWidget {
  final int count;
  final double itemHeight;

  const ListSkeleton({super.key, this.count = 4, this.itemHeight = 128});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        Gap.screen,
        Gap.s16,
        Gap.screen,
        Gap.s32,
      ),
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: Gap.s12),
      itemBuilder: (_, _) => SkeletonBox(height: itemHeight),
    );
  }
}

/// [icon] is an [IconData] or a legacy emoji key understood by [glyphFor].
class EmptyStateView extends StatelessWidget {
  final Object icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = icon is IconData ? icon as IconData : glyphFor('$icon');
    return _StateLayout(
      badge: _Badge(icon: glyph, fg: M.primaryInk, bg: M.primaryGreenSoft),
      title: title,
      message: subtitle,
      action: actionLabel != null && onAction != null
          ? PrimaryButton(label: actionLabel!, onPressed: onAction)
          : null,
    );
  }
}

class ErrorStateView extends ConsumerWidget {
  final String? title;
  final String? message;
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    this.title,
    this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StateLayout(
      badge: _Badge(
        icon: Icons.wifi_off_rounded,
        fg: M.danger,
        bg: M.dangerSoft,
      ),
      title: title ?? ref.t('m_err_title'),
      message: message ?? ref.t('m_err_body'),
      action: SecondaryButton(
        label: ref.t('m_try_again'),
        icon: Icons.refresh_rounded,
        onPressed: onRetry,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.fg, required this.bg});
  final IconData icon;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
    child: Icon(icon, color: fg, size: 28),
  );
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.badge,
    required this.title,
    required this.message,
    this.action,
  });

  final Widget badge;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.screen,
          vertical: Gap.s32,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              badge,
              const SizedBox(height: Gap.s16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.headline(context).copyWith(color: M.ink),
              ),
              const SizedBox(height: Gap.s4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.body(context).copyWith(color: M.secondary),
              ),
              if (action != null) ...[
                const SizedBox(height: Gap.s24),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
