import 'dart:async';
import 'dart:ui' show Color;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai_models.dart';
import '../models/caption_models.dart';
import '../services/caption_buffer.dart';
import 'ai_session_provider.dart';
import 'settings_provider.dart';

class CaptionState {
  /// Captions are switched on (saved between sessions).
  final bool enabled;

  /// Temporarily hidden from the audience while still switched on.
  final bool paused;
  final CaptionStyle style;

  /// Words appear as they are spoken, not only when each sentence ends.
  final bool liveWords;
  final String confirmed;
  final String interim;

  /// Why captions are not working right now, for the presenter.
  final String? problem;

  const CaptionState({
    this.enabled = false,
    this.paused = false,
    this.liveWords = true,
    this.style = const CaptionStyle(),
    this.confirmed = '',
    this.interim = '',
    this.problem,
  });

  bool get hasText => confirmed.isNotEmpty || interim.isNotEmpty;

  CaptionState copyWith({
    bool? enabled,
    bool? paused,
    bool? liveWords,
    CaptionStyle? style,
    String? confirmed,
    String? interim,
    String? problem,
    bool clearProblem = false,
  }) =>
      CaptionState(
        enabled: enabled ?? this.enabled,
        paused: paused ?? this.paused,
        liveWords: liveWords ?? this.liveWords,
        style: style ?? this.style,
        confirmed: confirmed ?? this.confirmed,
        interim: interim ?? this.interim,
        problem: clearProblem ? null : problem ?? this.problem,
      );
}

/// Live captions. A consumer of the same recognised speech that drives
/// automatic slide navigation: it reads [AiSessionController.transcripts] and
/// never touches the microphone or the navigation logic.
class CaptionController extends Notifier<CaptionState> {
  /// Captions fade a few seconds after the presenter stops speaking, so old
  /// words do not linger over a slide.
  static const idleClear = Duration(seconds: 8);

  final CaptionBuffer _buffer = CaptionBuffer();
  final Map<String, Object> _unsaved = {};
  Timer? _idle;
  Timer? _saveTimer;
  bool _hydrated = false;

  @override
  CaptionState build() {
    final sub = ref.read(aiSessionProvider.notifier).transcripts.listen(_onLine);
    ref.onDispose(() {
      sub.cancel();
      _idle?.cancel();
      _saveTimer?.cancel();
    });
    ref.listen<ListeningState>(aiSessionProvider.select((s) => s.listening), _onListening);
    ref.listen<String?>(aiSessionProvider.select((s) => s.error), _onError);
    // Settings may load after this is created; apply them once.
    ref.listen<AsyncValue<Map<String, dynamic>>>(settingsProvider, (_, next) {
      final saved = next.value;
      if (!_hydrated && saved != null) _hydrate(saved);
    });
    final saved = ref.read(settingsProvider).value;
    _hydrated = saved != null;
    return CaptionState(
      enabled: saved?['captionsEnabled'] == true,
      liveWords: saved?['captionInterim'] != false,
      style: CaptionStyle.fromSettings(saved),
    );
  }

  void _hydrate(Map<String, dynamic> saved) {
    _hydrated = true;
    state = state.copyWith(
      enabled: saved['captionsEnabled'] == true,
      liveWords: saved['captionInterim'] != false,
      style: CaptionStyle.fromSettings(saved),
    );
  }

  // --- speech in -----------------------------------------------------------

  void _onLine(TranscriptLine line) {
    if (!state.enabled || state.paused) return;
    final changed = _buffer.apply(
      id: line.id,
      text: line.captionText,
      isFinal: line.isFinal,
      seq: line.seq,
    );
    if (!changed) return;
    _publish();
    _idle?.cancel();
    _idle = Timer(idleClear, () {
      _buffer.clear();
      _publish();
    });
  }

  void _publish() => state = state.copyWith(
        confirmed: _buffer.confirmed,
        interim: _buffer.interim,
      );

  void _onListening(ListeningState? previous, ListeningState next) {
    if (next == ListeningState.listening) {
      state = state.copyWith(clearProblem: true);
    }
    if (next == ListeningState.idle || next == ListeningState.paused) {
      // A sentence cut off mid-way will not be confirmed.
      if (_buffer.clearInterim()) _publish();
    }
  }

