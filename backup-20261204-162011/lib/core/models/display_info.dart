import 'dart:ui';

/// A physical display detected on this machine. Used to populate the
/// "Present on Display" control and to position the projector window
/// exactly over the chosen monitor.
class DisplayInfo {
  final String id;
  final String label;
  final Rect bounds;
  final bool isPrimary;

  const DisplayInfo({
    required this.id,
    required this.label,
    required this.bounds,
    required this.isPrimary,
  });
}
