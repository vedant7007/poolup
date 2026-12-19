import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PoolUpColors {
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color primaryGreenDark = Color(0xFF15803D);
  static const Color primaryGreenSoft = Color(0xFFDCFCE7);
  static const Color streakOrange = Color(0xFFF97316);
  static const Color streakOrangeSoft = Color(0xFFFFEDD5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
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
    final poppinsFamily = GoogleFonts.poppins().fontFamily;

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: PoolUpColors.background,
      fontFamily: interFamily,
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: PoolUpColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: PoolUpColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: PoolUpColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: poppinsFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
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
      ),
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
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: PoolUpColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PoolUpColors.primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: PoolUpColors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
