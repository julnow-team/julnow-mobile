import 'package:flutter/material.dart';

import 'app_colors.dart';

// The colors that change between dark and light
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.card,
    required this.fill,
    required this.searchField,
    required this.border,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.price,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const dark = AppPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    card: AppColors.listingCard,
    fill: AppColors.deepPurple,
    searchField: AppColors.searchField,
    border: AppColors.border,
    cardBorder: AppColors.cardBorder,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    accent: AppColors.primaryLight,
    price: AppColors.price,
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
  );

  static const light = AppPalette(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    card: AppColors.lightSurface,
    fill: AppColors.lightPrimarySubtle,
    searchField: AppColors.lightSubtle,
    border: AppColors.lightBorder,
    cardBorder: AppColors.lightBorderStrong,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    accent: AppColors.primary,
    price: AppColors.lightSuccess,
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    danger: AppColors.lightDanger,
  );

  final Color background;
  final Color surface;
  final Color card; // listing card, panels, bottom nav
  final Color fill; // inputs and picked options
  final Color searchField;
  final Color border;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent; // purple text
  final Color price;
  final Color success;
  final Color warning;
  final Color danger;

  // Only the two fixed palettes are used, so there is nothing to copy or blend
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    return t < 0.5 || other == null ? this : other;
  }
}

extension PaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
