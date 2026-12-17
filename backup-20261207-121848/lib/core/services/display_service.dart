import 'dart:ui';
import 'package:screen_retriever/screen_retriever.dart';
import '../models/display_info.dart';

/// Wraps `screen_retriever` so the rest of the app only ever deals with
/// [DisplayInfo]. Real display detection — not mocked — but defensive:
/// if the plugin isn't wired up on a given platform/build, this returns
/// an empty list instead of throwing, so the workspace still renders.
class DisplayService {
  DisplayService._();

  static Future<List<DisplayInfo>> listDisplays() async {
    try {
      final displays = await screenRetriever.getAllDisplays();
      final primary = await screenRetriever.getPrimaryDisplay();

      return [
        for (final d in displays)
          DisplayInfo(
            id: d.id,
            label: _labelFor(d, d.id == primary.id),
            bounds: Rect.fromLTWH(
              d.visiblePosition?.dx ?? 0,
              d.visiblePosition?.dy ?? 0,
              d.size.width,
              d.size.height,
            ),
            isPrimary: d.id == primary.id,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  static String _labelFor(Display d, bool isPrimary) {
    final name = (d.name != null && d.name!.isNotEmpty) ? d.name! : 'Display';
    final size = '${d.size.width.round()}×${d.size.height.round()}';
    return isPrimary ? '$name (Primary) · $size' : '$name · $size';
  }
}
