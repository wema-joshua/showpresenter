/// Small formatting helpers used across cards, timers, and file sizes.
extension StringCasingX on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

extension IntFileSizeX on int {
  /// Formats raw bytes into a friendly "12.4 MB" style label.
  String toFileSize() {
    if (this <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB'];
    var size = toDouble();
    var unitIndex = 0;
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    return '${size.toStringAsFixed(size >= 10 || unitIndex == 0 ? 0 : 1)} ${units[unitIndex]}';
  }
}

extension DurationLabelX on Duration {
  /// mm:ss timer label for the presentation clock.
  String toTimerLabel() {
    final m = inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = inHours;
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}

extension RelativeTimeX on DateTime {
  /// "3h ago" / "Yesterday" style relative label for activity feeds.
  String toRelativeLabel() {
    final diff = DateTime.now().difference(this);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '$month/$day/$year';
  }
}
