import '../models/misc_models.dart';
import '../network/api_client.dart';

/// GET `/templates`. See README API contract.
class TemplatesRepository {
  TemplatesRepository(this._client);
  final ApiClient _client;

  Future<List<TemplateModel>> fetchAll() async {
    final json = await _client.get('/templates');
    return (json as List).map((e) => TemplateModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
