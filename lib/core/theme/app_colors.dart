import 'package:flutter/material.dart';

/// Semantic colors taken from the "SemanticColor" variables of the design file.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.tertiary,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.error,
    required this.success,
    required this.warning,
    required this.disabled,
    required this.errorContainer,
    required this.successContainer,
    required this.warningContainer,
  });

  final Color primary, onPrimary, primaryContainer, onPrimaryContainer;
  final Color secondary, tertiary;
  final Color background, surface, surfaceVariant;
  final Color onSurface, onSurfaceVariant;
  final Color outline, outlineVariant;
  final Color error, success, warning, disabled;
  final Color errorContainer, successContainer, warningContainer;

  static const light = AppColors(
    primary: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEFF6FF),
    onPrimaryContainer: Color(0xFF1D4ED8),
    secondary: Color(0xFF0D9488),
    tertiary: Color(0xFF7C3AED),
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF1F5F9),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF475569),
    outline: Color(0xFFCBD5E1),
    outlineVariant: Color(0xFFE2E8F0),
    error: Color(0xFFB91C1C),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    disabled: Color(0xFF94A3B8),
    errorContainer: Color(0xFFFEF2F2),
    successContainer: Color(0xFFF0FDF4),
    warningContainer: Color(0xFFFFFBEB),
  );

  static const dark = AppColors(
    primary: Color(0xFF8AB4F8),
    onPrimary: Color(0xFF10223D),
    primaryContainer: Color(0xFF233B63),
    onPrimaryContainer: Color(0xFFD6E5FF),
    secondary: Color(0xFF5EEAD4),
    tertiary: Color(0xFFC084FC),
    background: Color(0xFF10141D),
    surface: Color(0xFF171E2A),
    surfaceVariant: Color(0xFF202A39),
    onSurface: Color(0xFFF1F5F9),
    onSurfaceVariant: Color(0xFFAAB6C5),
    outline: Color(0xFF465366),
    outlineVariant: Color(0xFF303B4C),
    error: Color(0xFFF87171),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    disabled: Color(0xFF64748B),
    errorContainer: Color(0xFF451A1A),
    successContainer: Color(0xFF14422A),
    warningContainer: Color(0xFF45260A),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
