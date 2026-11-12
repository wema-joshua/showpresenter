import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/models/display_info.dart';
import '../../../core/providers/display_providers.dart';
import '../../../core/services/projector_channel.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';

/// Lists real, currently-connected external displays (via
/// [externalDisplaysProvider]) and lets the presenter push the current
/// slide to one of them as a dedicated, always-in-sync projector window.
class ExternalDisplayControl extends ConsumerWidget {
  final Map<String, dynamic> Function() currentSlidePayload;

  const ExternalDisplayControl({super.key, required this.currentSlidePayload});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displays = ref.watch(externalDisplaysProvider);
    final activeWindowId = ref.watch(projectorWindowIdProvider);
    final blackout = ref.watch(projectorBlackoutProvider);

    if (activeWindowId != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.success.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                ),
                const SizedBox(width: 7),
                Text('Presenting on display', style: AppTextStyles.caption(color: AppColors.success)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: blackout ? 'Show slide on projector' : 'Black out projector',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  final next = !blackout;
                  ref.read(projectorBlackoutProvider.notifier).state = next;
                  ProjectorChannel.sendBlackout(activeWindowId.toString(), next);
                },
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Icon(
                    blackout ? LucideIcons.eyeOff : LucideIcons.eye,
                    size: 16,
                    color: blackout ? AppColors.accent : context.textSecondaryColor,
                  ),
                ),
              ),
            ),
          ),
          Tooltip(
            message: 'Stop presenting',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () async {
                  await ProjectorChannel.close(activeWindowId.toString());
                  ref.read(projectorWindowIdProvider.notifier).state = null;
                  ref.read(projectorBlackoutProvider.notifier).state = false;
                },
                child: const Padding(
                  padding: EdgeInsets.all(7),
                  child: Icon(LucideIcons.xCircle, size: 16, color: AppColors.danger),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (displays.isEmpty) {
      return Tooltip(
        message: 'No external display detected — connect a monitor or projector',
        child: Opacity(
          opacity: 0.45,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.monitor, size: 15, color: context.textTertiaryColor),
              const SizedBox(width: 6),
              Text('No display found', style: AppTextStyles.caption()),
            ],
          ),
        ),
      );
    }

    return PopupMenuButton<DisplayInfo>(
      tooltip: 'Present on display',
      color: context.surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      onSelected: (display) async {
        final windowId = await ProjectorChannel.openOnDisplay(display, currentSlidePayload());
        ref.read(projectorWindowIdProvider.notifier).state = int.tryParse(windowId);
      },
      itemBuilder: (menuContext) => [
        for (final d in displays)
          PopupMenuItem(
            value: d,
            child: Row(
              children: [
                const Icon(LucideIcons.monitor, size: 15, color: AppColors.primary),
                const SizedBox(width: 10),
                Text(d.label, style: AppTextStyles.bodyMedium(color: menuContext.textPrimaryColor)),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          color: AppColors.primary.withOpacity(0.08),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.monitor, size: 14, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('Present on Display', style: AppTextStyles.caption(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
