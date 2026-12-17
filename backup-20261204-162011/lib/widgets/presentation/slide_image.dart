import 'package:flutter/material.dart';

/// The one way a rendered slide is drawn: viewer, thumbnails, full screen
/// and audience window. Shows loading and failure states, never a made-up slide.
class SlideImage extends StatelessWidget {
  final String? url;
  final int? number;
  final BoxFit fit;
  final int? cacheWidth;
  /// Small thumbnails show an icon instead of text.
  final bool compact;

  const SlideImage({
    super.key,
    required this.url,
    this.number,
    this.fit = BoxFit.contain,
    this.cacheWidth,
    this.compact = false,
  });

  Widget _unavailable() => Center(
        child: compact
            ? const Icon(Icons.image_not_supported_outlined, size: 16, color: Colors.grey)
            : Text(
                'Slide ${number ?? ''} could not be shown',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
      );

  @override
  Widget build(BuildContext context) {
    final source = url;
    if (source == null) return _unavailable();
    return Image.network(
      source,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, immediate) => immediate || frame != null
          ? child
          : const Center(
              child: SizedBox(
                  width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
      errorBuilder: (context, error, _) {
        debugPrint('Slide $number image failed to load');
        return _unavailable();
      },
    );
  }
}
