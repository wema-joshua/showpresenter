import 'package:flutter/material.dart';

/// A single slide within a presentation. `accentColor` is used to tint
/// the thumbnail/canvas until real slide thumbnail images are wired up
/// (see [thumbnailUrl]).
class SlideModel {
  final String id;
  final int number;
  final String title;
  final String? subtitle;
  final List<String> keywords;
  final Color accentColor;
  final String layout; // e.g. "title", "bullets", "image", "quote", "chart"
  final String? thumbnailUrl;
  final String? notes;

  const SlideModel({
    required this.id,
    required this.number,
    required this.title,
    this.subtitle,
    this.keywords = const [],
    required this.accentColor,
    this.layout = 'bullets',
    this.thumbnailUrl,
    this.notes,
  });

  factory SlideModel.fromJson(Map<String, dynamic> json) => SlideModel(
        id: json['id'] as String,
        number: json['number'] as int,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String?,
        keywords: (json['keywords'] as List?)?.map((e) => e as String).toList() ?? const [],
        accentColor: Color(json['accentColor'] as int? ?? 0xFF2563EB),
        layout: json['layout'] as String? ?? 'bullets',
        thumbnailUrl: json['thumbnailUrl'] as String?,
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'title': title,
        'subtitle': subtitle,
        'keywords': keywords,
        'accentColor': accentColor.value,
        'layout': layout,
        'thumbnailUrl': thumbnailUrl,
        'notes': notes,
      };
}
