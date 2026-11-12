import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodCall;
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:window_manager/window_manager.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

/// The projector's own app — NOT a route inside [ShowApp]. `desktop_multi_
/// window` spins up a completely separate Flutter engine per window on
/// desktop, so this is a small, standalone widget tree that only ever
/// renders whatever the main window last told it to.
///
/// It positions and reveals itself: the target display's bounds arrive
/// via [initialPayload] (read from this window's own launch arguments,
/// available the instant its engine boots — no round-trip to the main
/// window needed), and it uses `window_manager` — called from within its
/// own engine/isolate, which is what actually lets it control *this*
/// specific native window rather than the main one — to move, fullscreen,
/// and show itself. After that, live slide/blackout updates arrive over
/// `desktop_multi_window`'s method channel.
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
  late Map<String, dynamic> _slide =
      Map<String, dynamic>.from(widget.initialPayload['slide'] as Map? ?? const {});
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
      final x = (widget.initialPayload['displayX'] as num?)?.toDouble() ?? 0;
      final y = (widget.initialPayload['displayY'] as num?)?.toDouble() ?? 0;
      final w = (widget.initialPayload['displayWidth'] as num?)?.toDouble() ?? 1280;
      final h = (widget.initialPayload['displayHeight'] as num?)?.toDouble() ?? 720;
      await windowManager.setBounds(Rect.fromLTWH(x, y, w, h));
      await windowManager.setAsFrameless();
      await windowManager.setFullScreen(true);
      await windowManager.show();
    } catch (_) {
      // Best-effort positioning — if any step fails (platform quirk,
      // permissions, etc.) we still try to at least reveal the window
      // rather than leave it invisible forever.
      try {
        await windowManager.show();
      } catch (_) {}
    }
  }

  Future<dynamic> _handleMethod(MethodCall call) async {
    if (!mounted) return null;
    switch (call.method) {
      case 'updateSlide':
        setState(() => _slide = Map<String, dynamic>.from(call.arguments as Map));
        break;
      case 'blackout':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        setState(() => _blackout = args['value'] as bool? ?? false);
        break;
      case 'closeSelf':
        try {
          await windowManager.close();
        } catch (_) {}
        break;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colorValue = _slide['accentColor'] as int?;
    final color = Color(colorValue ?? 0xFF2563EB);
    final title = _slide['title'] as String? ?? 'Waiting for presenter…';
    final subtitle = _slide['subtitle'] as String?;
    final number = _slide['number'];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: _blackout ? 0 : 1,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.7)],
              ),
            ),
            padding: const EdgeInsets.all(72),
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (number != null)
                  Text(
                    'Slide $number',
                    style: AppTextStyles.overline(color: Colors.white.withOpacity(0.75))
                        .copyWith(fontSize: 18, letterSpacing: 1.2),
                  ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: AppTextStyles.displayLg(color: Colors.white).copyWith(fontSize: 56, height: 1.1),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyLg(color: Colors.white.withOpacity(0.85)).copyWith(fontSize: 26),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
