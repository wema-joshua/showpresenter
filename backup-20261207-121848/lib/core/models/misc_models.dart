import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum NotificationKind { info, success, warning, ai }

extension NotificationKindX on NotificationKind {
  static NotificationKind fromString(String? s) => switch (s) {
        'success' => NotificationKind.success,
        'warning' => NotificationKind.warning,
        'ai' => NotificationKind.ai,
        _ => NotificationKind.info,
      };
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationKind kind;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.kind = NotificationKind.info,
    this.isRead = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
        kind: NotificationKindX.fromString(json['kind'] as String?),
        isRead: json['isRead'] as bool? ?? false,
      );

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        message: message,
        timestamp: timestamp,
        kind: kind,
        isRead: isRead ?? this.isRead,
      );
}

class TemplateModel {
  final String id;
  final String name;
  final String category; // "Business", "Church", "Education", "Pitch"
  final Color accentColor;
  final int slideCount;
  final bool isPremium;

  const TemplateModel({
    required this.id,
    required this.name,
    required this.category,
    required this.accentColor,
    required this.slideCount,
    this.isPremium = false,
  });

  factory TemplateModel.fromJson(Map<String, dynamic> json) => TemplateModel(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        category: json['category'] as String? ?? '',
        accentColor: Color(json['accentColor'] as int? ?? 0xFF2563EB),
        slideCount: json['slideCount'] as int? ?? 0,
        isPremium: json['isPremium'] as bool? ?? false,
      );
}

/// Maps the short icon keys the backend sends (see README API contract)
/// to real icons, so the server never has to know about Flutter's
/// IconData type — it just sends a string like `"clock"`.
IconData statIconFromKey(String? key) => switch (key) {
      'presentation' => LucideIcons.presentation,
      'clock' => LucideIcons.clock,
      'sparkles' => LucideIcons.sparkles,
      'upload' => LucideIcons.upload,
      'cloud' => LucideIcons.cloud,
      'target' => LucideIcons.target,
      'users' => LucideIcons.users,
      'trendingUp' => LucideIcons.trendingUp,
      _ => LucideIcons.barChart3,
    };

/// A single dashboard statistic card's data.
class StatDatum {
  final String label;
  final String value;
  final String? delta;
  final bool deltaPositive;
  final IconData icon;
  final Color color;

  const StatDatum({
    required this.label,
    required this.value,
    this.delta,
    this.deltaPositive = true,
    required this.icon,
    required this.color,
  });

  factory StatDatum.fromJson(Map<String, dynamic> json) => StatDatum(
        label: json['label'] as String? ?? '',
        value: json['value'] as String? ?? '',
        delta: json['delta'] as String?,
        deltaPositive: json['deltaPositive'] as bool? ?? true,
        icon: statIconFromKey(json['icon'] as String?),
        color: Color(json['color'] as int? ?? 0xFF2563EB),
      );
}
