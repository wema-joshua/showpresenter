import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/models/ai_models.dart';
import '../../core/models/caption_models.dart';
import '../../core/providers/ai_session_provider.dart';
import '../../core/providers/caption_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/captions/caption_overlay.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/glass_card.dart';

/// Presenter controls for live captions. They live in the presenter's window;
/// the audience screen shows only the captions themselves.
class CaptionControlsCard extends ConsumerWidget {
  const CaptionControlsCard({super.key});

  static const _textColors = <String, Color>{
    'White': Color(0xFFFFFFFF),
    'Yellow': Color(0xFFFFD400),
    'Light blue': Color(0xFF7DD3FC),
    'Green': Color(0xFF86EFAC),
    'Orange': AppColors.accentLight,
  };
  static const _backgrounds = <String, Color>{
    'Black': Color(0xFF000000),
    'Navy': AppColors.backgroundDark,
    'Blue': Color(0xFF1E3A8A),
    'Purple': Color(0xFF3B0764),
  };

  String _status(CaptionState caption, AiSessionState session) {
    if (!caption.enabled) return 'Captions are off.';
    if (caption.problem != null) return caption.problem!;
    if (caption.paused) return 'Paused. The audience cannot see captions.';
    if (!session.connected) return 'Waiting for the SHOW engine.';
    if (session.listening == ListeningState.idle) return 'Not listening. Start listening to show captions.';
    if (session.listening == ListeningState.paused) return 'Listening is paused.';
    return 'Showing captions on the audience screen.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caption = ref.watch(captionProvider);
    final session = ref.watch(aiSessionProvider);
    final controller = ref.read(captionProvider.notifier);
    final style = caption.style;
    final problem = caption.enabled && caption.problem != null;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                caption.enabled ? Icons.closed_caption : Icons.closed_caption_off,
                size: 16,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 6),
              Text('Live Captions', style: AppTextStyles.subheading(color: context.textPrimaryColor)),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              _status(caption, session),
              style: AppTextStyles.caption(color: problem ? AppColors.danger : context.textTertiaryColor),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                label: caption.enabled ? 'Stop Captions' : 'Start Captions',
                icon: caption.enabled ? Icons.stop_circle_outlined : Icons.closed_caption,
                variant: caption.enabled ? AppButtonVariant.danger : AppButtonVariant.primary,
                compact: true,
                onPressed: controller.toggle,
              ),
              AppButton(
                label: caption.paused ? 'Resume' : 'Pause',
                icon: caption.paused ? Icons.play_arrow : Icons.pause,
                variant: AppButtonVariant.secondary,
                compact: true,
                onPressed: caption.enabled ? (caption.paused ? controller.resume : controller.pause) : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Show words as they are spoken',
                  style: AppTextStyles.bodyMedium(color: context.textPrimaryColor).copyWith(fontSize: 12.5),
                ),
              ),
              Switch(
                value: caption.liveWords,
                onChanged: controller.setLiveWords,
              ),
            ],
          ),
          Text(
            caption.liveWords
                ? 'Turn this off on a slow computer: captions then appear when each sentence ends.'
                : 'Captions appear when each sentence ends.',
            style: AppTextStyles.caption(),
          ),
          const Divider(height: 28),
          _Preview(style: style),
          const SizedBox(height: 14),
          _Row(
            label: 'Text size',
            child: _Stepper(
              value: '${style.fontSize.round()}',
              decreaseLabel: 'Smaller text',
              increaseLabel: 'Larger text',
              onDecrease: style.fontSize > CaptionStyle.minFontSize ? () => controller.changeFontSize(-4) : null,
              onIncrease: style.fontSize < CaptionStyle.maxFontSize ? () => controller.changeFontSize(4) : null,
            ),
          ),
          _Row(
            label: 'Visible lines',
            child: _Stepper(
              value: '${style.maxLines}',
              decreaseLabel: 'Fewer lines',
              increaseLabel: 'More lines',
              onDecrease: style.maxLines > 1 ? () => controller.setLines(style.maxLines - 1) : null,
              onIncrease:
                  style.maxLines < CaptionStyle.maxLinesAllowed ? () => controller.setLines(style.maxLines + 1) : null,
            ),
          ),
          const SizedBox(height: 4),
          Text('Text colour', style: AppTextStyles.caption()),
          const SizedBox(height: 6),
          _Swatches(
            kind: 'Text colour',
            options: _textColors,
            selected: style.textColor,
            onSelect: controller.setTextColor,
          ),
          const SizedBox(height: 12),
          Text('Background', style: AppTextStyles.caption()),
          const SizedBox(height: 6),
          _Swatches(
            kind: 'Background',
            options: _backgrounds,
            selected: style.backgroundColor,
            onSelect: controller.setBackground,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Opacity', style: AppTextStyles.caption()),
              Expanded(
                child: Slider(
                  value: style.backgroundOpacity,
                  min: 0,
                  max: 1,
                  divisions: 20,
                  label: '${(style.backgroundOpacity * 100).round()}%',
                  semanticFormatterCallback: (v) => 'Background opacity ${(v * 100).round()} percent',
                  onChanged: controller.setOpacity,
                ),
              ),
              SizedBox(
                width: 38,
                child: Text(
                  '${(style.backgroundOpacity * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.caption(color: context.textSecondaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Position', style: AppTextStyles.caption()),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<CaptionPosition>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: CaptionPosition.top, label: Text('Top')),
                ButtonSegment(value: CaptionPosition.middle, label: Text('Middle')),
                ButtonSegment(value: CaptionPosition.bottom, label: Text('Bottom')),
              ],
              selected: {style.position},
              onSelectionChanged: (s) => controller.setPosition(s.first),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              label: 'Reset appearance',
              icon: Icons.restart_alt,
              variant: AppButtonVariant.ghost,
              compact: true,
              onPressed: controller.resetStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// The captions as the audience will see them, scaled down from a 1280 x 720 screen.
class _Preview extends StatelessWidget {
  final CaptionStyle style;
  const _Preview({required this.style});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Preview of how captions will look',
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: 1280,
                height: 720,
                child: Stack(
                  children: [
                    const Positioned.fill(child: ColoredBox(color: Color(0xFF334155))),
                    Positioned.fill(
                      child: CaptionOverlay(
                        frame: CaptionFrame(
                          confirmed: 'This is how captions will look to your audience.',
                          interim: 'Words still being recognised appear slightly dimmer.',
                          visible: true,
                          style: style,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final Widget child;
  const _Row({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyles.caption())),
            child,
          ],
        ),
      );
}

class _Stepper extends StatelessWidget {
  final String value;
  final String decreaseLabel;
  final String increaseLabel;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  const _Stepper({
    required this.value,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: decreaseLabel,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove, size: 18),
          onPressed: onDecrease,
        ),
        SizedBox(
          width: 34,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: AppTextStyles.mono(color: context.textPrimaryColor),
          ),
        ),
        IconButton(
          tooltip: increaseLabel,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add, size: 18),
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  final String kind;
  final Map<String, Color> options;
  final Color selected;
  final ValueChanged<Color> onSelect;
  const _Swatches({
    required this.kind,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final entry in options.entries)
          Semantics(
            button: true,
            selected: entry.value == selected,
            label: '$kind ${entry.key}',
            child: Tooltip(
              message: entry.key,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onSelect(entry.value),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: entry.value,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: entry.value == selected ? AppColors.primary : context.borderColor,
                      width: entry.value == selected ? 3 : 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
