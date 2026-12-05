// lib/core/theme/app_theme.dart
import 'package:material_ui/material_ui.dart';

/// Central color palette. Every color used in the app theme is defined here,
/// so a redesign only needs changes in this class.
class AppColors {
  AppColors._();

  // Brand accent: brighter green on dark backgrounds, deeper green on light
  // backgrounds so the contrast stays readable in both themes.
  static const Color accentDark = Color(0xFF4ADE80);
  static const Color accentLight = Color(0xFF15803D);

  // Semantic colors for price movement (green = up, red = down).
  static const Color gain = Color(0xFF16A34A);
  static const Color loss = Color(0xFFDC2626);

  // Dark theme surfaces (background -> card -> raised card) and border.
  static const Color darkBg = Color(0xFF07090C);
  static const Color darkSurface = Color(0xFF0E1318);
  static const Color darkSurfaceElevated = Color(0xFF161D24);
  static const Color darkBorder = Color(0xFF1F2933);

  // Light theme surfaces and border.
  static const Color lightBg = Color(0xFFF3F5F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
}

/// Builds the Material 3 light and dark themes used by `MaterialApp.router`.
/// ThemeCubit decides which one is active.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    // Generate a full color scheme from the accent, then override the
    // values we want to control exactly.
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.accentLight,
      brightness: Brightness.light,
    );

    final colorScheme = baseScheme.copyWith(
      primary: AppColors.accentLight,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDCFCE7),
      onPrimaryContainer: const Color(0xFF052E16),
      surface: AppColors.lightSurface,
      surfaceContainerLow: AppColors.lightSurface,
      surfaceContainer: const Color(0xFFF8FAFC),
      surfaceContainerHigh: const Color(0xFFF1F5F9),
      outlineVariant: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBg,
      // Flat app bar that blends with the page (no tint or shadow on scroll).
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      // Flat bordered cards instead of shadowed ones.
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      // Filter/sort chips: white when idle, green when selected.
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedColor: AppColors.accentLight,
        checkmarkColor: Colors.white,
        iconTheme: const IconThemeData(size: 14, color: Colors.white),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
        // Label style used when the chip is selected.
        secondaryLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ThemeData get dark {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.accentDark,
      brightness: Brightness.dark,
    );

    final colorScheme = baseScheme.copyWith(
      primary: AppColors.accentDark,
      onPrimary: const Color(0xFF03190B),
      primaryContainer: const Color(0xFF0B3B1E),
      onPrimaryContainer: const Color(0xFFBBF7D0),
      surface: AppColors.darkSurface,
      surfaceContainerLow: AppColors.darkSurface,
      surfaceContainer: AppColors.darkSurfaceElevated,
      surfaceContainerHigh: const Color(0xFF1E2730),
      outlineVariant: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedColor: const Color(0xFF14532D), // dark green fill when selected
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF94A3B8),
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF86EFAC), // mint text on the dark green fill
        ),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
