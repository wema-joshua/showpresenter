import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// A floating pill/circle button — used for things like "jump to live
/// slide" or quick-record while scrolled away from the main controls.
class AppFloatingButton extends StatefulWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onPressed;
  final Color color;

  const AppFloatingButton({
    super.key,
    required this.icon,
    this.label,
    required this.onPressed,
    this.color = AppColors.primary,
  });

  @override
  State<AppFloatingButton> createState() => _AppFloatingButtonState();
}

class _AppFloatingButtonState extends State<AppFloatingButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _hover ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 140),
        child: Material(
          color: widget.color,
          shape: widget.label == null
              ? const CircleBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
          elevation: _hover ? 10 : 6,
          shadowColor: widget.color.withValues(alpha: 0.5),
          child: InkWell(
            customBorder: widget.label == null
                ? const CircleBorder()
                : RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
            onTap: widget.onPressed,
            child: Padding(
              padding: widget.label == null
                  ? const EdgeInsets.all(16)
                  : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, color: Colors.white, size: 20),
                  if (widget.label != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      widget.label!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
