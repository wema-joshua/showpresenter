import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/presentation_model.dart';
import '../repositories/upload_repository.dart';
import 'app_providers.dart';

class UploadUiState {
  final UploadStage? stage; // null = nothing picked yet
  final double progress;
  final String? fileName;
  final String? error;
  final PresentationModel? result;

  const UploadUiState({
    this.stage,
    this.progress = 0,
    this.fileName,
    this.error,
    this.result,
  });
}

/// Drives the real upload flow: native file picker → multipart upload →
/// poll `/uploads/{id}` until the backend reports `done`/`failed`. See
/// the README API contract for the exact endpoints this expects.
class UploadController extends Notifier<UploadUiState> {
  Timer? _pollTimer;

  @override
  UploadUiState build() {
    ref.onDispose(() => _pollTimer?.cancel());
    return const UploadUiState();
  }

  Future<void> pickAndUpload() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pptx', 'ppt', 'pdf', 'key', 'odp'],
    );
    final picked = result.isEmpty ? null : result.single;
    if (picked == null || picked.path == null) return;

    state = UploadUiState(stage: UploadStage.uploading, progress: 0, fileName: picked.name);

    try {
      final repo = ref.read(uploadRepositoryProvider);
      final uploadId = await repo.startUpload(picked.path!);
      _poll(uploadId);
    } catch (e) {
      state = UploadUiState(fileName: picked.name, error: '$e');
    }
  }

  void _poll(String uploadId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      try {
        final repo = ref.read(uploadRepositoryProvider);
        final status = await repo.checkStatus(uploadId);
        state = UploadUiState(
          stage: status.stage,
          progress: status.progress,
          fileName: state.fileName,
          result: status.presentation,
          error: status.error,
        );
        if (status.stage == UploadStage.done || status.stage == UploadStage.failed) {
          timer.cancel();
          if (status.stage == UploadStage.done && status.presentation != null) {
            ref.read(presentationsProvider.notifier).addLocally(status.presentation!);
          }
        }
      } catch (e) {
        timer.cancel();
        state = UploadUiState(stage: UploadStage.failed, fileName: state.fileName, error: '$e');
      }
    });
  }

  void reset() {
    _pollTimer?.cancel();
    state = const UploadUiState();
  }
}

final uploadControllerProvider = NotifierProvider<UploadController, UploadUiState>(
  UploadController.new,
);
