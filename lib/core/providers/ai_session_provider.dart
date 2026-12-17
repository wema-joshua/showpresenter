import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/ai_models.dart';
import '../network/api_config.dart';
import 'app_providers.dart';
import 'settings_provider.dart';

/// Everything the AI panel needs to render, kept in one place so the UI
/// can watch a single provider instead of juggling five.
class AiSessionState {
  final ListeningState listening;
  final bool connected;
  final List<TranscriptLine> transcript;
  final AiInsight? insight;
  final List<ActivityEntry> activity;
  final String? error;
  /// Slide waiting for the presenter's approval (manual confirmation).
  final int? pendingSlide;

  const AiSessionState({
    this.listening = ListeningState.idle,
    this.connected = false,
    this.transcript = const [],
    this.insight,
    this.activity = const [],
    this.error,
    this.pendingSlide,
  });

  AiSessionState copyWith({
    ListeningState? listening,
    bool? connected,
    List<TranscriptLine>? transcript,
    AiInsight? insight,
    List<ActivityEntry>? activity,
    String? error,
    bool clearError = false,
    int? pendingSlide,
    bool clearPending = false,
  }) =>
      AiSessionState(
        listening: listening ?? this.listening,
        connected: connected ?? this.connected,
        transcript: transcript ?? this.transcript,
        insight: insight ?? this.insight,
        activity: activity ?? this.activity,
        error: clearError ? null : error ?? this.error,
        pendingSlide: clearPending ? null : pendingSlide ?? this.pendingSlide,
      );
}

/// Owns the WebSocket connection to `{wsBaseUrl}/ai/session/{presentationId}`.
///
/// Expected wire format — see the README's "API contract" section for the
/// full spec:
///  - Server → client: `{"type":"transcript","line":{...}}`,
///    `{"type":"insight",...}`, `{"type":"activity",...}`,
///    `{"type":"state","listening":"listening"}`
///  - Client → server: `{"type":"control","action":"start"}` (also stop /
///    pause / resume / rebuild_index), `{"type":"override","slideNumber":N}`
///
/// Raw microphone capture isn't wired up here — this controller only
/// carries control messages and whatever the backend pushes back. Piping
/// real audio in is the one piece intentionally left for you, since it
/// depends on how your backend wants audio delivered (chunked over this
/// same socket, a separate stream, etc.) — see the README note.
class AiSessionController extends Notifier<AiSessionState> {
  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  String? _presentationId;
  Timer? _retry;
  int? _aiTarget;

  // Every recognised result is also published here, so features that need
  // the speech (live captions, and later sign-language translation) can
  // consume it without going through the transcript list shown in the panel.
  final _transcripts = StreamController<TranscriptLine>.broadcast();
  Stream<TranscriptLine> get transcripts => _transcripts.stream;

  @override
  AiSessionState build() {
    ref.onDispose(() {
      _transcripts.close();
      _retry?.cancel();
      _sub?.cancel();
      _channel?.sink.close();
    });
    return const AiSessionState();
  }

  Future<void> connect(String presentationId) async {
    if (_presentationId == presentationId && state.connected) return;
    final changed = _presentationId != presentationId;
    await _teardown();
    _presentationId = presentationId;
    if (changed) {
      state = const AiSessionState();
      ref.read(currentSlideIndexProvider.notifier).state = 0;
    }
    await _open(presentationId);
    try {
      final settings = await ref.read(settingsProvider.future);
      if (changed && settings['autoStartAi'] == true && state.connected) start();
    } catch (_) {}
  }

  Future<void> _open(String presentationId) async {
    try {
      final uri = Uri.parse(
          '${ApiConfig.wsBaseUrl}/ai/session/$presentationId?token=${ApiConfig.token ?? ''}');
      final channel = WebSocketChannel.connect(uri);
      await channel.ready;
      if (_presentationId != presentationId) {
        await channel.sink.close();
        return;
      }
      _channel = channel;
      state = state.copyWith(connected: true, clearError: true);
      _sub = channel.stream.listen(
        _handleMessage,
        onError: (_) => _lost(presentationId),
        onDone: () => _lost(presentationId),
      );
    } catch (_) {
      _lost(presentationId);
    }
  }

