/// A single line of the live transcript feed, sent by the backend over
/// the AI session WebSocket as speech is recognized.
class TranscriptLine {
  final String id;
  final String speaker;
  final String text;
  final DateTime timestamp;
  final bool isFinal;

  /// The backend's running number for results, used to ignore stale ones. 0 if unknown.
  final int seq;

  /// The text tidied for captions (capital letter, full stop); empty if the
  /// backend sent none, in which case [text] is used.
  final String caption;

  const TranscriptLine({
    required this.id,
    this.speaker = 'Presenter',
    required this.text,
    required this.timestamp,
    this.isFinal = true,
    this.seq = 0,
    this.caption = '',
  });

  String get captionText => caption.isNotEmpty ? caption : text;

  factory TranscriptLine.fromJson(Map<String, dynamic> json) => TranscriptLine(
        id: json['id'] as String,
        speaker: json['speaker'] as String? ?? 'Presenter',
        text: json['text'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
        isFinal: json['isFinal'] as bool? ?? true,
        seq: (json['seq'] as num?)?.toInt() ?? 0,
        caption: json['caption'] as String? ?? '',
      );
}

enum ListeningState { idle, listening, paused, analyzing }

/// The AI's current read on the presentation, pushed by the backend over
/// the AI session WebSocket whenever its slide match changes.
class AiInsight {
  final String detectedTopic;
  final int matchedSlideNumber;
  final String matchedSlideTitle;
  final double confidence;
  final List<String> matchedKeywords;
  final int? suggestedNextSlideNumber;
  final String? suggestedNextSlideTitle;
  final String suggestedNextReason;

  const AiInsight({
    required this.detectedTopic,
    required this.matchedSlideNumber,
    required this.matchedSlideTitle,
    required this.confidence,
    this.matchedKeywords = const [],
    this.suggestedNextSlideNumber,
    this.suggestedNextSlideTitle,
    this.suggestedNextReason = '',
  });

  factory AiInsight.fromJson(Map<String, dynamic> json) => AiInsight(
        detectedTopic: json['detectedTopic'] as String? ?? '',
        matchedSlideNumber: json['matchedSlideNumber'] as int? ?? 0,
        matchedSlideTitle: json['matchedSlideTitle'] as String? ?? '',
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
        matchedKeywords:
            (json['matchedKeywords'] as List?)?.map((e) => e as String).toList() ?? const [],
        suggestedNextSlideNumber: json['suggestedNextSlideNumber'] as int?,
        suggestedNextSlideTitle: json['suggestedNextSlideTitle'] as String?,
        suggestedNextReason: json['suggestedNextReason'] as String? ?? '',
      );
}

class ActivityEntry {
  final String id;
  final String label;
  final String detail;
  final DateTime timestamp;
  final ActivityType type;

  const ActivityEntry({
    required this.id,
    required this.label,
    required this.detail,
    required this.timestamp,
    required this.type,
  });

  factory ActivityEntry.fromJson(Map<String, dynamic> json) => ActivityEntry(
        id: json['id'] as String,
        label: json['label'] as String? ?? '',
        detail: json['detail'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
        type: ActivityTypeX.fromString(json['type'] as String?),
      );
}

enum ActivityType { slideSwitch, aiMatch, upload, cloudSync, session, override }

extension ActivityTypeX on ActivityType {
  static ActivityType fromString(String? s) => switch (s) {
        'slideSwitch' => ActivityType.slideSwitch,
        'upload' => ActivityType.upload,
        'cloudSync' => ActivityType.cloudSync,
        'session' => ActivityType.session,
        'override' => ActivityType.override,
        _ => ActivityType.aiMatch,
      };
}
