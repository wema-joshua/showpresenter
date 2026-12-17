import '../models/church_model.dart';
import '../network/api_client.dart';

/// GET endpoints under `/church/*`. See README API contract.
class ChurchRepository {
  ChurchRepository(this._client);
  final ApiClient _client;

  Future<BibleVerse?> fetchCurrentVerse() async {
    final json = await _client.get('/church/verse/current');
    return json == null ? null : BibleVerse.fromJson(json as Map<String, dynamic>);
  }

  Future<List<BibleVerse>> fetchUpcomingVerses() async {
    final json = await _client.get('/church/verse/upcoming');
    return (json as List).map((e) => BibleVerse.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SongItem?> fetchCurrentSong() async {
    final json = await _client.get('/church/song/current');
    return json == null ? null : SongItem.fromJson(json as Map<String, dynamic>);
  }

  Future<List<QueueItem>> fetchQueue() async {
    final json = await _client.get('/church/queue');
    return (json as List).map((e) => QueueItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<MediaItem>> fetchMedia() async {
    final json = await _client.get('/church/media');
    return (json as List).map((e) => MediaItem.fromJson(e as Map<String, dynamic>)).toList();
  }
}
