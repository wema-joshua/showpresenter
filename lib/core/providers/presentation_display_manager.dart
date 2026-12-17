import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/caption_models.dart';
import '../models/display_info.dart';
import '../models/slide_model.dart';
import '../services/display_logic.dart';
import '../services/display_service.dart';
import '../services/projector_channel.dart';
import 'app_providers.dart';
import 'caption_provider.dart';

enum OutputMode { idle, external, primary }

class PresentationOutput {
  final OutputMode mode;
  final String? presentationId;

  /// Display the audience window is on; null while it is disconnected.
  final DisplayInfo? display;
  final bool blackout;
  final bool busy;

  /// Something the presenter should be told.
  final String? message;

  const PresentationOutput({
    this.mode = OutputMode.idle,
    this.presentationId,
    this.display,
    this.blackout = false,
    this.busy = false,
    this.message,
  });
}

/// The single owner of presentation output: which screen, the one audience
/// window, keeping it on the current slide, and reacting to display changes.
class PresentationDisplayManager extends Notifier<PresentationOutput> {
  List<SlideModel> _slides = const [];
  String? _windowId;
  String? _preferredId;
  Timer? _monitor;
  bool _checking = false;
  Timer? _captionTimer;
  bool _captionDirty = false;

  @override
  PresentationOutput build() {
    ref.listen<int>(currentSlideIndexProvider, (_, _) => _pushSlide());
    // Captions are their own layer: they follow speech, not slides.
    ref.listen<CaptionFrame>(captionFrameProvider, (_, _) => _queueCaption());
    ref.onDispose(() {
      _monitor?.cancel();
      _captionTimer?.cancel();
    });
    return const PresentationOutput();
  }

  void _set({
    OutputMode? mode,
    DisplayInfo? display,
    bool clearDisplay = false,
    bool? blackout,
    bool? busy,
    String? message,
  }) {
    state = PresentationOutput(
      mode: mode ?? state.mode,
      presentationId: state.presentationId,
      display: clearDisplay ? null : display ?? state.display,
      blackout: blackout ?? state.blackout,
      busy: busy ?? state.busy,
      message: message,
    );
  }

  /// Starts presenting. Returns the mode used; for [OutputMode.primary]
  /// the caller shows the full-screen view on this screen.
  Future<OutputMode> start(
    String presentationId,
    List<SlideModel> slides, {
    String? displayId,
    bool thisScreen = false,
  }) async {
    if (state.busy || slides.isEmpty) return state.mode;
    if (state.mode != OutputMode.idle) await stop();
    _slides = slides;
    _preferredId = displayId;
    state = PresentationOutput(presentationId: presentationId, busy: true);

    final target = thisScreen
        ? null
        : chooseExternal(
            await DisplayService.listDisplays(),
            preferredId: displayId,
          );

    if (target == null) {
      _set(
        mode: OutputMode.primary,
        busy: false,
        message: thisScreen
            ? null
            : 'No second display found, so presenting on this screen (Esc exits). '
                  'A mirrored TV shows the same picture. For separate presenter controls, '
                  'press Win+P and choose Extend.',
      );
      return OutputMode.primary;
    }

    final error = await _openWindow(target);
    if (error != null) {
      _set(
        mode: OutputMode.primary,
        busy: false,
        message: '$error Presenting on this screen instead.',
      );
      return OutputMode.primary;
    }
    _set(mode: OutputMode.external, display: target, busy: false);
    _monitor = Timer.periodic(const Duration(seconds: 2), (_) => _check());
    return OutputMode.external;
  }

  Map<String, dynamic> _payload() {
    final i = ref
        .read(currentSlideIndexProvider)
        .clamp(0, _slides.length - 1)
        .toInt();
    return {
      'number': _slides[i].number,
      'imageUrl': _slides[i].thumbnailUrl,
      'nextImageUrl': i + 1 < _slides.length
          ? _slides[i + 1].thumbnailUrl
          : null,
    };
  }

  /// Returns null on success, otherwise why the window could not be used.
  Future<String?> _openWindow(DisplayInfo display) async {
    final String id;
    try {
      id = await ProjectorChannel.open(display, _payload());
    } catch (e) {
      debugPrint('Could not create the audience window: $e');
      return 'The audience window could not be created.';
    }
    // The new window is ready once it accepts a message.
    for (var attempt = 0; attempt < 20; attempt++) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (await ProjectorChannel.send(id, 'updateSlide', _payload())) {
        _windowId = id;
        await ProjectorChannel.show(
          id,
        ); // backstop: make sure the hidden window becomes visible
        if (state.blackout) {
          await ProjectorChannel.send(id, 'blackout', {'value': true});
        }
        _sendCaption(); // a window that is opened or reopened mid-sentence catches up at once
        return null;
      }
    }
    await ProjectorChannel.send(id, 'closeSelf');
    return 'The audience window did not respond (see the projector setup step in DEMO.md).';
  }

  void _pushSlide() {
    final id = _windowId;
    if (id != null && _slides.isNotEmpty) {
      ProjectorChannel.send(id, 'updateSlide', _payload());
    }
  }

  /// Sends at once, then at most about every 60 ms, always ending on the
  /// newest text, so fast provisional updates never queue up.
  void _queueCaption() {
    if (_windowId == null) return;
    if (_captionTimer?.isActive ?? false) {
      _captionDirty = true;
      return;
    }
    _sendCaption();
    _captionTimer = Timer(const Duration(milliseconds: 60), () {
      if (!_captionDirty) return;
      _captionDirty = false;
      _sendCaption();
    });
  }

  void _sendCaption() {
    final id = _windowId;
    if (id == null) return;
    ProjectorChannel.send(id, 'updateCaption', ref.read(captionFrameProvider).toMessage());
  }

  Future<void> _closeWindow() async {
    final id = _windowId;
    _windowId = null;
    if (id != null) await ProjectorChannel.send(id, 'closeSelf');
  }

  Future<void> _check() async {
    if (_checking || state.mode != OutputMode.external) return;
    _checking = true;
    try {
      final id = _windowId;
      if (id != null && !await ProjectorChannel.exists(id)) {
        _windowId = null;
        await stop(message: 'The audience window was closed.');
        return;
      }
      final displays = await DisplayService.listDisplays();
      if (state.mode != OutputMode.external) return;
      switch (reconcile(state.display, displays, preferredId: _preferredId)) {
        case DisplayAction.none:
          break;
        case DisplayAction.close:
          await _closeWindow();
          _set(
            clearDisplay: true,
            message: 'Audience display disconnected. It will resume when reconnected.',
          );
        case DisplayAction.open:
        case DisplayAction.move:
          await _closeWindow();
          final target = chooseExternal(displays, preferredId: _preferredId);
          if (target == null) break;
          final error = await _openWindow(target);
          if (state.mode != OutputMode.external) {
            await _closeWindow(); // stopped while opening
          } else if (error != null) {
            _set(clearDisplay: true, message: error);
          } else {
            _set(display: target);
          }
      }
    } finally {
      _checking = false;
    }
  }

  void toggleBlackout() {
    final next = !state.blackout;
    _set(blackout: next);
    final id = _windowId;
    if (id != null) ProjectorChannel.send(id, 'blackout', {'value': next});
  }

  Future<void> stop({String? message}) async {
    _monitor?.cancel();
    _monitor = null;
    state = PresentationOutput(message: message);
    await _closeWindow();
  }
}

final presentationDisplayProvider =
    NotifierProvider<PresentationDisplayManager, PresentationOutput>(
      PresentationDisplayManager.new,
    );
