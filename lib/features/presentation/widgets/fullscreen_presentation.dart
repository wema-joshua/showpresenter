import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../../core/models/ai_models.dart';
import '../../../core/models/slide_model.dart';
import '../../../core/providers/ai_session_provider.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/caption_provider.dart';
import '../../../widgets/captions/caption_overlay.dart';
import '../../../widgets/presentation/slide_image.dart';

/// Shows the current slide over the whole screen. Works with a mirrored
/// (cast or duplicated) TV, where there is no second display to open.
///
/// Only the slide is shown; short notices fade after a few seconds.
///
/// Live captions, when on, are drawn over the slide.
///
/// Keys: arrows / space move, L starts or stops listening, C switches
/// captions on or off, Enter accepts a suggested slide, Esc leaves.
class FullscreenPresentation extends ConsumerStatefulWidget {
  final List<SlideModel> slides;
  final String? notice;
  const FullscreenPresentation({super.key, required this.slides, this.notice});

  @override
  ConsumerState<FullscreenPresentation> createState() =>
      _FullscreenPresentationState();
}

class _FullscreenPresentationState
    extends ConsumerState<FullscreenPresentation> {
  String? _toast;
  Timer? _toastTimer;
  bool _wasFullScreen = false;

  @override
  void initState() {
    super.initState();
    _setFullScreen(true);
    _show(widget.notice ?? 'Presenting. L: listen  C: captions  Esc: exit');
  }

  void _show(String text) {
    _toastTimer?.cancel();
    _toast = text;
    _toastTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    if (!_wasFullScreen) _setFullScreen(false);
    super.dispose();
  }

  Future<void> _setFullScreen(bool value) async {
    try {
      await windowManager.ensureInitialized();
      if (value) _wasFullScreen = await windowManager.isFullScreen();
      await windowManager.setFullScreen(value);
    } catch (e) {
      debugPrint('Full screen change failed: $e');
    }
  }

  int get _last => widget.slides.length - 1;

  void _move(int step) {
    final index = (ref.read(currentSlideIndexProvider) + step)
        .clamp(0, _last)
        .toInt();
    ref.read(currentSlideIndexProvider.notifier).state = index;
    ref
        .read(aiSessionProvider.notifier)
        .manualOverride(widget.slides[index].number);
  }

  void _toggleListening() {
    final session = ref.read(aiSessionProvider.notifier);
    ref.read(aiSessionProvider).listening == ListeningState.idle
        ? session.start()
        : session.stop();
  }

  void _toggleCaptions() {
    final captions = ref.read(captionProvider.notifier);
    captions.toggle();
    setState(() => _show(ref.read(captionProvider).enabled ? 'Captions on' : 'Captions off'));
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(currentSlideIndexProvider).clamp(0, _last).toInt();
    final captionFrame = ref.watch(captionFrameProvider);
    final slide = widget.slides[index];
    // Tell the presenter about listening changes without a permanent overlay.
    ref.listen(aiSessionProvider, (previous, next) {
      final wasListening =
          previous != null && previous.listening != ListeningState.idle;
      final listening = next.listening != ListeningState.idle;
      if (next.error != null && next.error != previous?.error) {
        setState(() => _show('Voice control unavailable. Use the arrow keys.'));
      } else if (wasListening != listening) {
        setState(() => _show(listening ? 'Listening' : 'Stopped listening'));
      }
    });
    final nextUrl = index < _last
        ? widget.slides[index + 1].thumbnailUrl
        : null;
    if (nextUrl != null) {
      precacheImage(NetworkImage(nextUrl), context, onError: (_, _) {});
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.pageDown): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.space): () => _move(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
          const SingleActivator(LogicalKeyboardKey.pageUp): () => _move(-1),
          const SingleActivator(LogicalKeyboardKey.keyL): _toggleListening,
          const SingleActivator(LogicalKeyboardKey.keyC): _toggleCaptions,
          const SingleActivator(LogicalKeyboardKey.enter): ref
              .read(aiSessionProvider.notifier)
              .acceptSuggestion,
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).pop(),
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: SlideImage(
                  url: slide.thumbnailUrl,
                  number: slide.number,
                ),
              ),
              Positioned.fill(child: CaptionOverlay(frame: captionFrame)),
              if (_toast != null)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 20,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      color: Colors.black87,
                      child: Text(
                        _toast!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
