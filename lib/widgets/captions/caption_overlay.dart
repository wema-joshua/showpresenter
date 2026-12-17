import 'package:flutter/material.dart';

import '../../core/models/caption_models.dart';
import '../../core/services/caption_buffer.dart';

/// Draws live captions over whatever is underneath. It holds no slide state,
/// so it keeps showing across slide changes, and it ignores the pointer.
///
/// Used by the audience window and by full-screen presenting on this screen.
/// Only the newest words that fit in the chosen number of lines are shown.
class CaptionOverlay extends StatelessWidget {
  final CaptionFrame frame;
  const CaptionOverlay({super.key, required this.frame});

  static Alignment _alignment(CaptionPosition p) => switch (p) {
        CaptionPosition.top => Alignment.topCenter,
        CaptionPosition.middle => Alignment.center,
        CaptionPosition.bottom => Alignment.bottomCenter,
      };

  @override
  Widget build(BuildContext context) {
    final style = frame.style;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          if (!box.hasBoundedWidth || !box.hasBoundedHeight) return const SizedBox.shrink();
          final padding = EdgeInsets.symmetric(
            horizontal: style.fontSize * 0.6,
            vertical: style.fontSize * 0.3,
          );
          final maxWidth = box.maxWidth * 0.9;
          final textWidth = (maxWidth - padding.horizontal).clamp(1.0, double.infinity).toDouble();

          final confirmed = frame.confirmed.isEmpty ? <String>[] : frame.confirmed.split(' ');
          final interim = frame.interim.isEmpty ? <String>[] : frame.interim.split(' ');
          final words = [...confirmed, ...interim];
          final firstInterim = confirmed.length;

          final soft = style.backgroundOpacity < 0.3; // little background: add a shadow for contrast
          final base = TextStyle(
            fontSize: style.fontSize,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: style.textColor,
            shadows: soft ? const [Shadow(blurRadius: 6, color: Colors.black)] : null,
          );
          // Words still being recognised are a little dimmer.
          final provisional = base.copyWith(color: style.textColor.withValues(alpha: 0.75));

          TextSpan spanFrom(int start) => TextSpan(
                style: base,
                children: [
                  for (var i = start; i < words.length; i++)
                    TextSpan(
                      text: i == start ? words[i] : ' ${words[i]}',
                      style: i >= firstInterim ? provisional : null,
                    ),
                ],
              );

          bool fits(int start) {
            final painter = TextPainter(
              text: spanFrom(start),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
            )..layout(maxWidth: textWidth);
            final lines = painter.computeLineMetrics().length;
            painter.dispose();
            return lines <= style.maxLines;
          }

          final start = words.isEmpty ? 0 : firstVisibleWord(words.length, fits);
          final margin = box.maxHeight * 0.05;

          return Align(
            alignment: _alignment(style.position),
            child: Padding(
              padding: EdgeInsets.all(margin),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: frame.visible && words.isNotEmpty ? 1 : 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: style.backgroundColor.withValues(alpha: style.backgroundOpacity),
                      borderRadius: BorderRadius.circular(style.fontSize * 0.3),
                    ),
                    child: Padding(
                      padding: padding,
                      child: Text.rich(
                        spanFrom(start),
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        maxLines: style.maxLines,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
