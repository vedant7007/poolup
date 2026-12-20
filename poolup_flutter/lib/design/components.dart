import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/back_home.dart';

/// Core PoolUp components. Colours come from [PoolUpColors], sizes from [Gap],
/// text from [AppText]. See lib/design/README.md.

typedef _C = PoolUpColors;

bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Scales to 0.98 while pressed (150 ms).
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: Motion.fast,
        curve: Motion.curve,
        child: widget.child,
      ),
    );
  }
}

/// Card: radius 20. Light: white + 1px border + soft shadow. Dark: surface +
/// hairline. [highlight] draws a primary border (the one hero card).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.s16),
    this.highlight = false,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlight;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Gap.cardRadius);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? _C.card,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? (highlight ? _C.primaryInk : _C.cardBorder),
        ),
        boxShadow: highlight ? _C.limeGlow : _C.cardShadow,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PressScale(onTap: onTap, child: card);
  }
}

/// Full-width primary action: 52 high, radius 14, spinner while [loading].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.color,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  /// Fill override (e.g. [PoolUpColors.danger]). Defaults to primary.
  final Color? color;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final bg = color ?? _C.primary;
    final fg = foreground ?? (color == null ? _C.onPrimary : Colors.white);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        onTap: enabled ? onPressed : null,
        child: AnimatedOpacity(
          opacity: enabled || loading ? 1 : 0.45,
          duration: Motion.fast,
          child: Container(
            // Grows for a second line (long Telugu label, large text)
            // instead of cutting the label off.
            constraints: const BoxConstraints(minHeight: Gap.buttonHeight),
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.s16,
              vertical: Gap.s8,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(Gap.buttonRadius),
            ),
            child: loading
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : _ButtonLabel(label: label, icon: icon, color: fg),
          ),
        ),
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({required this.label, this.icon, required this.color});
  final String label;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[
        Icon(icon, color: color, size: 20),
        const SizedBox(width: Gap.s8),
      ],
      Flexible(
        child: Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: AppText.headline(
            context,
          ).copyWith(fontSize: 15, height: 20 / 15, color: color),
        ),
      ),
    ],
  );
}

/// Outlined full-width button, same size as [PrimaryButton].
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Text/icon colour. Defaults to ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? _C.ink;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        onTap: onPressed,
        child: AnimatedOpacity(
          opacity: onPressed != null ? 1 : 0.45,
          duration: Motion.fast,
          child: Container(
            // Grows for a second line (long Telugu label, large text)
            // instead of cutting the label off.
            constraints: const BoxConstraints(minHeight: Gap.buttonHeight),
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.s16,
              vertical: Gap.s8,
            ),
            decoration: BoxDecoration(
              color: _C.card,
              borderRadius: BorderRadius.circular(Gap.buttonRadius),
              border: Border.all(color: _C.cardBorder),
            ),
            child: _ButtonLabel(label: label, icon: icon, color: fg),
          ),
        ),
      ),
    );
  }
}

/// Inline text action in primary ink, 48px tap target.
class TextLink extends StatelessWidget {
  const TextLink(this.label, {super.key, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: Gap.s8),
      textStyle: AppText.label(context).copyWith(fontWeight: FontWeight.w600),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (icon != null) ...[
          const SizedBox(width: Gap.s4),
          Icon(icon, size: 16),
        ],
      ],
    ),
  );
}

/// Label + value (+ optional icon) stat, sits inside an [AppCard] or alone.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.card = true,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// Icon/value tint. Defaults to ink.
  final Color? color;

  /// Wrap in an [AppCard].
  final bool card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: color ?? _C.secondary),
          const SizedBox(height: Gap.s8),
        ],
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.title(context).copyWith(
            color: color ?? _C.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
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
    );
    if (!card) return content;
    return AppCard(onTap: onTap, child: content);
  }
}

