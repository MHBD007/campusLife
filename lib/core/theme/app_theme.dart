import 'package:flutter/material.dart';

import 'app_colors.dart';

/// "RadiusScale" and "SpacingScale" variables of the design file.
abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const card = 14.0;
  static const lg = 16.0;
}

abstract final class AppSpacing {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
}

abstract final class AppTheme {
  // Font families from the design file; declared in pubspec.yaml (assets/fonts).
  static const _persianFont = 'BNazanin';
  static const _latinFont = 'Inter';

  static ThemeData build(Brightness brightness, {required bool isFa}) {
    final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;

    return ThemeData(
      brightness: brightness,
      fontFamily: isFa ? _persianFont : _latinFont,
      fontFamilyFallback: isFa ? const [_latinFont] : const [_persianFont],
      scaffoldBackgroundColor: c.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.light.primary,
        brightness: brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        surface: c.surface,
        onSurface: c.onSurface,
        error: c.error,
      ),
      dividerColor: c.outlineVariant,
      extensions: [c],
    );
  }
}
