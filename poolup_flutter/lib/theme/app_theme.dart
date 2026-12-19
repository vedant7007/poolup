import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// One set of Metro colours. [PoolUpColors] reads whichever is active.
class PoolUpPalette {
  const PoolUpPalette({
    required this.brightness,
    required this.primaryGreen,
    required this.limeInk,
    required this.primaryGreenSoft,
    required this.streakOrange,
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
    required this.grain,
    required this.extrudeDeep,
  });

  final Brightness brightness;
  final Color primaryGreen,
      limeInk,
      primaryGreenSoft,
      streakOrange,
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
      grain,
      extrudeDeep;

  /// Metro Night.
  static const night = PoolUpPalette(
    brightness: Brightness.dark,
    primaryGreen: Color(0xFFC6FF3D),
    limeInk: Color(0xFFC6FF3D),
    primaryGreenSoft: Color(0xFF1E2814),
    streakOrange: Color(0xFFFF6B2C),
    streakOrangeSoft: Color(0xFF2A1A12),
    surface: Color(0xFF121826),
    raised: Color(0xFF1A2233),
    background: Color(0xFF0A0D14),
    border: Color(0xFF263047),
    textPrimary: Color(0xFFF4F1EA),
    textSecondary: Color(0xFFC3C8D2),
    textMuted: Color(0xFF8A94A8),
    danger: Color(0xFFFF3D7F),
    dangerSoft: Color(0xFF2A1220),
    info: Color(0xFF3DD9FF),
    warning: Color(0xFFFFC53D),
    onLime: Color(0xFF0A0D14),
    dot: Color(0x14F4F1EA),
    grain: Color(0x0AFFFFFF),
    extrudeDeep: Color(0xFF7A2A0C),
  );

  /// Metro Day: the team's green light look.
  static const day = PoolUpPalette(
    brightness: Brightness.light,
    primaryGreen: Color(0xFF16A34A),
    limeInk: Color(0xFF15803D),
    primaryGreenSoft: Color(0xFFDCFCE7),
    streakOrange: Color(0xFFF97316),
    streakOrangeSoft: Color(0xFFFFEDD5),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF1F5F9),
    background: Color(0xFFF6F8FA),
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0xFFFEE2E2),
    info: Color(0xFF0EA5E9),
    warning: Color(0xFFD97706),
    onLime: Color(0xFFFFFFFF),
    dot: Color(0x1A0F172A),
    grain: Color(0x080F172A),
    extrudeDeep: Color(0xFFFDBA74),
  );
}

class PoolUpColors {
  /// Active palette. Set by the app root before the tree builds; the root
  /// keys the tree on brightness so everything repaints on a switch.
  static PoolUpPalette active = PoolUpPalette.night;
  static PoolUpPalette get _p => active;

  static bool get isDark => _p.brightness == Brightness.dark;

  /// Lime as a FILL (buttons, chip fill, glow). Use [limeInk] for lime text,
  /// lines, rings and icons on backgrounds.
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
  static Color get grain => _p.grain;
  static Color get extrudeDeep => _p.extrudeDeep;

  static LinearGradient get hero => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [raised, surface],
  );
  static LinearGradient get streak => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [streakOrange, streakRed],
  );

  /// Dark: hairline only. Light: a soft card shadow.
  static List<BoxShadow> get softShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ];
  static List<BoxShadow> get limeGlow => [
    BoxShadow(
      color: primaryGreen.withAlpha(isDark ? 0x59 : 0x40),
      blurRadius: 24,
    ),
  ];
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
    final baseScheme = ColorScheme.fromSeed(
      seedColor: PoolUpColors.primaryGreen,
      brightness: brightness,
      primary: PoolUpColors.primaryGreen,
      secondary: PoolUpColors.streakOrange,
      onPrimary: PoolUpColors.onLime,
      onSurface: PoolUpColors.textPrimary,
      error: PoolUpColors.danger,
      surface: PoolUpColors.surface,
    );

    final interFamily = GoogleFonts.inter().fontFamily;
    final poppinsFamily = GoogleFonts.spaceGrotesk().fontFamily;
    final displayFamily = GoogleFonts.unbounded().fontFamily;
    final emojiFamily = GoogleFonts.notoColorEmoji().fontFamily!;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      canvasColor: PoolUpColors.background,
      dividerColor: PoolUpColors.border,
      iconTheme: IconThemeData(color: PoolUpColors.textPrimary),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PoolUpColors.raised,
        contentTextStyle: TextStyle(color: PoolUpColors.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: PoolUpColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PoolUpColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PoolUpColors.raised,
        side: BorderSide(color: PoolUpColors.border),
        labelStyle: TextStyle(color: PoolUpColors.textPrimary),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: PoolUpColors.limeInk),
      ),
      colorScheme: baseScheme,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: interFamily,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: displayFamily,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: PoolUpColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: displayFamily,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: PoolUpColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: PoolUpColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: PoolUpColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: interFamily,
          color: PoolUpColors.textPrimary,
          fontSize: 15,
        ),
        bodyMedium: TextStyle(
          fontFamily: interFamily,
          color: PoolUpColors.textSecondary,
          fontSize: 14,
        ),
        labelLarge: TextStyle(
          fontFamily: interFamily,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ).apply(fontFamilyFallback: [emojiFamily]),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: PoolUpColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: PoolUpColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: PoolUpColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: PoolUpColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primaryGreen,
          foregroundColor: PoolUpColors.onLime,
          minimumSize: const Size(double.infinity, 54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: interFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PoolUpColors.textPrimary,
          minimumSize: const Size(double.infinity, 54),
          side: BorderSide(color: PoolUpColors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: interFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PoolUpColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: PoolUpColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: PoolUpColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: PoolUpColors.limeInk, width: 1.6),
        ),
      ),
    );
  }
}
