import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../common/app_button.dart';

class UploadCard extends StatefulWidget {
  final VoidCallback onBrowse;
  final bool isDragging;
  final ValueChanged<bool>? onDragChanged;

  const UploadCard({
    super.key,
    required this.onBrowse,
    this.isDragging = false,
    this.onDragChanged,
  });

  @override
  State<UploadCard> createState() => _UploadCardState();
}

class _UploadCardState extends State<UploadCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = _hover || widget.isDragging;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: AppConstants.animMedium,
        curve: Curves.easeOut,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.05)
              : context.surfaceColor,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: active ? AppColors.primary : context.borderColor,
            width: active ? 1.6 : 1.4,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          children: [
            AnimatedContainer(
              duration: AppConstants.animMedium,
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: active ? AppShadows.glow(AppColors.primary) : null,
              ),
              child: const Icon(
                LucideIcons.uploadCloud,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Drag & drop your presentation here',
              style: AppTextStyles.subheading(color: context.textPrimaryColor),
            ),
            const SizedBox(height: 6),
            Text(
              'or choose a file from your computer',
              style: AppTextStyles.body(),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: 'Browse Files',
                  icon: LucideIcons.folderOpen,
                  onPressed: widget.onBrowse,
                ),
                const SizedBox(width: 10),
                AppButton(
                  label: 'Recent Files',
                  icon: LucideIcons.history,
                  variant: AppButtonVariant.secondary,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 28),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.supportedFormats
                  .map(
                    (f) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.borderColor.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        f,
                        style: AppTextStyles.caption(
                          color: context.textSecondaryColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
