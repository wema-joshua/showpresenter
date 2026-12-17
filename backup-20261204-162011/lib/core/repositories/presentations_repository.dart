import '../models/presentation_model.dart';
import '../network/api_client.dart';

/// GET/PATCH/DELETE against `/presentations`. See the "API contract"
/// section of the README for the exact JSON shapes expected.
class PresentationsRepository {
  PresentationsRepository(this._client);
  final ApiClient _client;

  Future<List<PresentationModel>> fetchAll() async {
    final json = await _client.get('/presentations');
    return (json as List).map((e) => PresentationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PresentationModel> fetchById(String id) async {
    final json = await _client.get('/presentations/$id');
    return PresentationModel.fromJson(json as Map<String, dynamic>);
  }

  Future<PresentationModel> setFavorite(String id, bool isFavorite) async {
    final json = await _client.patch('/presentations/$id', body: {'isFavorite': isFavorite});
    return PresentationModel.fromJson(json as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _client.delete('/presentations/$id');
}
