import '../models/misc_models.dart';
import '../network/api_client.dart';

/// GET `/notifications`, PATCH `/notifications/read-all`.
class NotificationsRepository {
  NotificationsRepository(this._client);
  final ApiClient _client;

  Future<List<AppNotification>> fetchAll() async {
    final json = await _client.get('/notifications');
    return (json as List).map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> markAllRead() => _client.patch('/notifications/read-all');
}
