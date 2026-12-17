import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Convenience getters so widgets can write `context.isDark` /
/// `context.surfaceColor` instead of threading Theme.of(context) everywhere.
extension BuildContextX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get surfaceColor => isDark ? AppColors.cardDark : AppColors.card;

  Color get backgroundColor =>
      isDark ? AppColors.backgroundDark : AppColors.backgroundSecondary;

  Color get borderColor => isDark ? AppColors.borderDark : AppColors.border;

  Color get textPrimaryColor =>
      isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;

  Color get textSecondaryColor =>
      isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

  Color get textTertiaryColor =>
      isDark ? AppColors.textTertiaryDark : AppColors.textTertiary;

  Size get screenSize => MediaQuery.of(this).size;

  bool get isCompact => screenSize.width < 1100;
  bool get isMedium => screenSize.width >= 1100 && screenSize.width < 1440;
  bool get isWide => screenSize.width >= 1440;
}
