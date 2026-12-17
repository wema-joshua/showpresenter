import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/display_info.dart';
import '../services/display_logic.dart';
import '../services/display_service.dart';

/// Polls connected displays so plugging in a projector updates the menu.
final availableDisplaysProvider = StreamProvider<List<DisplayInfo>>((ref) async* {
  while (true) {
    yield await DisplayService.listDisplays();
    await Future.delayed(const Duration(seconds: 3));
  }
});

final externalDisplaysProvider = Provider<List<DisplayInfo>>((ref) {
  final displays = ref.watch(availableDisplaysProvider).value ?? const [];
  return displays.where((d) => !d.isPrimary && isUsable(d)).toList();
});
