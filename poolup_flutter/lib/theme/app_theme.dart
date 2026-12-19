import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PoolUpColors {
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color primaryGreenDark = Color(0xFF15803D);
  static const Color primaryGreenSoft = Color(0xFFDCFCE7);
  static const Color streakOrange = Color(0xFFF97316);
  static const Color streakOrangeSoft = Color(0xFFFFEDD5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF6F8FA);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textMuted = Color(0xFF64748B);
  static const Color info = Color(0xFF0EA5E9);
  static const Color warning = Color(0xFFF59E0B);
  static const Color streakRed = Color(0xFFEF4444);

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, info],
  );
  static const LinearGradient streak = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [streakOrange, streakRed],
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0A0F172A), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
}

class PoolUpTheme {
  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: PoolUpColors.primaryGreen,
      brightness: Brightness.light,
      primary: PoolUpColors.primaryGreen,
      secondary: PoolUpColors.streakOrange,
      surface: PoolUpColors.surface,
    );

    final interFamily = GoogleFonts.inter().fontFamily;
    final poppinsFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final emojiFamily = GoogleFonts.notoColorEmoji().fontFamily!;

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: PoolUpColors.background,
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
          fontFamily: poppinsFamily,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: PoolUpColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: poppinsFamily,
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
        backgroundColor: PoolUpColors.background,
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
        elevation: 3,
        shadowColor: const Color(0x260F172A),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEEF2F6), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primaryGreen,
          foregroundColor: Colors.white,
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
