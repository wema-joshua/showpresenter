import '../models/presentation_model.dart';
import '../network/api_client.dart';

enum UploadStage { uploading, analyzing, done, failed }

class UploadStatus {
  final UploadStage stage;
  final double progress; // 0..1
  final PresentationModel? presentation; // set once stage == done
  final String? error;

  const UploadStatus({
    required this.stage,
    required this.progress,
    this.presentation,
    this.error,
  });

  factory UploadStatus.fromJson(Map<String, dynamic> json) => UploadStatus(
        stage: _stageFrom(json['stage'] as String?),
        progress: (json['progress'] as num?)?.toDouble() ?? 0,
        presentation: json['presentation'] != null
            ? PresentationModel.fromJson(json['presentation'] as Map<String, dynamic>)
            : null,
        error: json['error'] as String?,
      );

  static UploadStage _stageFrom(String? s) => switch (s) {
        'analyzing' => UploadStage.analyzing,
        'done' => UploadStage.done,
        'failed' => UploadStage.failed,
        _ => UploadStage.uploading,
      };
}

/// Two-step upload: POST the file to get an `uploadId`, then poll its
/// status until the backend reports `done` (with the resulting
/// [PresentationModel]) or `failed`. See README API contract for exact
/// request/response shapes — this intentionally avoids needing a
/// WebSocket just for upload progress.
class UploadRepository {
  UploadRepository(this._client);
  final ApiClient _client;

  Future<String> startUpload(String filePath) async {
    final json = await _client.uploadFile(
      '/uploads',
      fieldName: 'file',
      filePath: filePath,
    );
    return (json as Map<String, dynamic>)['uploadId'] as String;
  }

  Future<UploadStatus> checkStatus(String uploadId) async {
    final json = await _client.get('/uploads/$uploadId');
    return UploadStatus.fromJson(json as Map<String, dynamic>);
  }
}
