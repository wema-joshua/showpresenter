import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/display_info.dart';
import '../services/display_service.dart';
import 'value_provider.dart';

/// Polls connected displays every few seconds so plugging in a projector
/// updates the "Present on Display" control without needing an app
/// restart. `screen_retriever` doesn't guarantee a hot-plug event on
/// every platform, so polling is the simplest thing that works everywhere.
final availableDisplaysProvider = StreamProvider<List<DisplayInfo>>((ref) async* {
  while (true) {
    yield await DisplayService.listDisplays();
    await Future.delayed(const Duration(seconds: 3));
  }
});

/// Displays other than the one Show itself is running on — these are the
/// only sensible projector targets.
final externalDisplaysProvider = Provider<List<DisplayInfo>>((ref) {
  final displays = ref.watch(availableDisplaysProvider).value ?? const [];
  return displays.where((d) => !d.isPrimary).toList();
});

/// Non-null once a projector window is open; holds its multi_window id
/// so slide changes and blackout toggles know where to send updates.
final projectorWindowIdProvider = valueProvider<int?>(() => null);
final projectorBlackoutProvider = valueProvider<bool>(() => false);
