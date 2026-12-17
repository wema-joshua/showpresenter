import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/formatting_extensions.dart';
import '../../core/models/ai_models.dart';
import '../../core/providers/ai_session_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ai/mic_pulse.dart';
import '../../widgets/ai/transcript_bubble.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/confidence_ring.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/glass_card.dart';
import '../captions/caption_controls_card.dart';

/// The right-hand AI panel: mic + listening state, live transcript,
/// current match with confidence + reasoning, suggested next slide,
/// controls, and recent activity. Backed entirely by [aiSessionProvider]
/// — a live WebSocket connection to your backend (see README API
/// contract) — connected as soon as this widget mounts for the given
/// [presentationId]. Used both embedded in the workspace and as the full
/// standalone "/ai" screen.
class AiAssistantPanelContent extends ConsumerStatefulWidget {
  final String presentationId;
  final bool showActivity;

  const AiAssistantPanelContent({
    super.key,
    required this.presentationId,
    this.showActivity = true,
  });

  @override
  ConsumerState<AiAssistantPanelContent> createState() =>
      _AiAssistantPanelContentState();
}

class _AiAssistantPanelContentState
    extends ConsumerState<AiAssistantPanelContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(aiSessionProvider.notifier).connect(widget.presentationId);
    });
  }

  @override
  void didUpdateWidget(AiAssistantPanelContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.presentationId == widget.presentationId) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(aiSessionProvider.notifier).connect(widget.presentationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(aiSessionProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (session.error != null)
            _ConnectionErrorCard(error: session.error!),
          if (session.pendingSlide != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: AppButton(
                label: 'Switch to slide ${session.pendingSlide}',
                icon: LucideIcons.arrowRight,
                onPressed: ref
                    .read(aiSessionProvider.notifier)
                    .acceptSuggestion,
              ),
            ),
          _ListeningCard(
            listening: session.listening,
            connected: session.connected,
          ),
          const SizedBox(height: 16),
          _TranscriptCard(
            lines: session.transcript,
            listening: session.listening,
          ),
          const SizedBox(height: 16),
          if (session.insight != null)
            _InsightCard(insight: session.insight!)
          else
            const GlassCard(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: AppEmptyState(
                icon: LucideIcons.brainCircuit,
                title: 'No match yet',
                message: 'Once the session starts and the presenter speaks, the AI\'s slide match will show up here.',
              ),
            ),
          const SizedBox(height: 16),
          _ControlsCard(listening: session.listening),
          const SizedBox(height: 16),
          const CaptionControlsCard(),
          if (widget.showActivity) ...[
            const SizedBox(height: 16),
            _ActivityCard(entries: session.activity),
          ],
        ],
      ),
    );
  }
}

