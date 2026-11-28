import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData light() => _buildTheme(_lightScheme);

  static ThemeData dark() => _buildTheme(_darkScheme);

  static ThemeData _buildTheme(ColorScheme colorScheme) => ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: colorScheme.surface,
        textTheme: TextTheme(
          displayLarge: AppTypography.display28,
          displayMedium: AppTypography.display22,
          displaySmall: AppTypography.display18,
          bodyLarge: AppTypography.body16,
          bodyMedium: AppTypography.body14,
          bodySmall: AppTypography.body12,
        ).apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        ),
        cardTheme: CardThemeData(
          color: colorScheme.surfaceContainerLowest,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: colorScheme.surfaceContainerLowest,
          selectedItemColor: AppColors.sunriseOrange,
          unselectedItemColor: colorScheme.onSurface.withValues(alpha: 0.4),
        ),
      );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.sunriseOrange,
    onPrimary: Colors.white,
    primaryContainer: AppColors.softCream,
    onPrimaryContainer: AppColors.sunriseOrange,
    secondary: AppColors.warmSaffron,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.softCream,
    onSecondaryContainer: AppColors.warmBrown,
    tertiary: AppColors.goldenYellow,
    onTertiary: AppColors.warmBrown,
    error: AppColors.cautionRed,
    onError: Colors.white,
    surface: AppColors.creamWhite,
    onSurface: AppColors.warmBrown,
    surfaceContainerLowest: AppColors.surfaceWhite,
    outline: AppColors.softPeach,
    shadow: Color(0x14FF6B35),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.warmSaffron,
    onPrimary: AppColors.darkBase,
    primaryContainer: AppColors.darkElevated,
    onPrimaryContainer: AppColors.softCream,
    secondary: AppColors.goldenYellow,
    onSecondary: AppColors.darkBase,
    secondaryContainer: AppColors.darkSurface,
    onSecondaryContainer: AppColors.softCream,
    tertiary: AppColors.softCream,
    onTertiary: AppColors.darkBase,
    error: AppColors.cautionRed,
    onError: AppColors.darkBase,
    surface: AppColors.darkBase,
    onSurface: AppColors.softCream,
    surfaceContainerLowest: AppColors.darkSurface,
    outline: AppColors.darkElevated,
    shadow: Color(0x40000000),
  );
}
