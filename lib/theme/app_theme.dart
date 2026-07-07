import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Palette ──────────────────────────────────────────────────
const kBg = Color(0xFF0F0F1A);
const kCard = Color(0xFF1A1830);
const kCard2 = Color(0xFF221F3A);
const kPurple = Color(0xFF7C3AED);
const kViolet = Color(0xFF9F67FF);
const kCyan = Color(0xFF06B6D4);
const kEmerald = Color(0xFF10B981);
const kAmber = Color(0xFFF59E0B);
const kRed = Color(0xFFEF4444);
const kWhite = Color(0xFFF8FAFC);
const kMuted = Color(0xFF94A3B8);
const kBorder = Color(0xFF2D2B50);

// legacy aliases kept for existing screens
const kNavy = kBg;
const kCardNavy = kCard;
const kGold = kViolet;
const kGoldLight = kCyan;
const kTeal = kEmerald;

ThemeData buildAppTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.dark(
      primary: kPurple,
      secondary: kCyan,
      tertiary: kAmber,
      surface: kCard,
      error: kRed,
      onPrimary: kWhite,
      onSecondary: kBg,
      onSurface: kWhite,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: kWhite,
        letterSpacing: 0.3,
      ),
      iconTheme: const IconThemeData(color: kWhite),
    ),
    cardTheme: CardThemeData(
      color: kCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kBorder),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kCard,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPurple, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kRed, width: 2),
      ),
      labelStyle: GoogleFonts.poppins(color: kMuted, fontSize: 13),
      hintStyle: GoogleFonts.poppins(color: kMuted, fontSize: 13),
      prefixIconColor: kViolet,
      suffixIconColor: kMuted,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: kWhite,
      displayColor: kWhite,
    ),
    dividerTheme: const DividerThemeData(color: kBorder, thickness: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: kCard,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w700, color: kWhite),
      contentTextStyle:
          GoogleFonts.poppins(fontSize: 14, color: kMuted, height: 1.5),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: kCard2,
      contentTextStyle:
          GoogleFonts.poppins(color: kWhite, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: kBorder),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? kWhite : kMuted),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? kPurple : kBorder),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kPurple,
      foregroundColor: kWhite,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
  );
}