class _ConnectionErrorCard extends StatelessWidget {
  final String error;
  const _ConnectionErrorCard({required this.error});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
        child: Row(
          children: [
            const Icon(
              LucideIcons.alertTriangle,
              size: 16,
              color: AppColors.danger,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                error,
                style: AppTextStyles.caption(color: AppColors.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListeningCard extends StatelessWidget {
  final ListeningState listening;
  final bool connected;
  const _ListeningCard({required this.listening, required this.connected});

  String get _label {
    if (!connected) return 'Not connected';
    return switch (listening) {
      ListeningState.listening => 'Listening…',
      ListeningState.analyzing => 'Analyzing speech…',
      ListeningState.paused => 'Paused',
      ListeningState.idle => 'Not listening',
    };
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          MicPulse(state: listening),
          const SizedBox(height: 14),
          Text(
            _label,
            style: AppTextStyles.subheading(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 4),
          Text(
            connected ? 'Session connected' : 'Waiting for backend connection',
            style: AppTextStyles.caption(),
          ),
        ],
      ),
    );
  }
}

class _TranscriptCard extends StatelessWidget {
  final List<TranscriptLine> lines;
  final ListeningState listening;
  const _TranscriptCard({required this.lines, required this.listening});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.fileAudio,
                size: 15,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 6),
              Text(
                'Live Transcript',
                style: AppTextStyles.subheading(
                  color: context.textPrimaryColor,
                ),
              ),
              const Spacer(),
              if (listening == ListeningState.analyzing)
                const TypingIndicator(),
            ],
          ),
          const Divider(height: 20),
          if (lines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Nothing said yet.', style: AppTextStyles.body()),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                reverse: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < lines.length; i++)
                      TranscriptBubble(
                        line: lines[i],
                        isLatest: i == lines.length - 1,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final AiInsight insight;
  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.brainCircuit,
                size: 15,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 6),
              Text(
                'AI Reasoning',
                style: AppTextStyles.subheading(
                  color: context.textPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ConfidenceRing(value: insight.confidence, size: 68),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Detected Topic', style: AppTextStyles.caption()),
                    Text(
                      insight.detectedTopic,
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Best match', style: AppTextStyles.caption()),
                    Text(
                      'Slide ${insight.matchedSlideNumber} · ${insight.matchedSlideTitle}',
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (insight.matchedKeywords.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Matched keywords', style: AppTextStyles.caption()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: insight.matchedKeywords
                  .map(
                    (k) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        k,
                        style: AppTextStyles.caption(color: AppColors.primary),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (insight.suggestedNextSlideTitle != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.lightbulb,
                    size: 16,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next likely: Slide ${insight.suggestedNextSlideNumber} — ${insight.suggestedNextSlideTitle}',
                          style: AppTextStyles.bodyMedium(
                            color: context.textPrimaryColor,
                          ).copyWith(fontSize: 12.5),
                        ),
                        if (insight.suggestedNextReason.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              insight.suggestedNextReason,
                              style: AppTextStyles.caption(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ControlsCard extends ConsumerWidget {
  final ListeningState listening;
  const _ControlsCard({required this.listening});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(aiSessionProvider.notifier);
    final isActive =
        listening == ListeningState.listening ||
        listening == ListeningState.analyzing;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI Controls',
            style: AppTextStyles.subheading(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                label: isActive ? 'Stop Listening' : 'Start Listening',
                icon: isActive ? LucideIcons.micOff : LucideIcons.mic,
                variant: isActive
                    ? AppButtonVariant.danger
                    : AppButtonVariant.primary,
                compact: true,
                onPressed: isActive ? controller.stop : controller.start,
              ),
              AppButton(
                label: listening == ListeningState.paused ? 'Resume' : 'Pause',
                icon: listening == ListeningState.paused
                    ? LucideIcons.play
                    : LucideIcons.pause,
                variant: AppButtonVariant.secondary,
                compact: true,
                onPressed: isActive || listening == ListeningState.paused
                    ? (listening == ListeningState.paused
                          ? controller.resume
                          : controller.pause)
                    : null,
              ),
              AppButton(
                label: 'Rebuild Index',
                icon: LucideIcons.refreshCcw,
                variant: AppButtonVariant.secondary,
                compact: true,
                onPressed: controller.rebuildIndex,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final List<ActivityEntry> entries;
  const _ActivityCard({required this.entries});

  IconData _iconFor(ActivityType t) => switch (t) {
    ActivityType.slideSwitch => LucideIcons.arrowRightLeft,
    ActivityType.aiMatch => LucideIcons.sparkles,
    ActivityType.upload => LucideIcons.uploadCloud,
    ActivityType.cloudSync => LucideIcons.cloud,
    ActivityType.session => LucideIcons.play,
    ActivityType.override => LucideIcons.handMetal,
  };

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: AppTextStyles.subheading(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text('No activity yet this session.', style: AppTextStyles.body())
          else
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _iconFor(e.type),
                        size: 13,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.label,
                            style: AppTextStyles.bodyMedium(
                              color: context.textPrimaryColor,
                            ).copyWith(fontSize: 12.5),
                          ),
                          Text(e.detail, style: AppTextStyles.caption()),
                          Text(
                            e.timestamp.toRelativeLabel(),
                            style: AppTextStyles.caption(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
