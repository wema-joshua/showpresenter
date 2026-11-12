import 'dart:convert';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import '../models/display_info.dart';

/// Thin wrapper around `desktop_multi_window`'s [WindowController] API so
/// nothing else in the app touches the plugin directly.
///
/// Positioning is handled entirely by the projector window itself at
/// startup — it reads the target display's bounds out of its own launch
/// `arguments`, which are available the instant its engine boots, with no
/// round-trip back to the main window. `invokeMethod` below is only ever
/// used afterwards, for live slide/blackout updates and to ask the
/// projector to close itself, once we're sure its handler is registered.
class ProjectorChannel {
  ProjectorChannel._();

  static Future<String> openOnDisplay(
    DisplayInfo display,
    Map<String, dynamic> initialSlidePayload,
  ) async {
    final launchPayload = {
      'displayX': display.bounds.left,
      'displayY': display.bounds.top,
      'displayWidth': display.bounds.width,
      'displayHeight': display.bounds.height,
      'slide': initialSlidePayload,
    };

    final controller = await WindowController.create(
      WindowConfiguration(
        hiddenAtLaunch: true,
        arguments: jsonEncode(launchPayload),
      ),
    );
    return controller.windowId;
  }

  static Future<void> sendSlideUpdate(String windowId, Map<String, dynamic> payload) async {
    try {
      await WindowController.fromWindowId(windowId).invokeMethod('updateSlide', payload);
    } catch (_) {}
  }

  static Future<void> sendBlackout(String windowId, bool blackout) async {
    try {
      await WindowController.fromWindowId(windowId).invokeMethod('blackout', {'value': blackout});
    } catch (_) {}
  }

  static Future<void> close(String windowId) async {
    try {
      await WindowController.fromWindowId(windowId).invokeMethod('closeSelf');
    } catch (_) {}
  }
}
