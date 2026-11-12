class BibleVerse {
  final String reference; // e.g. "John 3:16"
  final String text;
  final String translation; // e.g. "NIV"

  const BibleVerse({
    required this.reference,
    required this.text,
    required this.translation,
  });

  factory BibleVerse.fromJson(Map<String, dynamic> json) => BibleVerse(
        reference: json['reference'] as String? ?? '',
        text: json['text'] as String? ?? '',
        translation: json['translation'] as String? ?? '',
      );
}

class SongItem {
  final String id;
  final String title;
  final String artist;
  final List<String> lyricsPreview;
  final String key; // musical key, e.g. "G Major"

  const SongItem({
    required this.id,
    required this.title,
    required this.artist,
    required this.lyricsPreview,
    required this.key,
  });

  factory SongItem.fromJson(Map<String, dynamic> json) => SongItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? '',
        lyricsPreview:
            (json['lyricsPreview'] as List?)?.map((e) => e as String).toList() ?? const [],
        key: json['key'] as String? ?? '',
      );
}

enum QueueItemType { song, verse, presentation, announcement }

extension QueueItemTypeX on QueueItemType {
  static QueueItemType fromString(String? s) => switch (s) {
        'verse' => QueueItemType.verse,
        'presentation' => QueueItemType.presentation,
        'announcement' => QueueItemType.announcement,
        _ => QueueItemType.song,
      };
}

class QueueItem {
  final String id;
  final QueueItemType type;
  final String title;
  final String subtitle;
  final bool isActive;

  const QueueItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.isActive = false,
  });

  factory QueueItem.fromJson(Map<String, dynamic> json) => QueueItem(
        id: json['id'] as String,
        type: QueueItemTypeX.fromString(json['type'] as String?),
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? false,
      );
}

class MediaItem {
  final String id;
  final String title;
  final String kind; // "Image", "Video", "Background Loop"
  final int fileSizeBytes;

  const MediaItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.fileSizeBytes,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json) => MediaItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        kind: json['kind'] as String? ?? 'Image',
        fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
      );
}
