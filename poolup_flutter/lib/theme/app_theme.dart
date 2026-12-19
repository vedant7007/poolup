import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/locale_provider.dart' show scriptFallbacks;

/// One set of colours. [PoolUpColors] reads whichever is active.
class PoolUpPalette {
  const PoolUpPalette({
    required this.brightness,
    required this.primaryGreen,
    required this.primaryPressed,
    required this.limeInk,
    required this.primaryGreenSoft,
    required this.accent,
    required this.onAccent,
    required this.streakOrange,
    required this.streakFill,
    required this.streakOrangeSoft,
    required this.surface,
    required this.raised,
    required this.background,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.warning,
    required this.onLime,
    required this.dot,
    required this.extrudeDeep,
  });

  final Brightness brightness;
  final Color primaryGreen,
      primaryPressed,
      limeInk,
      primaryGreenSoft,
      accent,
      onAccent,
      streakOrange,
      streakFill,
      streakOrangeSoft,
      surface,
      raised,
      background,
      border,
      textPrimary,
      textSecondary,
      textMuted,
      danger,
      dangerSoft,
      info,
      warning,
      onLime,
      dot,
      extrudeDeep;

  /// Metro Night (dark).
  static const night = PoolUpPalette(
    brightness: Brightness.dark,
    primaryGreen: Color(0xFFC6FF3D),
    primaryPressed: Color(0xFFA8E01F),
    limeInk: Color(0xFFC6FF3D),
    primaryGreenSoft: Color(0xFF1E2814),
    accent: Color(0xFFC6FF3D),
    onAccent: Color(0xFF0A0D14),
    streakOrange: Color(0xFFFF7A3D),
    streakFill: Color(0xFFF97316),
    streakOrangeSoft: Color(0xFF2A1A12),
    surface: Color(0xFF121826),
    raised: Color(0xFF1A2233),
    background: Color(0xFF0A0D14),
    border: Color(0xFF263047),
    textPrimary: Color(0xFFF4F1EA),
    textSecondary: Color(0xFFB8BFCC),
    textMuted: Color(0xFF8A94A8),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF2A1416),
    info: Color(0xFF38BDF8),
    warning: Color(0xFFFBBF24),
    onLime: Color(0xFF0A0D14),
    dot: Color(0x0DF4F1EA),
    extrudeDeep: Color(0xFF7A2A0C),
  );

  /// Day (light, default).
  static const day = PoolUpPalette(
    brightness: Brightness.light,
    primaryGreen: Color(0xFF16A34A),
    primaryPressed: Color(0xFF15803D),
    limeInk: Color(0xFF15803D),
    primaryGreenSoft: Color(0xFFDCFCE7),
    accent: Color(0xFFC6FF3D),
    onAccent: Color(0xFF0B0D12),
    streakOrange: Color(0xFFEA580C),
    streakFill: Color(0xFFF97316),
    streakOrangeSoft: Color(0xFFFFEDD5),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF3F3EF),
    background: Color(0xFFFAFAF7),
    border: Color(0xFFECECE6),
    textPrimary: Color(0xFF0B0D12),
    textSecondary: Color(0xFF5B6170),
    textMuted: Color(0xFF8A8F9A),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0xFFFEE2E2),
    info: Color(0xFF0284C7),
    warning: Color(0xFFD97706),
    onLime: Color(0xFFFFFFFF),
    dot: Color(0x00000000),
    extrudeDeep: Color(0xFFFDBA74),
  );
}

/// Colour tokens. Static getters over the active palette.
class PoolUpColors {
  /// Active palette. Set by the app root before the tree builds; the root
  /// keys the tree on brightness so everything repaints on a switch.
  static PoolUpPalette active = PoolUpPalette.day;
  static PoolUpPalette get _p => active;

  static bool get isDark => _p.brightness == Brightness.dark;

  // ---- Semantic names (prefer these in new code) ----
  /// Primary action fill (light: brand green, dark: lime).
  static Color get primary => _p.primaryGreen;
  static Color get primaryPressed => _p.primaryPressed;

  /// Text/icons on [primary].
  static Color get onPrimary => _p.onLime;

  /// Primary-coloured text, icons, rings on normal backgrounds.
  static Color get primaryInk => _p.limeInk;

  /// Lime highlight. Small fills behind [onAccent] text only.
  static Color get accent => _p.accent;
  static Color get onAccent => _p.onAccent;
  static Color get ink => _p.textPrimary;
  static Color get secondary => _p.textSecondary;
  static Color get muted => _p.textMuted;
  static Color get card => _p.surface;
  static Color get cardBorder => _p.border;
  static Color get success => _p.primaryGreen;
  static Color get successInk => _p.limeInk;

  /// Streak orange as a fill (use [streakOrange] for text).
  static Color get streakFill => _p.streakFill;

