import 'package:flutter/material.dart';
import 'slide_model.dart';

enum CloudStatus { synced, syncing, offline, error }

extension CloudStatusX on CloudStatus {
  static CloudStatus fromString(String? s) => switch (s) {
        'synced' => CloudStatus.synced,
        'syncing' => CloudStatus.syncing,
        'error' => CloudStatus.error,
        _ => CloudStatus.offline,
      };
  String get value => name;
}

enum SourceFormat { pptx, pdf, googleSlides, canva, keynote, odp }

extension SourceFormatX on SourceFormat {
  String get label => switch (this) {
        SourceFormat.pptx => 'PPTX',
        SourceFormat.pdf => 'PDF',
        SourceFormat.googleSlides => 'Google Slides',
        SourceFormat.canva => 'Canva',
        SourceFormat.keynote => 'Keynote',
        SourceFormat.odp => 'ODP',
      };

  String get value => name;

  static SourceFormat fromString(String? s) => switch (s) {
        'pdf' => SourceFormat.pdf,
        'googleSlides' => SourceFormat.googleSlides,
        'canva' => SourceFormat.canva,
        'keynote' => SourceFormat.keynote,
        'odp' => SourceFormat.odp,
        _ => SourceFormat.pptx,
      };
}

class PresentationModel {
  final String id;
  final String title;
  final String? description;
  final Color coverColor;
  final SourceFormat format;
  final int slideCount;
  final int fileSizeBytes;
  final DateTime lastModified;
  final DateTime lastOpened;
  final List<String> tags;
  final bool isFavorite;
  final CloudStatus cloudStatus;
  final List<SlideModel> slides;

  const PresentationModel({
    required this.id,
    required this.title,
    this.description,
    required this.coverColor,
    required this.format,
    required this.slideCount,
    required this.fileSizeBytes,
    required this.lastModified,
    required this.lastOpened,
    this.tags = const [],
    this.isFavorite = false,
    this.cloudStatus = CloudStatus.synced,
    this.slides = const [],
  });

  factory PresentationModel.fromJson(Map<String, dynamic> json) => PresentationModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        coverColor: Color(json['coverColor'] as int? ?? 0xFF2563EB),
        format: SourceFormatX.fromString(json['format'] as String?),
        slideCount: json['slideCount'] as int? ?? (json['slides'] as List?)?.length ?? 0,
        fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
        lastModified: DateTime.tryParse(json['lastModified'] as String? ?? '') ?? DateTime.now(),
        lastOpened: DateTime.tryParse(json['lastOpened'] as String? ?? '') ?? DateTime.now(),
        tags: (json['tags'] as List?)?.map((e) => e as String).toList() ?? const [],
        isFavorite: json['isFavorite'] as bool? ?? false,
        cloudStatus: CloudStatusX.fromString(json['cloudStatus'] as String?),
        slides: (json['slides'] as List?)
                ?.map((e) => SlideModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'coverColor': coverColor.value,
        'format': format.value,
        'slideCount': slideCount,
        'fileSizeBytes': fileSizeBytes,
        'lastModified': lastModified.toIso8601String(),
        'lastOpened': lastOpened.toIso8601String(),
        'tags': tags,
        'isFavorite': isFavorite,
        'cloudStatus': cloudStatus.value,
        'slides': slides.map((s) => s.toJson()).toList(),
      };

  PresentationModel copyWith({bool? isFavorite, List<SlideModel>? slides}) => PresentationModel(
        id: id,
        title: title,
        description: description,
        coverColor: coverColor,
        format: format,
        slideCount: slideCount,
        fileSizeBytes: fileSizeBytes,
        lastModified: lastModified,
        lastOpened: lastOpened,
        tags: tags,
        isFavorite: isFavorite ?? this.isFavorite,
        cloudStatus: cloudStatus,
        slides: slides ?? this.slides,
      );
}
