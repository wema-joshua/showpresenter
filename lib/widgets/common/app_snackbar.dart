import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

enum SnackKind { info, success, warning, error }

class AppSnackbar {
  AppSnackbar._();

  static void show(BuildContext context, String message, {SnackKind kind = SnackKind.info}) {
    final (icon, color) = switch (kind) {
      SnackKind.success => (LucideIcons.checkCircle2, AppColors.success),
      SnackKind.warning => (LucideIcons.alertTriangle, AppColors.warning),
      SnackKind.error => (LucideIcons.xCircle, AppColors.danger),
      SnackKind.info => (LucideIcons.info, AppColors.primary),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          margin: const EdgeInsets.all(20),
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(message, style: AppTextStyles.bodyMedium(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
  }
}
