import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

class AppTheme {
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.primary500,
    onPrimary: AppPalette.white,
    primaryContainer: AppPalette.primary100,
    onPrimaryContainer: AppPalette.primary900,
    secondary: AppPalette.secondary500,
    onSecondary: AppPalette.white,
    secondaryContainer: AppPalette.secondary100,
    onSecondaryContainer: AppPalette.secondary900,
    tertiary: AppPalette.tertiary400,
    onTertiary: AppPalette.white,
    tertiaryContainer: AppPalette.tertiary50,
    onTertiaryContainer: AppPalette.tertiary700,
    error: Color(0xFFB3261E),
    onError: AppPalette.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: AppPalette.background,
    onSurface: AppPalette.grey900,
    surfaceContainerHighest: AppPalette.grey100,
    onSurfaceVariant: AppPalette.grey600,
    outline: AppPalette.grey400,
    outlineVariant: AppPalette.grey200,
    inverseSurface: AppPalette.grey800,
    onInverseSurface: AppPalette.grey50,
    inversePrimary: AppPalette.primary200,
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.primary300,
    onPrimary: AppPalette.primary900,
    primaryContainer: AppPalette.primary700,
    onPrimaryContainer: AppPalette.primary100,
    secondary: AppPalette.secondary300,
    onSecondary: AppPalette.secondary900,
    secondaryContainer: AppPalette.secondary700,
    onSecondaryContainer: AppPalette.secondary100,
    tertiary: AppPalette.tertiary300,
    onTertiary: AppPalette.tertiary900,
    tertiaryContainer: AppPalette.tertiary700,
    onTertiaryContainer: AppPalette.tertiary100,
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: AppPalette.grey900,
    onSurface: AppPalette.grey100,
    surfaceContainerHighest: AppPalette.grey800,
    onSurfaceVariant: AppPalette.grey300,
    outline: AppPalette.grey600,
    outlineVariant: AppPalette.grey700,
    inverseSurface: AppPalette.grey100,
    onInverseSurface: AppPalette.grey800,
    inversePrimary: AppPalette.primary700,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _lightScheme,
      scaffoldBackgroundColor: AppPalette.background,
      textTheme: TextTheme().apply(fontFamily: 'FreeSerif'),
      extensions: [AppColors.light],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.white,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _darkScheme,
      scaffoldBackgroundColor: AppPalette.grey900,
      textTheme: TextTheme().apply(fontFamily: 'FreeSerif'),
      extensions: [AppColors.dark],
      appBarTheme: const AppBarTheme(
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
