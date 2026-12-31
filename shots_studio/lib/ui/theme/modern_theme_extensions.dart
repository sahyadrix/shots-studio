import 'dart:ui';

import 'package:flutter/material.dart';

/// ThemeExtension providing tonal surface, outline, and AMOLED-aware tokens.
///
/// Works seamlessly with Material You dynamic colors, all 12 preset seed
/// themes, light/dark modes, and AMOLED pure-black mode.
@immutable
class ModernThemeTokens extends ThemeExtension<ModernThemeTokens> {
  final Color cardSurface;
  final Color elevatedSurface;
  final Color pillSurface;
  final Color dockSurface;
  final Color hairlineOutline;
  final Color subtleBadgeSurface;
  final bool isAmoled;
  final double hairlineWidth;

  const ModernThemeTokens({
    required this.cardSurface,
    required this.elevatedSurface,
    required this.pillSurface,
    required this.dockSurface,
    required this.hairlineOutline,
    required this.subtleBadgeSurface,
    required this.isAmoled,
    required this.hairlineWidth,
  });

  factory ModernThemeTokens.fromColorScheme(
    ColorScheme colorScheme, {
    bool isAmoled = false,
  }) {
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final bool detectedAmoled =
        isAmoled || (isDark && colorScheme.surface == Colors.black);

    return ModernThemeTokens(
      cardSurface:
          detectedAmoled
              ? const Color(0xFF0A0A0A)
              : colorScheme.surfaceContainerLow,
      elevatedSurface:
          detectedAmoled
              ? const Color(0xFF141414)
              : colorScheme.surfaceContainerHigh,
      pillSurface:
          detectedAmoled
              ? const Color(0xFF151515)
              : colorScheme.surfaceContainerHigh,
      dockSurface:
          detectedAmoled
              ? const Color(0xF0121212)
              : colorScheme.surfaceContainerHigh.withValues(alpha: 0.94),
      hairlineOutline: colorScheme.outlineVariant.withValues(
        alpha: detectedAmoled ? 0.30 : (isDark ? 0.35 : 0.45),
      ),
      subtleBadgeSurface:
          detectedAmoled
              ? const Color(0xFF1E1E1E)
              : colorScheme.secondaryContainer.withValues(alpha: 0.72),
      isAmoled: detectedAmoled,
      hairlineWidth: detectedAmoled ? 1.0 : 0.8,
    );
  }

  /// Safe lookup helper that falls back to deriving tokens from [ThemeData].
  static ModernThemeTokens of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ModernThemeTokens>() ??
        ModernThemeTokens.fromColorScheme(theme.colorScheme);
  }

  @override
  ModernThemeTokens copyWith({
    Color? cardSurface,
    Color? elevatedSurface,
    Color? pillSurface,
    Color? dockSurface,
    Color? hairlineOutline,
    Color? subtleBadgeSurface,
    bool? isAmoled,
    double? hairlineWidth,
  }) {
    return ModernThemeTokens(
      cardSurface: cardSurface ?? this.cardSurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      pillSurface: pillSurface ?? this.pillSurface,
      dockSurface: dockSurface ?? this.dockSurface,
      hairlineOutline: hairlineOutline ?? this.hairlineOutline,
      subtleBadgeSurface: subtleBadgeSurface ?? this.subtleBadgeSurface,
      isAmoled: isAmoled ?? this.isAmoled,
      hairlineWidth: hairlineWidth ?? this.hairlineWidth,
    );
  }

  @override
  ModernThemeTokens lerp(
    covariant ThemeExtension<ModernThemeTokens>? other,
    double t,
  ) {
    if (other is! ModernThemeTokens) return this;
    return ModernThemeTokens(
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      pillSurface: Color.lerp(pillSurface, other.pillSurface, t)!,
      dockSurface: Color.lerp(dockSurface, other.dockSurface, t)!,
      hairlineOutline: Color.lerp(hairlineOutline, other.hairlineOutline, t)!,
      subtleBadgeSurface:
          Color.lerp(subtleBadgeSurface, other.subtleBadgeSurface, t)!,
      isAmoled: t < 0.5 ? isAmoled : other.isAmoled,
      hairlineWidth: lerpDouble(hairlineWidth, other.hairlineWidth, t)!,
    );
  }
}
