import 'package:flutter/material.dart';

/// Shared spacing constants for the Shots Studio Material 3 design system.
abstract final class AppSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

/// Shared corner-radius constants aligned with Pixel-inspired M3 geometry.
abstract final class AppRadii {
  static const double card = 20.0;
  static const double tile = 16.0;
  static const double pill = 999.0;
  static const double dialog = 28.0;
  static const double sheet = 28.0;
  static const double fab = 20.0;
  static const double button = 16.0;
  static const double input = 16.0;

  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius tileBorder = BorderRadius.all(
    Radius.circular(tile),
  );
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
  static const BorderRadius dialogBorder = BorderRadius.all(
    Radius.circular(dialog),
  );
  static const BorderRadius sheetTopBorder = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius fabBorder = BorderRadius.all(Radius.circular(fab));
  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius inputBorder = BorderRadius.all(
    Radius.circular(input),
  );
}

/// Standardized motion tokens using built-in Flutter curves and durations.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration emphasized = Duration(milliseconds: 260);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubicEmphasized;

  static const double pressedScale = 0.97;
}

/// Typography helpers built on the bundled `Inter` font family.
abstract final class AppTextStyles {
  static const String fontFamily = 'Inter';

  static TextStyle displayHeader(ColorScheme colorScheme) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    height: 1.2,
    color: colorScheme.onSurface,
  );

  static TextStyle sectionTitle(ColorScheme colorScheme) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.25,
    color: colorScheme.onSurface,
  );

  static TextStyle cardTitle(ColorScheme colorScheme) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: colorScheme.onSurface,
  );

  static TextStyle body(ColorScheme colorScheme) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: colorScheme.onSurfaceVariant,
  );

  static TextStyle badge(ColorScheme colorScheme) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.2,
    color: colorScheme.onSurfaceVariant,
  );
}
