import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF107C65);
  static const primaryDisabled = Color(0x99107C65);
  static const primaryGlow = Color(0x40107C65);
  static const background = Color(0xFFF6F4EF);
  static const text = Color(0xFF1C2B36);
  static const textSoft = Color(0xFF3F4B55);
  static const textMuted = Color(0xFF8A9199);
  static const border = Color(0xFFE9E5DA);
  static const segmentBg = Color(0xFFEAE6DC);

  static const lost = Color(0xFFD9582B);
  static const lostBg = Color(0xFFFDE9E2);
  static const found = Color(0xFF107C65);
  static const foundBg = Color(0xFFDCEFE8);

  static const greyChipBg = Color(0xFFECEAE3);
  static const greyChipText = Color(0xFF6B7280);
  static const danger = Color(0xFFD64545);
  static const shadow = Color(0x0F000000);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );

  return base.copyWith(
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.text,
      centerTitle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

const List<BoxShadow> kSoftShadow = [
  BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 4)),
];
