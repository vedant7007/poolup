import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PoolUpColors {
  // Metro Night palette (dark only). Names kept so every screen follows.
  static const Color primaryGreen = Color(0xFFC6FF3D); // neon lime
  static const Color primaryGreenDark = Color(0xFFC6FF3D);
  static const Color primaryGreenSoft = Color(0xFF1E2814);
  static const Color streakOrange = Color(0xFFFF6B2C);
  static const Color streakOrangeSoft = Color(0xFF2A1A12);
  static const Color surface = Color(0xFF121826);
  static const Color raised = Color(0xFF1A2233);
  static const Color background = Color(0xFF0A0D14);
  static const Color border = Color(0xFF263047);
  static const Color textPrimary = Color(0xFFF4F1EA);
  static const Color textSecondary = Color(0xFFC3C8D2);
  static const Color textMuted = Color(0xFF8A94A8);
  static const Color danger = Color(0xFFFF3D7F); // signal pink
  static const Color dangerSoft = Color(0xFF2A1220);
  static const Color info = Color(0xFF3DD9FF); // sky
  static const Color warning = Color(0xFFFFC53D);
  static const Color streakRed = Color(0xFFFF3D7F);
  static const Color onLime = Color(0xFF0A0D14);

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [raised, surface],
  );
  static const LinearGradient streak = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [streakOrange, streakRed],
  );

  /// Hairline instead of drop shadows.
  static const List<BoxShadow> softShadow = [];
  static const List<BoxShadow> limeGlow = [
    BoxShadow(color: Color(0x59C6FF3D), blurRadius: 24),
  ];
}

class PoolUpTheme {
  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: PoolUpColors.primaryGreen,
      brightness: Brightness.dark,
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
      brightness: Brightness.dark,
      canvasColor: PoolUpColors.background,
      dividerColor: PoolUpColors.border,
      iconTheme: const IconThemeData(color: PoolUpColors.textPrimary),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: PoolUpColors.raised,
        contentTextStyle: TextStyle(color: PoolUpColors.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: PoolUpColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: PoolUpColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: PoolUpColors.raised,
        side: BorderSide(color: PoolUpColors.border),
        labelStyle: TextStyle(color: PoolUpColors.textPrimary),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: PoolUpColors.primaryGreen),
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
        iconTheme: const IconThemeData(color: PoolUpColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: PoolUpColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: PoolUpColors.border, width: 1),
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
          side: const BorderSide(color: PoolUpColors.border, width: 1.2),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: PoolUpColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: PoolUpColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: PoolUpColors.primaryGreen, width: 1.6),
        ),
      ),
    );
  }
}
