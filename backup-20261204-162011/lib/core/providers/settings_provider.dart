import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';

/// GET/PATCH `/settings`, GET `/microphones`.
class SettingsController extends AsyncNotifier<Map<String, dynamic>> {
  @override
  Future<Map<String, dynamic>> build() async =>
      await ApiClient.instance.get('/settings') as Map<String, dynamic>;

  Future<void> save(String key, Object value) async {
    final previous = state.value;
    if (previous == null) return;
    state = AsyncData({...previous, key: value});
    try {
      final saved = await ApiClient.instance.patch('/settings', body: {key: value});
      state = AsyncData(saved as Map<String, dynamic>);
    } catch (_) {
      state = AsyncData(previous); // the control snaps back if saving failed
    }
  }
}

final settingsProvider =
    AsyncNotifierProvider<SettingsController, Map<String, dynamic>>(SettingsController.new);

final microphonesProvider = FutureProvider<List<String>>((ref) async {
  final json = await ApiClient.instance.get('/microphones') as List;
  return [for (final m in json) (m as Map)['name'] as String];
});