/// Section title with an optional trailing action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.caps = false,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Small caps label style instead of the 17px headline.
  final bool caps;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Gap.minTap,
    child: Row(
      children: [
        Expanded(
          child: Text(
            caps ? title.toUpperCase() : title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: caps
                ? AppText.sectionLabel(context)
                : AppText.headline(context),
          ),
        ),
        if (actionLabel != null) TextLink(actionLabel!, onTap: onAction),
      ],
    ),
  );
}

/// Small pill with a tinted background. Pass an ink-strength [color]
/// (primaryInk, danger, info, streakOrange, warning).
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.color, this.icon});
  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = color ?? _C.primaryInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: Gap.s4),
      decoration: BoxDecoration(
        color: c.withAlpha(_C.isDark ? 0x26 : 0x1A),
        borderRadius: BorderRadius.circular(99),
      ),
      // One Text (icon as a WidgetSpan) so a long label, for example in
      // Telugu or with large text on, ends in "..." inside the space it
      // gets instead of painting over its neighbours.
      child: Text.rich(
        TextSpan(
          children: [
            if (icon != null)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: Gap.s4),
                  child: Icon(icon, size: 14, color: c),
                ),
              ),
            TextSpan(text: label),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.caption(
          context,
        ).copyWith(color: c, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Circle with up to two initials.
class AvatarInitials extends StatelessWidget {
  const AvatarInitials(this.name, {super.key, this.size = 40, this.color});
  final String name;
  final double size;

  /// Background tint. Defaults to primary soft.
  final Color? color;

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color ?? _C.primaryGreenSoft,
      shape: BoxShape.circle,
    ),
    child: Text(
      initialsOf(name),
      style: AppText.label(context).copyWith(
        fontSize: size * 0.38,
        height: 1,
        fontWeight: FontWeight.w600,
        color: _C.primaryInk,
      ),
    ),
  );
}

/// Rounded progress bar; animates value changes over 300 ms.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.trackColor,
  });

  /// 0..1.
  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: Container(
      height: height,
      color: trackColor ?? _C.raised,
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0, 1)),
        duration: reduceMotion(context) ? Duration.zero : Motion.slow,
        curve: Motion.curve,
        builder: (_, v, _) => FractionallySizedBox(
          widthFactor: v,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color ?? _C.primary,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Settings/list row: leading icon, title, optional subtitle, trailing.
/// At least 48px (56 with subtitle).
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final fg = destructive ? _C.danger : _C.ink;
    final lead =
        leading ??
        (icon == null
            ? null
            : Icon(
                icon,
                size: 22,
                color: destructive ? _C.danger : _C.secondary,
              ));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: subtitle == null ? 48 : 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.s8),
          child: Row(
            children: [
              if (lead != null) ...[lead, const SizedBox(width: Gap.s12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppText.body(
                        context,
                      ).copyWith(color: fg, fontWeight: FontWeight.w500),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: AppText.caption(context)),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: _C.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standard screen: transparent scaffold, optional app bar title, scrolling
/// column with 20px side padding and bottom breathing room. [bottom] pins a
/// widget (usually a [PrimaryButton]) above the safe area.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.actions,
    required this.children,
    this.bottom,
    this.onRefresh,
    this.showBack,
  });

  final String? title;
  final List<Widget>? actions;
  final List<Widget> children;
  final Widget? bottom;
  final Future<void> Function()? onRefresh;

  /// Force the back button on/off. Null = automatic.
  final bool? showBack;

  @override
  Widget build(BuildContext context) {
    Widget list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        Gap.screen,
        title == null ? Gap.s16 : Gap.s8,
        Gap.screen,
        Gap.s32,
      ),
      children: children,
    );
    if (onRefresh != null) {
      list = RefreshIndicator(onRefresh: onRefresh!, child: list);
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: title == null
          ? null
          : AppBar(
              leading: showBack == false ? null : backOrHome(context),
              title: Text(title!),
              actions: actions,
              automaticallyImplyLeading: showBack ?? true,
            ),
      body: SafeArea(top: title == null, bottom: false, child: list),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s8,
                Gap.screen,
                Gap.s16,
              ),
              child: bottom!,
            ),
    );
  }
}
