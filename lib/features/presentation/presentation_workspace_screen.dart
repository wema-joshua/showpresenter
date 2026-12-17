import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:window_manager/window_manager.dart';
import '../../core/constants/app_constants.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/models/presentation_model.dart';
import '../../core/models/slide_model.dart';
import '../../core/providers/ai_session_provider.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/presentation_display_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/app_floating_button.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/presentation/slide_image.dart';
import '../ai_assistant/ai_assistant_panel_content.dart';
import 'widgets/external_display_control.dart';
import 'widgets/slide_panel.dart';
import 'widgets/viewer_toolbar.dart';

class PresentationWorkspaceScreen extends ConsumerWidget {
  final String presentationId;
  const PresentationWorkspaceScreen({super.key, required this.presentationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presentationAsync = ref.watch(presentationDetailProvider(presentationId));

    return presentationAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: AppEmptyState(
          icon: LucideIcons.alertTriangle,
          title: 'Could not load this presentation',
          message: '$e',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(presentationDetailProvider(presentationId)),
        ),
      ),
      data: (presentation) => _WorkspaceBody(presentation: presentation, presentationId: presentationId),
    );
  }
}

class _WorkspaceBody extends ConsumerWidget {
  final PresentationModel presentation;
  final String presentationId;
  const _WorkspaceBody({required this.presentation, required this.presentationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slides = presentation.slides;
    final currentIndex = ref
        .watch(currentSlideIndexProvider)
        .clamp(0, slides.isEmpty ? 0 : slides.length - 1)
        .toInt();
    final zoom = ref.watch(zoomLevelProvider);
    final presenterMode = ref.watch(presenterModeProvider);
    final aiMode = ref.watch(aiModeEnabledProvider);
    final notesVisible = ref.watch(notesVisibleProvider);
    final annotations = ref.watch(annotationsEnabledProvider);
    final elapsed = ref.watch(elapsedSecondsProvider);
    final insight = ref.watch(aiSessionProvider).insight;

    final slide = slides.isNotEmpty ? slides[currentIndex] : null;

    // Report manual slide changes to the AI. The audience window is kept
    // in step by the presentation display manager.
    ref.listen<int>(currentSlideIndexProvider, (previous, next) {
      if (slides.isEmpty) return;
      final idx = next.clamp(0, slides.length - 1).toInt();
      final session = ref.read(aiSessionProvider.notifier);
      if (!session.consumeAiChange(slides[idx].number)) {
        session.manualOverride(slides[idx].number);
      }
    });

    // A presentation left running must not follow a different deck.
    final output = ref.watch(presentationDisplayProvider);
    if (output.mode != OutputMode.idle && output.presentationId != presentationId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(presentationDisplayProvider.notifier).stop();
      });
    }

    void goTo(int index) =>
        ref.read(currentSlideIndexProvider.notifier).state = index.clamp(0, slides.isEmpty ? 0 : slides.length - 1);

    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 1180;

      final slidePanel = SizedBox(
        width: compact ? double.infinity : 220,
        height: compact ? 220 : null,
        child: SlidePanel(
          slides: slides,
          currentIndex: currentIndex,
          aiSuggestedNumber: insight?.suggestedNextSlideNumber,
          onSelect: goTo,
        ),
      );

