import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/ai_models.dart';
import '../network/api_config.dart';

/// Everything the AI panel needs to render, kept in one place so the UI
/// can watch a single provider instead of juggling five.
class AiSessionState {
  final ListeningState listening;
  final bool connected;
  final List<TranscriptLine> transcript;
  final AiInsight? insight;
  final List<ActivityEntry> activity;
  final String? error;

  const AiSessionState({
    this.listening = ListeningState.idle,
    this.connected = false,
    this.transcript = const [],
    this.insight,
    this.activity = const [],
    this.error,
  });

  AiSessionState copyWith({
    ListeningState? listening,
    bool? connected,
    List<TranscriptLine>? transcript,
    AiInsight? insight,
    List<ActivityEntry>? activity,
    String? error,
  }) =>
      AiSessionState(
        listening: listening ?? this.listening,
        connected: connected ?? this.connected,
        transcript: transcript ?? this.transcript,
        insight: insight ?? this.insight,
        activity: activity ?? this.activity,
        error: error,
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

  @override
  AiSessionState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _channel?.sink.close();
    });
    return const AiSessionState();
  }

  Future<void> connect(String presentationId) async {
    if (_presentationId == presentationId && state.connected) return;
    await _teardown();
    _presentationId = presentationId;

    try {
      final uri = Uri.parse('${ApiConfig.wsBaseUrl}/ai/session/$presentationId');
      final channel = WebSocketChannel.connect(uri);
      _channel = channel;
      state = state.copyWith(connected: true, error: null);

      _sub = channel.stream.listen(
        _handleMessage,
        onError: (e) => state = state.copyWith(connected: false, error: 'Connection lost: $e'),
        onDone: () => state = state.copyWith(connected: false, listening: ListeningState.idle),
      );
    } catch (e) {
      state = state.copyWith(connected: false, error: 'Could not connect: $e');
    }
  }

  void _handleMessage(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      switch (json['type']) {
        case 'transcript':
          final line = TranscriptLine.fromJson(json['line'] as Map<String, dynamic>);
          state = state.copyWith(transcript: [...state.transcript, line]);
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

  void start() {
    _send({'type': 'control', 'action': 'start'});
    state = state.copyWith(listening: ListeningState.listening);
  }

  void stop() {
    _send({'type': 'control', 'action': 'stop'});
    state = state.copyWith(listening: ListeningState.idle);
  }

  void pause() {
    _send({'type': 'control', 'action': 'pause'});
    state = state.copyWith(listening: ListeningState.paused);
  }

  void resume() {
    _send({'type': 'control', 'action': 'resume'});
    state = state.copyWith(listening: ListeningState.listening);
  }

  void rebuildIndex() => _send({'type': 'control', 'action': 'rebuild_index'});

  void manualOverride(int slideNumber) => _send({'type': 'override', 'slideNumber': slideNumber});

  Future<void> _teardown() async {
    await _sub?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _sub = null;
  }
}

final aiSessionProvider = NotifierProvider<AiSessionController, AiSessionState>(
  AiSessionController.new,
);
