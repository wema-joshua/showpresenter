import '../models/misc_models.dart';
import '../network/api_client.dart';

/// GET `/dashboard/stats`. See README API contract.
class DashboardRepository {
  DashboardRepository(this._client);
  final ApiClient _client;

  Future<List<StatDatum>> fetchStats() async {
    final json = await _client.get('/dashboard/stats');
    return (json as List).map((e) => StatDatum.fromJson(e as Map<String, dynamic>)).toList();
  }
}