      final canvasRow = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _SlideCanvas(slide: slide, zoom: zoom),
          ),
          if (notesVisible) ...[
            const SizedBox(width: 14),
            SizedBox(width: 200, child: _NotesPanel(notes: slide?.notes)),
          ],
        ],
      );

      final viewer = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  presentation.title,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.heading(color: context.textPrimaryColor),
                ),
              ),
              const SizedBox(width: 12),
              ExternalDisplayControl(presentationId: presentationId, slides: slides),
            ],
          ),
          const SizedBox(height: 12),
          if (slides.isNotEmpty && slides.every((s) => s.thumbnailUrl == null))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'No slide pictures for this file. Install LibreOffice and upload it again, or upload it as a PDF.',
                style: AppTextStyles.caption(color: AppColors.danger),
              ),
            ),
          if (slides.isEmpty)
            Expanded(
              child: AppEmptyState(
                icon: LucideIcons.presentation,
                title: 'No slides in this presentation',
                message: 'Your backend returned this presentation with an empty slide list.',
              ),
            )
          else ...[
            if (compact) SizedBox(height: 340, child: canvasRow) else Expanded(child: canvasRow),
            const SizedBox(height: 12),
            ViewerToolbar(
              currentSlide: currentIndex + 1,
              totalSlides: slides.length,
              zoom: zoom,
              presenterMode: presenterMode,
              aiMode: aiMode,
              notesVisible: notesVisible,
              annotationsEnabled: annotations,
              elapsed: Duration(seconds: elapsed),
              onPrevious: () => goTo(currentIndex - 1),
              onNext: () => goTo(currentIndex + 1),
              onZoomIn: () => ref.read(zoomLevelProvider.notifier).state = (zoom + 0.1).clamp(0.5, 2.0).toDouble(),
              onZoomOut: () => ref.read(zoomLevelProvider.notifier).state = (zoom - 0.1).clamp(0.5, 2.0).toDouble(),
              onFitWidth: () => ref.read(zoomLevelProvider.notifier).state = 1.0,
              onFullscreen: () async {
                await windowManager.ensureInitialized();
                await windowManager.setFullScreen(!await windowManager.isFullScreen());
              },
              onPresenterMode: (v) => ref.read(presenterModeProvider.notifier).state = v,
              onAiMode: (v) => ref.read(aiModeEnabledProvider.notifier).state = v,
              onNotes: (v) => ref.read(notesVisibleProvider.notifier).state = v,
              onAnnotations: (v) => ref.read(annotationsEnabledProvider.notifier).state = v,
            ),
          ],
        ],
      );

      final aiPanel = SizedBox(
        width: compact ? double.infinity : AppConstants.rightPanelWidth,
        child: AiAssistantPanelContent(presentationId: presentationId),
      );

      if (compact) {
        return _CompactWorkspaceLayout(viewer: viewer, slidePanel: slidePanel, aiPanel: aiPanel);
      }

      return Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            slidePanel,
            const SizedBox(width: 16),
            Expanded(child: viewer),
            const SizedBox(width: 16),
            aiPanel,
          ],
        ),
      );
    });
  }
}

class _CompactWorkspaceLayout extends StatefulWidget {
  final Widget viewer;
  final Widget slidePanel;
  final Widget aiPanel;

  const _CompactWorkspaceLayout({
    required this.viewer,
    required this.slidePanel,
    required this.aiPanel,
  });

  @override
  State<_CompactWorkspaceLayout> createState() => _CompactWorkspaceLayoutState();
}

class _CompactWorkspaceLayoutState extends State<_CompactWorkspaceLayout> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widget.viewer,
              const SizedBox(height: 16),
              widget.slidePanel,
              const SizedBox(height: 16),
              widget.aiPanel,
            ],
          ),
        ),
        Positioned(
          right: 20,
          bottom: 20,
          child: AppFloatingButton(
            icon: LucideIcons.arrowUp,
            label: 'Top',
            onPressed: () => _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOut,
            ),
          ),
        ),
      ],
    );
  }
}

class _SlideCanvas extends StatelessWidget {
  final SlideModel? slide;
  final double zoom;
  const _SlideCanvas({required this.slide, required this.zoom});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.borderColor),
      ),
      child: Center(
        child: Transform.scale(
          scale: zoom,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: slide == null
                  ? Center(child: Text('No slide selected', style: AppTextStyles.subheading()))
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: SlideImage(url: slide!.thumbnailUrl, number: slide!.number),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotesPanel extends StatelessWidget {
  final String? notes;
  const _NotesPanel({required this.notes});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.stickyNote, size: 14, color: context.textTertiaryColor),
              const SizedBox(width: 6),
              Text('Speaker Notes',
                  style: AppTextStyles.subheading(color: context.textPrimaryColor).copyWith(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            (notes == null || notes!.isEmpty) ? 'No speaker notes for this slide.' : notes!,
            style: AppTextStyles.body(),
          ),
        ],
      ),
    );
  }
}
