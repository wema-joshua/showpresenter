import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/models/caption_models.dart';
import '../../widgets/captions/caption_overlay.dart';
import '../../widgets/presentation/slide_image.dart';

/// The audience window: its own Flutter engine that shows only the slide and,
/// when switched on, live captions in a layer above it.
/// It moves itself to the chosen display, goes full screen, then follows
/// messages from the presentation display manager.
///
/// Move the mouse over it to reveal Minimise and Full screen buttons.
/// F11 or a double-click toggles full screen; Esc leaves it.
class ProjectorWindowApp extends StatefulWidget {
  final WindowController controller;
  final Map<String, dynamic> initialPayload;

  const ProjectorWindowApp({
    super.key,
    required this.controller,
    required this.initialPayload,
  });

  @override
  State<ProjectorWindowApp> createState() => _ProjectorWindowAppState();
}

class _ProjectorWindowAppState extends State<ProjectorWindowApp> {
  late Map<String, dynamic> _slide = Map<String, dynamic>.from(
    widget.initialPayload['slide'] as Map? ?? const {},
  );
  CaptionFrame _caption = const CaptionFrame();
  bool _blackout = false;
  bool _fullScreen = false;
  bool _controlsVisible = false;
  Timer? _hideTimer;
  Rect? _target; // the whole display this window belongs on

  @override
  void initState() {
    super.initState();
    widget.controller.setWindowMethodHandler(_handleMethod);
    _positionAndShow();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  Rect get _inner => _target!.deflate(_target!.shortestSide * 0.1);

  Future<void> _positionAndShow() async {
    try {
      await windowManager.ensureInitialized();
      double read(String key, double fallback) =>
          (widget.initialPayload[key] as num?)?.toDouble() ?? fallback;
      _target = Rect.fromLTWH(
        read('displayX', 0),
        read('displayY', 0),
        read('displayWidth', 1280),
        read('displayHeight', 720),
      );
      await windowManager.setAsFrameless();
      await windowManager.show();
      await _enterFullScreen();
    } catch (e) {
      debugPrint('Audience window could not be positioned: $e');
      try {
        await windowManager.show();
      } catch (_) {}
    }
  }

  /// Writes to the console and to %LOCALAPPDATA%\ShowPresenter\logs\audience-window.log
  /// so problems can be diagnosed without a developer console.
  Future<void> _log(String text) async {
    debugPrint('Audience window: $text');
    try {
      final base = Platform.environment['LOCALAPPDATA'] ?? '.';
      final dir = Directory('$base\\ShowPresenter\\logs');
      await dir.create(recursive: true);
      await File('${dir.path}\\audience-window.log').writeAsString(
        '${DateTime.now().toIso8601String()} $text\n',
        mode: FileMode.append,
      );
    } catch (_) {}
  }

  bool _near(Rect a, Rect b) =>
      (a.left - b.left).abs() < 6 &&
      (a.top - b.top).abs() < 6 &&
      (a.width - b.width).abs() < 6 &&
      (a.height - b.height).abs() < 6;

  /// Makes the borderless window cover the whole target display and stay on
  /// top (so it also hides the taskbar). This does not rely on the plugin's
  /// own full-screen call, which does nothing inside this second window.
  Future<void> _enterFullScreen() async {
    final target = _target;
    if (target == null) return;
    await _log('target display $target');

    // Placed repeatedly: after the first move the window takes the target
    // display's scaling, which makes the next placement exact.
    for (var attempt = 0; attempt < 5; attempt++) {
      try {
        await windowManager.setAlwaysOnTop(true);
        await windowManager.setBounds(target);
        await Future.delayed(const Duration(milliseconds: 250));
        final now = await windowManager.getBounds();
        await _log('attempt $attempt: window is now $now');
        if (_near(now, target)) break;
      } catch (e) {
        await _log('attempt $attempt failed: $e');
      }
    }
    if (mounted) setState(() => _fullScreen = true);
  }

  Future<void> _leaveFullScreen() async {
    try {
      await windowManager.setAlwaysOnTop(false);
      if (_target != null) await windowManager.setBounds(_inner);
    } catch (e) {
      await _log('could not leave full screen: $e');
    }
    if (mounted) setState(() => _fullScreen = false);
  }

  Future<void> _setFullScreen(bool value) =>
      value ? _enterFullScreen() : _leaveFullScreen();

  Future<void> _toggleFullScreen() => _setFullScreen(!_fullScreen);

  void _showControls() {
    _hideTimer?.cancel();
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _hideTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _controlsVisible = false);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.f11) {
      _toggleFullScreen();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape && _fullScreen) {
      _leaveFullScreen();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<dynamic> _handleMethod(MethodCall call) async {
    if (!mounted) return null;
    switch (call.method) {
      case 'updateSlide':
        setState(
          () => _slide = Map<String, dynamic>.from(call.arguments as Map),
        );
      case 'updateCaption':
        // Separate from the slide, so a slide change never clears captions.
        final frame = CaptionFrame.fromMessage(Map<String, dynamic>.from(call.arguments as Map));
        setState(() => _caption = frame);
      case 'blackout':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        setState(() => _blackout = args['value'] as bool? ?? false);
      case 'setFullScreen':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        await _setFullScreen(args['value'] as bool? ?? true);
      case 'closeSelf':
        // Reply first, then close.
        Future.delayed(const Duration(milliseconds: 50), () async {
          try {
            await windowManager.close();
          } catch (e) {
            debugPrint('Audience window did not close: $e');
          }
        });
    }
    return null;
  }

  Widget _controlBar() {
    return IgnorePointer(
      ignoring: !_controlsVisible,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: _controlsVisible ? 1 : 0,
        child: DragToMoveArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Minimise',
                  icon: const Icon(Icons.minimize, color: Colors.white),
                  onPressed: () => windowManager.minimize(),
                ),
                IconButton(
                  tooltip: _fullScreen
                      ? 'Exit full screen (F11)'
                      : 'Full screen (F11)',
                  icon: Icon(
                    _fullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                    color: Colors.white,
                  ),
                  onPressed: _toggleFullScreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: MouseRegion(
            // Hide the pointer on the audience screen once it stops moving.
            cursor: (_controlsVisible || !_fullScreen)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.none,
            onHover: (_) => _showControls(),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onDoubleTap: _toggleFullScreen,
              child: Stack(
                children: [
                  Builder(
                    builder: (context) {
                      // Load the next slide early so the change is immediate.
                      final next = _slide['nextImageUrl'] as String?;
                      if (next != null) {
                        precacheImage(
                          NetworkImage(next),
                          context,
                          onError: (_, _) {},
                        );
                      }
                      return AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity: _blackout ? 0 : 1,
                        child: SizedBox.expand(
                          child: SlideImage(
                            url: _slide['imageUrl'] as String?,
                            number: _slide['number'] as int?,
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned.fill(child: CaptionOverlay(frame: _caption)),
                  Positioned(top: 12, right: 12, child: _controlBar()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
