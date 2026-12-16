import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core Big-Tech Medical Palette
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryTealDark = Color(0xFF0F766E);
  static const Color secondaryTeal = Color(0xFF14B8A6);
  static const Color tealSurface = Color(0xFFF0FDFA);

  static const Color alertRed = Color(0xFFEF4444);
  static const Color alertRedSoft = Color(0xFFFEF2F2);
  static const Color safeGreen = Color(0xFF10B981);
  static const Color safeGreenSoft = Color(0xFFECFDF5);
  static const Color warnAmber = Color(0xFFF59E0B);
  static const Color warnAmberSoft = Color(0xFFFFFBEB);

  static const Color darkNavy = Color(0xFF0F172A);
  static const Color slateText = Color(0xFF334155);
  static const Color mutedText = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color softGrey = Color(0xFFF8FAFC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F172A), Color(0xFF115E59), Color(0xFF0D9488)],
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryTeal,
      primary: primaryTeal,
      secondary: secondaryTeal,
      surface: surfaceWhite,
      error: alertRed,
    ),
    scaffoldBackgroundColor: softGrey,
    primaryColor: primaryTeal,

    // Typography
    textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: darkNavy,
      displayColor: darkNavy,
    ),

    // Clean Flat AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: softGrey,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        color: darkNavy,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      iconTheme: const IconThemeData(color: darkNavy, size: 22),
    ),

    // Primary Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryTeal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: primaryTeal.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Input Fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceWhite,
      hintStyle: const TextStyle(color: mutedText, fontSize: 14),
      labelStyle: const TextStyle(color: mutedText, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryTeal, width: 1.5),
      ),
    ),

    // Cards
    cardTheme: CardThemeData(
      color: surfaceWhite,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: borderLight, width: 1),
      ),
    ),

    // Sliders
    sliderTheme: SliderThemeData(
      activeTrackColor: primaryTeal,
      inactiveTrackColor: primaryTeal.withValues(alpha: 0.15),
      thumbColor: primaryTeal,
      overlayColor: primaryTeal.withValues(alpha: 0.12),
      trackHeight: 5,
      valueIndicatorColor: darkNavy,
      valueIndicatorTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    ),

    // SnackBars
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: darkNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentTextStyle: GoogleFonts.plusJakartaSans(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: borderLight,
      thickness: 1,
      space: 24,
    ),
  );
}
