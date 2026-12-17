import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodCall;
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:window_manager/window_manager.dart';

import '../../widgets/presentation/slide_image.dart';

/// The audience window: its own Flutter engine that shows only the slide.
/// It moves itself to the chosen display, goes full screen, then follows
/// messages from the presentation display manager.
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
  bool _blackout = false;

  @override
  void initState() {
    super.initState();
    widget.controller.setWindowMethodHandler(_handleMethod);
    _positionAndShow();
  }

  Future<void> _positionAndShow() async {
    try {
      await windowManager.ensureInitialized();
      double read(String key, double fallback) =>
          (widget.initialPayload[key] as num?)?.toDouble() ?? fallback;
      final bounds = Rect.fromLTWH(
        read('displayX', 0),
        read('displayY', 0),
        read('displayWidth', 1280),
        read('displayHeight', 720),
      );
      await windowManager.setAsFrameless();
      await windowManager.show();
      // Twice: after the first move the window takes the target display's
      // scaling, which makes the second placement accurate.
      final inner = bounds.deflate(bounds.shortestSide * 0.1);
      await windowManager.setBounds(inner);
      await Future.delayed(const Duration(milliseconds: 150));
      await windowManager.setBounds(inner);
      await windowManager.setFullScreen(true);
    } catch (e) {
      debugPrint('Audience window could not be positioned: $e');
      try {
        await windowManager.show();
      } catch (_) {}
    }
  }

  Future<dynamic> _handleMethod(MethodCall call) async {
    if (!mounted) return null;
    switch (call.method) {
      case 'updateSlide':
        setState(
          () => _slide = Map<String, dynamic>.from(call.arguments as Map),
        );
      case 'blackout':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        setState(() => _blackout = args['value'] as bool? ?? false);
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Builder(
          builder: (context) {
            // Load the next slide early so the change is immediate.
            final next = _slide['nextImageUrl'] as String?;
            if (next != null) {
              precacheImage(NetworkImage(next), context, onError: (_, _) {});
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
      ),
    );
  }
}
