import 'dart:ui' show Color;

enum CaptionPosition { top, middle, bottom }

/// How captions look on the audience screen. Saved with the other settings
/// (`caption*` keys, colours as `#RRGGBB`).
class CaptionStyle {
  static const double minFontSize = 20;
  static const double maxFontSize = 120;
  static const int maxLinesAllowed = 4;

  /// Logical pixels on the audience screen.
  final double fontSize;
  final Color textColor;
  final Color backgroundColor;
  final double backgroundOpacity;
  final CaptionPosition position;
  final int maxLines;

  const CaptionStyle({
    this.fontSize = 40,
    this.textColor = const Color(0xFFFFFFFF),
    this.backgroundColor = const Color(0xFF000000),
    this.backgroundOpacity = 0.75,
    this.position = CaptionPosition.bottom,
    this.maxLines = 2,
  });

  CaptionStyle copyWith({
    double? fontSize,
    Color? textColor,
    Color? backgroundColor,
    double? backgroundOpacity,
    CaptionPosition? position,
    int? maxLines,
  }) =>
      CaptionStyle(
        fontSize: (fontSize ?? this.fontSize).clamp(minFontSize, maxFontSize).toDouble(),
        textColor: textColor ?? this.textColor,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        backgroundOpacity: (backgroundOpacity ?? this.backgroundOpacity).clamp(0.0, 1.0).toDouble(),
        position: position ?? this.position,
        maxLines: (maxLines ?? this.maxLines).clamp(1, maxLinesAllowed).toInt(),
      );

  static String hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static Color? _parse(Object? value) {
    if (value is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) return null;
    return Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }

  /// From the saved settings; anything missing or invalid keeps its default.
  factory CaptionStyle.fromSettings(Map<String, dynamic>? s) {
    const base = CaptionStyle();
    if (s == null) return base;
    return base.copyWith(
      fontSize: (s['captionFontSize'] as num?)?.toDouble(),
      textColor: _parse(s['captionTextColor']),
      backgroundColor: _parse(s['captionBackground']),
      backgroundOpacity: (s['captionOpacity'] as num?)?.toDouble(),
      position: CaptionPosition.values.asNameMap()[s['captionPosition']],
      maxLines: (s['captionLines'] as num?)?.toInt(),
    );
  }

  /// What is sent to the audience window (plain values only).
  Map<String, dynamic> toMessage() => {
        'fontSize': fontSize,
        'textColor': textColor.toARGB32(),
        'backgroundColor': backgroundColor.toARGB32(),
        'backgroundOpacity': backgroundOpacity,
        'position': position.name,
        'maxLines': maxLines,
      };

  factory CaptionStyle.fromMessage(Map<String, dynamic> m) => const CaptionStyle().copyWith(
        fontSize: (m['fontSize'] as num?)?.toDouble(),
        textColor: (m['textColor'] as int?) == null ? null : Color(m['textColor'] as int),
        backgroundColor: (m['backgroundColor'] as int?) == null ? null : Color(m['backgroundColor'] as int),
        backgroundOpacity: (m['backgroundOpacity'] as num?)?.toDouble(),
        position: CaptionPosition.values.asNameMap()[m['position']],
        maxLines: (m['maxLines'] as num?)?.toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is CaptionStyle &&
      other.fontSize == fontSize &&
      other.textColor == textColor &&
      other.backgroundColor == backgroundColor &&
      other.backgroundOpacity == backgroundOpacity &&
      other.position == position &&
      other.maxLines == maxLines;

  @override
  int get hashCode =>
      Object.hash(fontSize, textColor, backgroundColor, backgroundOpacity, position, maxLines);
}

/// Everything the audience screen needs to draw captions. It is independent
/// of the slide being shown.
class CaptionFrame {
  /// Sentences already confirmed by the speech recogniser.
  final String confirmed;

  /// Words of the sentence still being spoken; may change before it is confirmed.
  final String interim;
  final bool visible;
  final CaptionStyle style;

  const CaptionFrame({
    this.confirmed = '',
    this.interim = '',
    this.visible = false,
    this.style = const CaptionStyle(),
  });

  bool get hasText => confirmed.isNotEmpty || interim.isNotEmpty;

  Map<String, dynamic> toMessage() => {
        'confirmed': confirmed,
        'interim': interim,
        'visible': visible,
        'style': style.toMessage(),
      };

  factory CaptionFrame.fromMessage(Map<String, dynamic> m) => CaptionFrame(
        confirmed: m['confirmed'] as String? ?? '',
        interim: m['interim'] as String? ?? '',
        visible: m['visible'] as bool? ?? false,
        style: m['style'] is Map
            ? CaptionStyle.fromMessage(Map<String, dynamic>.from(m['style'] as Map))
            : const CaptionStyle(),
      );

  @override
  bool operator ==(Object other) =>
      other is CaptionFrame &&
      other.confirmed == confirmed &&
      other.interim == interim &&
      other.visible == visible &&
      other.style == style;

  @override
  int get hashCode => Object.hash(confirmed, interim, visible, style);
}