  void _lost(String presentationId) {
    state = state.copyWith(
        connected: false,
        listening: ListeningState.idle,
        error: 'Backend connection lost. Retrying…');
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 2), () {
      if (_presentationId == presentationId) _open(presentationId);
    });
  }

  /// True once if this slide change was made by the AI, so it is not
  /// reported back to the backend as a manual override.
  bool consumeAiChange(int slideNumber) {
    final fromAi = _aiTarget == slideNumber;
    _aiTarget = null;
    return fromAi;
  }

  void _goToSlide(int number) {
    final index = number - 1;
    if (ref.read(currentSlideIndexProvider) == index) return;
    _aiTarget = number;
    ref.read(currentSlideIndexProvider.notifier).state = index;
  }

  void acceptSuggestion() {
    final number = state.pendingSlide;
    if (number == null) return;
    ref.read(currentSlideIndexProvider.notifier).state = number - 1;
    manualOverride(number);
    state = state.copyWith(clearPending: true);
  }

  void _handleMessage(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      switch (json['type']) {
        case 'transcript':
          final line = TranscriptLine.fromJson(json['line'] as Map<String, dynamic>);
          // A late provisional result must not replace a confirmed one.
          final confirmedAlready = state.transcript.any((l) => l.id == line.id && l.isFinal);
          if (confirmedAlready && !line.isFinal) break;
          if (!_transcripts.isClosed) _transcripts.add(line);
          // Partial results reuse an id and replace the earlier text; an empty
          // one means the recogniser withdrew it.
          final lines = [
            ...state.transcript.where((l) => l.id != line.id),
            if (line.text.isNotEmpty) line,
          ];
          state = state.copyWith(
              transcript: lines.length > 50 ? lines.sublist(lines.length - 50) : lines);
        case 'slide_transition':
          state = state.copyWith(clearPending: true);
          _goToSlide(json['toSlide'] as int);
        case 'suggestion':
          state = state.copyWith(pendingSlide: json['toSlide'] as int);
        case 'error':
          state = state.copyWith(error: json['message'] as String?);
        case 'insight':
          state = state.copyWith(insight: AiInsight.fromJson(json));
        case 'activity':
          final entry = ActivityEntry.fromJson(json);
          state = state.copyWith(activity: [entry, ...state.activity]);
        case 'state':
          state = state.copyWith(listening: _listeningFrom(json['listening'] as String?));
      }
    } catch (_) {
      // Malformed frame from the server — ignore rather than crash the
      // whole session over one bad message.
    }
  }

  static ListeningState _listeningFrom(String? s) => switch (s) {
        'listening' => ListeningState.listening,
        'analyzing' => ListeningState.analyzing,
        'paused' => ListeningState.paused,
        _ => ListeningState.idle,
      };

  void _send(Map<String, dynamic> message) {
    final channel = _channel;
    if (channel == null) return;
    try {
      channel.sink.add(jsonEncode(message));
    } catch (_) {}
  }

  // The listening state is only ever set by the server.
  void start() {
    state = state.copyWith(clearError: true);
    manualOverride(ref.read(currentSlideIndexProvider) + 1);
    _send({'type': 'control', 'action': 'start'});
  }

  void stop() => _send({'type': 'control', 'action': 'stop'});

  void pause() => _send({'type': 'control', 'action': 'pause'});

  void resume() => _send({'type': 'control', 'action': 'resume'});

  void rebuildIndex() => _send({'type': 'control', 'action': 'rebuild_index'});

  /// Show words as they are spoken (true) or only once each sentence ends.
  /// Off uses noticeably less processor time.
  void setCaptionInterim(bool value) => _send({'type': 'captions', 'interim': value});

  void manualOverride(int slideNumber) => _send({'type': 'override', 'slideNumber': slideNumber});

  Future<void> _teardown() async {
    _retry?.cancel();
    await _sub?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _sub = null;
  }
}

final aiSessionProvider = NotifierProvider<AiSessionController, AiSessionState>(
  AiSessionController.new,
);