  // ---- Legacy names (kept working) ----
  static Color get primaryGreen => _p.primaryGreen;
  static Color get primaryGreenDark => _p.limeInk;
  static Color get limeInk => _p.limeInk;
  static Color get primaryGreenSoft => _p.primaryGreenSoft;
  static Color get streakOrange => _p.streakOrange;
  static Color get streakOrangeSoft => _p.streakOrangeSoft;
  static Color get surface => _p.surface;
  static Color get raised => _p.raised;
  static Color get background => _p.background;
  static Color get border => _p.border;
  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textMuted => _p.textMuted;
  static Color get danger => _p.danger;
  static Color get dangerSoft => _p.dangerSoft;
  static Color get info => _p.info;
  static Color get warning => _p.warning;
  static Color get streakRed => _p.danger;
  static Color get onLime => _p.onLime;
  static Color get dot => _p.dot;
  static Color get grain => const Color(0x00000000);
  static Color get extrudeDeep => _p.extrudeDeep;

  static LinearGradient get hero => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [raised, surface],
  );
  static LinearGradient get streak => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [streakFill, streakOrange],
  );

  /// Card elevation. Light: soft 2-layer shadow. Dark: none (hairline only).
  static List<BoxShadow> get softShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0A0B0D12),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x0F0B0D12),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ];
  static List<BoxShadow> get cardShadow => softShadow;

  /// Faint glow for the one hero element. Dark only; light gets the soft
  /// shadow instead.
  static List<BoxShadow> get limeGlow => isDark
      ? [BoxShadow(color: primaryGreen.withAlpha(0x2C), blurRadius: 12)]
      : softShadow;
}

/// 4pt spacing grid and layout constants.
abstract final class Gap {
  static const double s4 = 4, s8 = 8, s12 = 12, s16 = 16, s24 = 24, s32 = 32;
  static const double screen = 20;
  static const double cardRadius = 20;
  static const double buttonHeight = 52;
  static const double buttonRadius = 14;
  static const double minTap = 48;
  static const double navHeight = 64;
}

/// Motion tokens.
abstract final class Motion {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 300);
  static const curve = Curves.easeOutCubic;
}

/// Type scale. Inter everywhere; Unbounded only via [heroNumber].
abstract final class AppText {
  static TextTheme _t(BuildContext c) => Theme.of(c).textTheme;

  /// 34/40 w700.
  static TextStyle display(BuildContext c) => _t(c).displaySmall!;

  /// 22/28 w600.
  static TextStyle title(BuildContext c) => _t(c).titleLarge!;

  /// 17/24 w600.
  static TextStyle headline(BuildContext c) => _t(c).titleMedium!;

  /// 15/22 w400.
  static TextStyle body(BuildContext c) => _t(c).bodyLarge!;

  /// 13/18 w500.
  static TextStyle label(BuildContext c) => _t(c).labelLarge!;

  /// 12/16 w400, secondary colour.
  static TextStyle caption(BuildContext c) => _t(c).bodySmall!;

  /// 11 w600 +0.6 caps section label, secondary colour. Write the text in caps.
  static TextStyle sectionLabel(BuildContext c) => _t(c).labelSmall!;

  /// Unbounded for 1–2 hero numbers per screen (streak, points).
  static TextStyle heroNumber({double size = 48, Color? color}) =>
      GoogleFonts.unbounded(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.1,
        color: color ?? PoolUpColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

/// Fade + 8px slide-up page transition.
class FadeUpPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeUpPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final a = CurvedAnimation(parent: animation, curve: Motion.curve);
    return FadeTransition(
      opacity: a,
      child: AnimatedBuilder(
        animation: a,
        builder: (_, c) =>
            Transform.translate(offset: Offset(0, 8 * (1 - a.value)), child: c),
        child: child,
      ),
    );
  }
}

class PoolUpTheme {
  static ThemeData light() => _build(PoolUpPalette.day);
  static ThemeData dark() => _build(PoolUpPalette.night);

  static ThemeData _build(PoolUpPalette pal) {
    final prev = PoolUpColors.active;
    PoolUpColors.active = pal;
    try {
      return _theme(pal.brightness);
    } finally {
      PoolUpColors.active = prev;
    }
  }

