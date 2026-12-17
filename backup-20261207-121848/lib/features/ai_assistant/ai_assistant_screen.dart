import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/common/empty_state.dart';
import 'ai_assistant_panel_content.dart';

/// Standalone `/ai` screen. The AI session is always scoped to a specific
/// presentation, so this expects `?presentationId=...` in the URL — if
/// it's missing, it shows a picker instead of guessing which one to use.
class AiAssistantScreen extends ConsumerWidget {
  final String? presentationId;
  const AiAssistantScreen({super.key, this.presentationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AI Assistant', style: AppTextStyles.displayMd(color: context.textPrimaryColor)),
              const SizedBox(height: 4),
              Text('Live listening, topic detection, and slide matching.', style: AppTextStyles.body()),
            ],
          ),
        ),
        Expanded(
          child: presentationId == null
              ? _PresentationPicker(onPick: (id) => context.go('/ai?presentationId=$id'))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: AiAssistantPanelContent(presentationId: presentationId!),
                  ),
                ),
        ),
      ],
    );
  }
}

class _PresentationPicker extends ConsumerWidget {
  final ValueChanged<String> onPick;
  const _PresentationPicker({required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presentations = ref.watch(presentationsProvider);

    return presentations.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppEmptyState(
        icon: LucideIcons.alertTriangle,
        title: 'Could not load presentations',
        message: '$e',
      ),
      data: (list) {
        if (list.isEmpty) {
          return AppEmptyState(
            icon: LucideIcons.presentation,
            title: 'No presentations yet',
            message: 'Upload a presentation first to start an AI session for it.',
            actionLabel: 'Upload Presentation',
            onAction: () => context.go('/upload'),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Choose a presentation to start an AI session for:',
                    style: AppTextStyles.bodyMedium(color: context.textPrimaryColor)),
                const SizedBox(height: 16),
                for (final p in list)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(LucideIcons.presentation),
                      title: Text(p.title),
                      subtitle: Text('${p.slideCount} slides'),
                      onTap: () => onPick(p.id),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
