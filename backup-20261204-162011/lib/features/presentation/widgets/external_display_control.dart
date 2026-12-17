import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/models/slide_model.dart';
import '../../../core/providers/display_providers.dart';
import '../../../core/providers/presentation_display_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'fullscreen_presentation.dart';

/// Start Presentation, choose the output, and the controls while presenting.
class ExternalDisplayControl extends ConsumerWidget {
  final String presentationId;
  final List<SlideModel> slides;

  const ExternalDisplayControl({super.key, required this.presentationId, required this.slides});

  Future<void> _start(BuildContext context, WidgetRef ref,
      {String? displayId, bool thisScreen = false}) async {
    final manager = ref.read(presentationDisplayProvider.notifier);
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final mode = await manager.start(presentationId, slides,
        displayId: displayId, thisScreen: thisScreen);
    final message = ref.read(presentationDisplayProvider).message;
    if (message != null) {
      messenger?.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 8)));
    }
    if (mode == OutputMode.primary && navigator.mounted) {
      await navigator.push(MaterialPageRoute(
          builder: (_) => FullscreenPresentation(slides: slides, notice: message)));
      await manager.stop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final output = ref.watch(presentationDisplayProvider);
    final displays = ref.watch(externalDisplaysProvider);
    final manager = ref.read(presentationDisplayProvider.notifier);

    if (output.mode == OutputMode.external) {
      final lost = output.display == null;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 9, color: lost ? AppColors.danger : AppColors.success),
          const SizedBox(width: 7),
          Tooltip(
            message: output.message ?? output.display?.label ?? '',
            child: Text(lost ? 'Display disconnected' : 'Presenting on display',
                style: AppTextStyles.caption(
                    color: lost ? AppColors.danger : AppColors.success)),
          ),
          IconButton(
            tooltip: output.blackout ? 'Show slide to audience' : 'Black out audience screen',
            onPressed: manager.toggleBlackout,
            icon: Icon(output.blackout ? LucideIcons.eyeOff : LucideIcons.eye,
                size: 16, color: context.textSecondaryColor),
          ),
          IconButton(
            tooltip: 'Stop presenting',
            onPressed: manager.stop,
            icon: const Icon(LucideIcons.xCircle, size: 16, color: AppColors.danger),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: output.busy || slides.isEmpty ? null : () => _start(context, ref),
          icon: const Icon(LucideIcons.monitor, size: 15),
          label: Text(output.busy ? 'Starting…' : 'Start Presentation'),
        ),
        PopupMenuButton<String>(
          tooltip: 'Choose output display',
          icon: const Icon(Icons.arrow_drop_down),
          onSelected: (id) => id.isEmpty
              ? _start(context, ref, thisScreen: true)
              : _start(context, ref, displayId: id),
          itemBuilder: (_) => [
            for (final d in displays) PopupMenuItem(value: d.id, child: Text(d.label)),
            if (displays.isEmpty)
              const PopupMenuItem(enabled: false, child: Text('No second display detected')),
            const PopupMenuItem(value: '', child: Text('This screen (full screen)')),
          ],
        ),
      ],
    );
  }
}
