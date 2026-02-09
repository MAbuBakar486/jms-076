import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Common
  static const Color primary = Color(0xFF3D7BFF); // Blue
  static const Color secondary = Color(0xFF00C6FF); // Cyan-ish
  static const Color accent = Colors.deepPurple;

  // Light Mode
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color surfaceLight = Colors.white;
  static const Color textMainLight = Colors.black87;
  static const Color textSubLight = Colors.black54;
  static const Color cardBorderLight = Color(0xFFE0E0E0);

  // Dark Mode
  static const Color backgroundDark = Color(0xFF0B0F1A);
  static const Color surfaceDark = Color(0xFF1C233A); // Glass card bg approx
  static const Color textMainDark = Colors.white;
  static const Color textSubDark = Colors.white54;
  static const Color cardBorderDark = Colors.white10;

  // Status
  static const Color success = Colors.greenAccent;
  static const Color warning = Colors.orangeAccent;
  static const Color error = Colors.redAccent;
  static const Color info = Colors.blueAccent;

  // Glass
  static final Color glassLight = Colors.white.withOpacity(0.7);
  static final Color glassDark = const Color(0xFF1E293B).withOpacity(0.7);
}

class AppThemes {
  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    cardColor: AppColors.surfaceLight,
    dividerColor: AppColors.cardBorderLight,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surfaceLight,
      error: AppColors.error,
    ),
    textTheme: GoogleFonts.manropeTextTheme().copyWith(
      titleLarge: GoogleFonts.sora(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: AppColors.textMainLight,
      ),
      bodyLarge: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textMainLight,
      ),
      bodyMedium: GoogleFonts.manrope(
        color: AppColors.textSubLight,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundLight,
      foregroundColor: AppColors.textMainLight,
      elevation: 0,
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    cardColor: AppColors.surfaceDark,
    dividerColor: AppColors.cardBorderDark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surfaceDark,
      error: AppColors.error,
    ),
    textTheme: GoogleFonts.manropeTextTheme().copyWith(
      titleLarge: GoogleFonts.sora(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: AppColors.textMainDark,
      ),
      bodyLarge: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textMainDark,
      ),
      bodyMedium: GoogleFonts.manrope(
        color: AppColors.textSubDark,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundDark,
      foregroundColor: AppColors.textMainDark,
      elevation: 0,
    ),
  );
}
