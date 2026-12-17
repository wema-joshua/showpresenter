import 'package:flutter/material.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }

class AppButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final bool compact;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.compact = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.loading;

    Color bg;
    Color fg;
    Border? border;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        bg = AppColors.primary;
        fg = Colors.white;
        border = null;
        break;
      case AppButtonVariant.secondary:
        bg = context.surfaceColor;
        fg = context.textPrimaryColor;
        border = Border.all(color: context.borderColor);
        break;
      case AppButtonVariant.ghost:
        bg = _hover
            ? context.borderColor.withValues(alpha: 0.4)
            : Colors.transparent;
        fg = context.textSecondaryColor;
        border = null;
        break;
      case AppButtonVariant.danger:
        bg = AppColors.danger.withValues(alpha: _hover ? 1 : 0.92);
        fg = Colors.white;
        border = null;
        break;
    }

    if (disabled) {
      bg = bg.withValues(alpha: 0.5);
      fg = fg.withValues(alpha: 0.7);
    }

    return MouseRegion(
      cursor: disabled ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover && !disabled ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: disabled ? null : widget.onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 12 : 18,
                vertical: widget.compact ? 8 : 12,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: border,
                boxShadow:
                    widget.variant == AppButtonVariant.primary &&
                        !disabled &&
                        _hover
                    ? AppShadows.glow(AppColors.primary)
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.loading)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  else if (widget.icon != null)
                    Icon(widget.icon, size: 16, color: fg),
                  if (widget.icon != null || widget.loading)
                    const SizedBox(width: 8),
                  Text(widget.label, style: AppTextStyles.button(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