  static ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: PoolUpColors.primary,
      brightness: brightness,
      primary: PoolUpColors.primary,
      onPrimary: PoolUpColors.onPrimary,
      secondary: PoolUpColors.streakFill,
      onSurface: PoolUpColors.ink,
      onSurfaceVariant: PoolUpColors.secondary,
      error: PoolUpColors.danger,
      surface: PoolUpColors.card,
      outline: PoolUpColors.cardBorder,
      outlineVariant: PoolUpColors.cardBorder,
    );

    final inter = GoogleFonts.inter().fontFamily;
    final emoji = GoogleFonts.notoColorEmoji().fontFamily!;

    TextStyle s(double size, double line, FontWeight w, Color color,
            [double spacing = 0]) =>
        TextStyle(
          fontFamily: inter,
          fontSize: size,
          height: line / size,
          fontWeight: w,
          letterSpacing: spacing,
          color: color,
        );

    final ink = PoolUpColors.ink, sec = PoolUpColors.secondary;
    final display = s(34, 40, FontWeight.w700, ink);
    final title = s(22, 28, FontWeight.w600, ink);
    final headline = s(17, 24, FontWeight.w600, ink);
    final body = s(15, 22, FontWeight.w400, ink);
    final label = s(13, 18, FontWeight.w500, ink);
    final caption = s(12, 16, FontWeight.w400, sec);
    final textTheme = TextTheme(
      displayLarge: display,
      displayMedium: display,
      displaySmall: display,
      headlineLarge: title,
      headlineMedium: title,
      headlineSmall: s(20, 26, FontWeight.w600, ink),
      titleLarge: title,
      titleMedium: headline,
      titleSmall: s(15, 22, FontWeight.w600, ink),
      bodyLarge: body,
      bodyMedium: s(14, 20, FontWeight.w400, sec),
      bodySmall: caption,
      labelLarge: label,
      labelMedium: s(12, 16, FontWeight.w500, sec),
      labelSmall: s(11, 14, FontWeight.w600, sec, 0.6),
    ).apply(fontFamilyFallback: [emoji, ...scriptFallbacks()]);

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Gap.buttonRadius),
    );
    final buttonText = s(15, 20, FontWeight.w600, ink);
    const transitions = FadeUpPageTransitionsBuilder();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: inter,
      textTheme: textTheme,
      canvasColor: PoolUpColors.background,
      scaffoldBackgroundColor: Colors.transparent,
      dividerColor: PoolUpColors.cardBorder,
      dividerTheme: DividerThemeData(
        color: PoolUpColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      splashFactory: InkSparkle.splashFactory,
      iconTheme: IconThemeData(color: ink, size: 22),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: transitions,
          TargetPlatform.iOS: transitions,
          TargetPlatform.windows: transitions,
          TargetPlatform.macOS: transitions,
          TargetPlatform.linux: transitions,
          TargetPlatform.fuchsia: transitions,
        },
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PoolUpColors.isDark ? PoolUpColors.raised : ink,
        contentTextStyle: s(
          14,
          20,
          FontWeight.w500,
          PoolUpColors.isDark ? ink : Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: PoolUpColors.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PoolUpColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: title,
        contentTextStyle: s(15, 22, FontWeight.w400, sec),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PoolUpColors.raised,
        side: BorderSide(color: PoolUpColors.cardBorder),
        labelStyle: label,
        shape: const StadiumBorder(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: headline,
        iconTheme: IconThemeData(color: ink),
      ),
      cardTheme: CardThemeData(
        color: PoolUpColors.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Gap.cardRadius),
          side: BorderSide(color: PoolUpColors.cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: Gap.navHeight,
        elevation: 0,
        backgroundColor: PoolUpColors.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: PoolUpColors.primary.withAlpha(0x1F),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (st) => IconThemeData(
            size: 24,
            color: st.contains(WidgetState.selected)
                ? PoolUpColors.primaryInk
                : PoolUpColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected)
              ? s(12, 16, FontWeight.w600, PoolUpColors.primaryInk)
              : s(12, 16, FontWeight.w500, PoolUpColors.muted),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PoolUpColors.primaryInk,
          minimumSize: const Size(Gap.minTap, Gap.minTap),
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primary,
          foregroundColor: PoolUpColors.onPrimary,
          minimumSize: const Size(double.infinity, Gap.buttonHeight),
          elevation: 0,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PoolUpColors.primary,
          foregroundColor: PoolUpColors.onPrimary,
          minimumSize: const Size(double.infinity, Gap.buttonHeight),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(double.infinity, Gap.buttonHeight),
          side: BorderSide(color: PoolUpColors.cardBorder),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PoolUpColors.card,
        hintStyle: s(15, 22, FontWeight.w400, PoolUpColors.muted),
        labelStyle: s(15, 22, FontWeight.w400, sec),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Gap.buttonRadius),
          borderSide: BorderSide(color: PoolUpColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Gap.buttonRadius),
          borderSide: BorderSide(color: PoolUpColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Gap.buttonRadius),
          borderSide: BorderSide(color: PoolUpColors.primaryInk, width: 1.5),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: PoolUpColors.primary,
        linearTrackColor: PoolUpColors.raised,
      ),
    );
  }
}
