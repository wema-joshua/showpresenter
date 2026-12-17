import '../models/display_info.dart';

/// Pure display decisions, kept free of plugins so they can be tested.

/// Windows can report a display with no usable area while it is changing.
bool isUsable(DisplayInfo d) =>
    d.bounds.width >= 200 &&
    d.bounds.height >= 200 &&
    d.bounds.left.isFinite &&
    d.bounds.top.isFinite;

/// The external display to present on, or null for the primary screen.
DisplayInfo? chooseExternal(List<DisplayInfo> displays, {String? preferredId}) {
  final external = displays.where((d) => !d.isPrimary && isUsable(d)).toList();
  if (external.isEmpty) return null;
  for (final d in external) {
    if (d.id == preferredId) return d;
  }
  return external.first;
}

enum DisplayAction { none, close, open, move }

/// What to do with the audience window after the display list changed.
/// [current] is the display it is on; null while waiting for one to return.
DisplayAction reconcile(DisplayInfo? current, List<DisplayInfo> displays,
    {String? preferredId}) {
  // An empty list means enumeration failed, not that every screen vanished.
  if (displays.isEmpty) return DisplayAction.none;
  final target = chooseExternal(displays, preferredId: current?.id ?? preferredId);
  if (current == null) {
    return target == null ? DisplayAction.none : DisplayAction.open;
  }
  if (target == null || target.id != current.id) return DisplayAction.close;
  return target.bounds == current.bounds ? DisplayAction.none : DisplayAction.move;
}
