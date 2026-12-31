import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

class ThemeUtils {
  static ColorScheme createAmoledColorScheme(ColorScheme baseDarkScheme) {
    return baseDarkScheme.copyWith(
      // Primary surfaces - pure black for AMOLED
      surface: Colors.black,
      onSurface: Colors.white,
      onSurfaceVariant: Colors.white70,

      // Surface containers with different levels of darkness
      surfaceContainer: const Color(0xFF0A0A0A),
      surfaceContainerHighest: const Color(0xFF1A1A1A),
      surfaceContainerHigh: const Color(0xFF151515),
      surfaceContainerLow: const Color(0xFF050505),
      surfaceContainerLowest: Colors.black,

      // Inverse colors
      inverseSurface: Colors.white,
      onInverseSurface: Colors.black,

      // Keep original accent colors but ensure they work well on black
      // The primary, secondary, and tertiary colors from Material You should
      // already have good contrast, but we can adjust if needed
    );
  }

  /// Creates the appropriate color schemes based on dynamic colors and AMOLED mode
  static (ColorScheme light, ColorScheme dark) createColorSchemes({
    required ColorScheme? lightDynamic,
    required ColorScheme? darkDynamic,
    required bool amoledModeEnabled,
  }) {
    ColorScheme lightScheme;
    ColorScheme darkScheme;

    if (lightDynamic != null && darkDynamic != null) {
      // Use dynamic colors if available (Material You)
      lightScheme = lightDynamic.harmonized();
      darkScheme = darkDynamic.harmonized();
    } else {
      // Fallback to custom color schemes if dynamic colors are not available
      lightScheme = ColorScheme.fromSeed(
        seedColor: Colors.amber,
        brightness: Brightness.light,
      );
      darkScheme = ColorScheme.fromSeed(
        seedColor: Colors.amber,
        brightness: Brightness.dark,
      );
    }

    // Apply AMOLED mode if enabled
    if (amoledModeEnabled) {
      darkScheme = createAmoledColorScheme(darkScheme);
    }

    return (lightScheme, darkScheme);
  }

  /// Creates a complete ThemeData for light mode
  static ThemeData createLightTheme(ColorScheme colorScheme) {
    return _buildTheme(colorScheme);
  }

  /// Creates a complete ThemeData for dark mode (including AMOLED if applied to colorScheme)
  static ThemeData createDarkTheme(ColorScheme colorScheme) {
    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final bool isAmoled =
        colorScheme.brightness == Brightness.dark &&
        colorScheme.surface == Colors.black;
    final tokens = ModernThemeTokens.fromColorScheme(
      colorScheme,
      isAmoled: isAmoled,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: AppTextStyles.fontFamily,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: tokens.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorder,
          side: BorderSide(
            color: tokens.hairlineOutline,
            width: tokens.hairlineWidth,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.dialogBorder,
          side: BorderSide(
            color: tokens.hairlineOutline,
            width: tokens.hairlineWidth,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.sheetTopBorder,
        ),
        showDragHandle: true,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.pillSurface,
        selectedColor: colorScheme.secondaryContainer,
        side: BorderSide(
          color: tokens.hairlineOutline,
          width: tokens.hairlineWidth,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.pillBorder),
        labelStyle: AppTextStyles.badge(
          colorScheme,
        ).copyWith(fontSize: 12, color: colorScheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.pillSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadii.inputBorder,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.inputBorder,
          borderSide: BorderSide(
            color: tokens.hairlineOutline,
            width: tokens.hairlineWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.inputBorder,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
          side: BorderSide(
            color: tokens.hairlineOutline,
            width: tokens.hairlineWidth,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.fabBorder),
      ),
    );
  }
}
