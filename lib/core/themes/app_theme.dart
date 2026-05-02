import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:my_subscriptions_app/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData light() {
    const textColor = Color(0xFF111111);
    const mutedColor = Color(0xFF8D8C87);
    const backgroundColor = Color(0xFFF8F7F3);
    const surfaceColor = Color(0xFFFFFFFF);
    const borderColor = Color(0xFFE8E1D8);

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
    );

    final interTextTheme = GoogleFonts.interTextTheme(baseTheme.textTheme);

    return baseTheme.copyWith(
      scaffoldBackgroundColor: backgroundColor,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        primary: AppColors.orange,
        surface: surfaceColor,
        onSurface: textColor,
      ),

      textTheme: interTextTheme.copyWith(
        displayLarge: GoogleFonts.inter(
          fontSize: 48,
          height: 0.95,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.4,
          color: textColor,
        ),
        displayMedium: GoogleFonts.inter(
          fontSize: 40,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.1,
          color: textColor,
        ),
        displaySmall: GoogleFonts.inter(
          fontSize: 34,
          height: 1.05,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.9,
          color: textColor,
        ),
        headlineLarge: GoogleFonts.inter(
          fontSize: 32,
          height: 1.05,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.8,
          color: textColor,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 28,
          height: 1.08,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.6,
          color: textColor,
        ),
        headlineSmall: GoogleFonts.inter(
          fontSize: 24,
          height: 1.1,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.4,
          color: textColor,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 22,
          height: 1.15,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: textColor,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 18,
          height: 1.2,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: textColor,
        ),
        titleSmall: GoogleFonts.inter(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 18,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: mutedColor,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 14,
          height: 1.3,
          fontWeight: FontWeight.w500,
          color: mutedColor,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 16,
          height: 1.1,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 14,
          height: 1.1,
          fontWeight: FontWeight.w700,
          color: mutedColor,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 12,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: mutedColor,
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textColor,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 32,
          height: 1.05,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.8,
          color: textColor,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        hintStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: mutedColor,
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: mutedColor,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(
            color: AppColors.orange,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.orange,
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: AppColors.orange,
        unselectedItemColor: mutedColor,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        type: BottomNavigationBarType.fixed,
        backgroundColor: surfaceColor,
        elevation: 0,
      ),
    );
  }
}