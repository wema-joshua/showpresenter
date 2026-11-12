import 'package:flutter/material.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/models/ai_models.dart';
import '../../core/theme/app_text_styles.dart';

class TranscriptBubble extends StatelessWidget {
  final TranscriptLine line;
  final bool isLatest;

  const TranscriptBubble({super.key, required this.line, this.isLatest = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: isLatest ? Theme.of(context).colorScheme.primary : context.textTertiaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  '${line.speaker} · ${_time(line.timestamp)}',
                  style: AppTextStyles.caption(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              line.text,
              style: isLatest
                  ? AppTextStyles.bodyMedium(color: context.textPrimaryColor)
                  : AppTextStyles.body(color: context.textSecondaryColor),
            ),
          ],
        ),
      ),
    );
  }

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Three animated dots shown while the AI is "typing" / actively analyzing.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_controller.value - i * 0.2) % 1.0;
            final scale = 0.6 + (t < 0.5 ? t : 1 - t) * 0.8;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: context.textTertiaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
