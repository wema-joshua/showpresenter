import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/foundation.dart';

import '../models/display_info.dart';

/// Thin wrapper around `desktop_multi_window`. Only the presentation
/// display manager uses it.
///
/// The projector positions itself from its launch arguments; afterwards
/// it receives slide, blackout and close messages.
class ProjectorChannel {
  ProjectorChannel._();

  static Future<String> open(
    DisplayInfo display,
    Map<String, dynamic> slide,
  ) async {
    final controller = await WindowController.create(
      WindowConfiguration(
        hiddenAtLaunch: true,
        arguments: jsonEncode({
          'displayX': display.bounds.left,
          'displayY': display.bounds.top,
          'displayWidth': display.bounds.width,
          'displayHeight': display.bounds.height,
          'slide': slide,
        }),
      ),
    );
    return controller.windowId;
  }

  /// Makes the hidden window visible using the plugin's own native call,
  /// which does not depend on window_manager working inside the sub-window.
  static Future<void> show(String windowId) async {
    try {
      await WindowController.fromWindowId(windowId).show();
    } catch (e) {
      debugPrint('Projector show failed: $e');
    }
  }

  /// False if the window did not receive the message.
  static Future<bool> send(
    String windowId,
    String method, [
    Map<String, dynamic>? args,
  ]) async {
    try {
      await WindowController.fromWindowId(windowId).invokeMethod(method, args);
      return true;
    } catch (e) {
      debugPrint('Projector $method failed: $e');
      return false;
    }
  }

  /// Whether the window still exists (the user may have closed it).
  static Future<bool> exists(String windowId) async {
    try {
      final all = await WindowController.getAll();
      return all.any((w) => w.windowId == windowId);
    } catch (_) {
      return true; // unknown: do not tear down a window that may be fine
    }
  }
}