  void _onError(String? previous, String? next) {
    if (next == null) {
      state = state.copyWith(clearProblem: true);
    } else if (state.enabled) {
      state = state.copyWith(problem: next);
    }
  }

  // --- presenter controls --------------------------------------------------

  /// Switches captions on. Captions need the microphone, so this also starts
  /// listening if it is not already (slide navigation follows the existing
  /// automatic-switch settings).
  void start() {
    state = state.copyWith(enabled: true, paused: false, clearProblem: true);
    _remember({'captionsEnabled': true});
    if (ref.read(aiSessionProvider).listening == ListeningState.idle) {
      ref.read(aiSessionProvider.notifier).start();
    }
  }

  /// Switches captions off and clears them. Listening, and so automatic slide
  /// navigation, carries on.
  void stop() {
    _idle?.cancel();
    _buffer.clear();
    state = state.copyWith(enabled: false, paused: false, confirmed: '', interim: '', clearProblem: true);
    _remember({'captionsEnabled': false});
  }

  /// Hides captions from the audience without stopping anything else.
  void pause() {
    if (!state.enabled) return;
    _idle?.cancel();
    _buffer.clear();
    state = state.copyWith(paused: true, confirmed: '', interim: '');
  }

  void resume() {
    if (state.enabled) state = state.copyWith(paused: false);
  }

  void toggle() => state.enabled ? stop() : start();

  /// Words as they are spoken, or only whole sentences (uses less processor time).
  void setLiveWords(bool value) {
    state = state.copyWith(liveWords: value);
    if (!value && _buffer.clearInterim()) _publish();
    ref.read(aiSessionProvider.notifier).setCaptionInterim(value);
    _remember({'captionInterim': value});
  }

  // --- appearance ----------------------------------------------------------

  void _style(CaptionStyle style, Map<String, Object> changes) {
    state = state.copyWith(style: style);
    _remember(changes);
  }

  void setFontSize(double size) {
    final s = state.style.copyWith(fontSize: size);
    _style(s, {'captionFontSize': s.fontSize});
  }

  void changeFontSize(double step) => setFontSize(state.style.fontSize + step);

  void setTextColor(Color color) {
    final s = state.style.copyWith(textColor: color);
    _style(s, {'captionTextColor': CaptionStyle.hex(s.textColor)});
  }

  void setBackground(Color color) {
    final s = state.style.copyWith(backgroundColor: color);
    _style(s, {'captionBackground': CaptionStyle.hex(s.backgroundColor)});
  }

  void setOpacity(double opacity) {
    final s = state.style.copyWith(backgroundOpacity: opacity);
    _style(s, {'captionOpacity': s.backgroundOpacity});
  }

  void setPosition(CaptionPosition position) {
    final s = state.style.copyWith(position: position);
    _style(s, {'captionPosition': s.position.name});
  }

  void setLines(int lines) {
    final s = state.style.copyWith(maxLines: lines);
    _style(s, {'captionLines': s.maxLines});
  }

  void resetStyle() {
    const s = CaptionStyle();
    _style(s, {
      'captionFontSize': s.fontSize,
      'captionTextColor': CaptionStyle.hex(s.textColor),
      'captionBackground': CaptionStyle.hex(s.backgroundColor),
      'captionOpacity': s.backgroundOpacity,
      'captionPosition': s.position.name,
      'captionLines': s.maxLines,
    });
  }

  // --- saving --------------------------------------------------------------

  // Sliders and buttons change values quickly; save once they settle.
  void _remember(Map<String, Object> changes) {
    _unsaved.addAll(changes);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), _flush);
  }

  Future<void> _flush() async {
    final pending = Map<String, Object>.of(_unsaved);
    _unsaved.clear();
    try {
      final settings = ref.read(settingsProvider.notifier);
      for (final entry in pending.entries) {
        await settings.save(entry.key, entry.value);
      }
    } catch (_) {
      // Not saved (the app may be closing); the change still applies now.
    }
  }
}

final captionProvider = NotifierProvider<CaptionController, CaptionState>(
  CaptionController.new,
);

/// What the audience screen draws. Only changes when something visible does.
final captionFrameProvider = Provider<CaptionFrame>((ref) {
  final c = ref.watch(captionProvider);
  return CaptionFrame(
    confirmed: c.confirmed,
    interim: c.interim,
    style: c.style,
    visible: c.enabled && !c.paused && c.hasText,
  );
});
