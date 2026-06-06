import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData light({
    Color accentColor = AppColors.orange,
    Color backgroundColor = const Color(AppColors.defaultBackgroundColorValue),
  }) {
    final palette = _ThemeBackgroundPalette.light(backgroundColor);

    return _build(
      brightness: Brightness.light,
      accentColor: accentColor,
      textColor: const Color(0xFF111111),
      mutedColor: const Color(0xFF8D8C87),
      backgroundColor: palette.background,
      surfaceColor: palette.surface,
      borderColor: palette.border,
    );
  }

  static ThemeData dark({
    Color accentColor = AppColors.orange,
    Color backgroundColor = const Color(AppColors.defaultBackgroundColorValue),
  }) {
    final palette = _ThemeBackgroundPalette.dark(backgroundColor);

    return _build(
      brightness: Brightness.dark,
      accentColor: accentColor,
      textColor: const Color(0xFFF8F3EA),
      mutedColor: const Color(0xFFA9A29A),
      backgroundColor: palette.background,
      surfaceColor: palette.surface,
      borderColor: palette.border,
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color accentColor,
    required Color textColor,
    required Color mutedColor,
    required Color backgroundColor,
    required Color surfaceColor,
    required Color borderColor,
  }) {
    final isDark = brightness == Brightness.dark;

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Roboto',
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: brightness,
      primary: accentColor,
      surface: surfaceColor,
      onSurface: textColor,
    );

    return baseTheme.copyWith(
      scaffoldBackgroundColor: backgroundColor,
      canvasColor: backgroundColor,
      cardColor: surfaceColor,
      primaryColor: accentColor,
      dividerColor: borderColor,
      colorScheme: colorScheme,
      textTheme: baseTheme.textTheme.copyWith(
        displayLarge: TextStyle(
          fontSize: 44,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
          color: textColor,
        ),
        displayMedium: TextStyle(
          fontSize: 36,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: textColor,
        ),
        displaySmall: TextStyle(
          fontSize: 30,
          height: 1.05,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: textColor,
        ),
        headlineLarge: TextStyle(
          fontSize: 28,
          height: 1.08,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.55,
          color: textColor,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: textColor,
        ),
        headlineSmall: TextStyle(
          fontSize: 22,
          height: 1.12,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: textColor,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          height: 1.15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          color: textColor,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          height: 1.2,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
          color: textColor,
        ),
        titleSmall: TextStyle(
          fontSize: 15,
          height: 1.22,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w400,
          color: textColor,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w400,
          color: mutedColor,
        ),
        bodySmall: TextStyle(
          fontSize: 12.5,
          height: 1.3,
          fontWeight: FontWeight.w400,
          color: mutedColor,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          height: 1.15,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        labelMedium: TextStyle(
          fontSize: 12.5,
          height: 1.15,
          fontWeight: FontWeight.w500,
          color: mutedColor,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          height: 1.15,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.05,
          color: mutedColor,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textColor,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 17,
          height: 1.2,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        hintStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: mutedColor,
        ),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: mutedColor,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: accentColor,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return isDark ? const Color(0xFF6F665C) : Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor.withValues(alpha: 0.34);
          }
          return colorScheme.onSurface.withValues(alpha: isDark ? 0.18 : 0.14);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor.withValues(alpha: 0.20);
          }
          return colorScheme.onSurface.withValues(alpha: isDark ? 0.22 : 0.16);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentColor,
        inactiveTrackColor: accentColor.withValues(alpha: isDark ? 0.26 : 0.20),
        thumbColor: accentColor,
        overlayColor: accentColor.withValues(alpha: 0.14),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return Colors.transparent;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return colorScheme.onSurface.withValues(alpha: 0.62);
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accentColor,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: accentColor,
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: TextStyle(
          color: mutedColor,
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: accentColor,
        unselectedItemColor: mutedColor,
        selectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          height: 1.1,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          height: 1.1,
        ),
        type: BottomNavigationBarType.fixed,
        backgroundColor: surfaceColor,
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surfaceColor,
        modalBarrierColor: Colors.black.withValues(alpha: isDark ? 0.62 : 0.34),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: accentColor.withValues(alpha: isDark ? 0.22 : 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected) ? textColor : mutedColor,
            fontSize: 10,
            height: 1.1,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: accentColor);
          }
          return IconThemeData(color: mutedColor);
        }),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
      ),
    );
  }
}

class _ThemeBackgroundPalette {
  const _ThemeBackgroundPalette({
    required this.background,
    required this.surface,
    required this.border,
  });

  final Color background;
  final Color surface;
  final Color border;

  static _ThemeBackgroundPalette light(Color seedColor) {
    if (seedColor.toARGB32() == AppColors.defaultBackgroundColorValue) {
      return const _ThemeBackgroundPalette(
        background: Color(0xFFF8F7F3),
        surface: Color(0xFFFFFFFF),
        border: Color(0xFFE8E1D8),
      );
    }

    final hue = HSVColor.fromColor(seedColor).hue;

    return _ThemeBackgroundPalette(
      background: HSVColor.fromAHSV(1, hue, 0.20, 0.97).toColor(),
      surface: HSVColor.fromAHSV(1, hue, 0.08, 1).toColor(),
      border: HSVColor.fromAHSV(1, hue, 0.18, 0.86).toColor(),
    );
  }

  static _ThemeBackgroundPalette dark(Color seedColor) {
    if (seedColor.toARGB32() == AppColors.defaultBackgroundColorValue) {
      return const _ThemeBackgroundPalette(
        background: Color(0xFF11100E),
        surface: Color(0xFF1B1815),
        border: Color(0xFF342D25),
      );
    }

    final hue = HSVColor.fromColor(seedColor).hue;

    return _ThemeBackgroundPalette(
      background: HSVColor.fromAHSV(1, hue, 0.38, 0.075).toColor(),
      surface: HSVColor.fromAHSV(1, hue, 0.28, 0.14).toColor(),
      border: HSVColor.fromAHSV(1, hue, 0.24, 0.25).toColor(),
    );
  }
}
