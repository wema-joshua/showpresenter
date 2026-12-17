import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/misc_models.dart';
import '../models/presentation_model.dart';
import '../network/api_client.dart';
import '../repositories/church_repository.dart';
import '../repositories/dashboard_repository.dart';
import '../repositories/notifications_repository.dart';
import '../repositories/presentations_repository.dart';
import '../repositories/templates_repository.dart';
import '../repositories/upload_repository.dart';
import 'value_provider.dart';

// ---------------------------------------------------------------------------
// Networking / repositories — everything below this line is the only place
// that needs to change if your backend's transport ever changes.
// ---------------------------------------------------------------------------

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient.instance);

final presentationsRepositoryProvider = Provider(
  (ref) => PresentationsRepository(ref.watch(apiClientProvider)),
);
final templatesRepositoryProvider = Provider(
  (ref) => TemplatesRepository(ref.watch(apiClientProvider)),
);
final dashboardRepositoryProvider = Provider(
  (ref) => DashboardRepository(ref.watch(apiClientProvider)),
);
final notificationsRepositoryProvider = Provider(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider)),
);
final churchRepositoryProvider = Provider(
  (ref) => ChurchRepository(ref.watch(apiClientProvider)),
);
final uploadRepositoryProvider = Provider(
  (ref) => UploadRepository(ref.watch(apiClientProvider)),
);

// ---------------------------------------------------------------------------
// Shell / chrome state — genuine local UI state, not data, so these stay
// as simple providers regardless of what the backend looks like.
// ---------------------------------------------------------------------------

final sidebarCollapsedProvider = valueProvider<bool>(() => false);
final themeModeProvider = valueProvider<bool>(() => false); // true = dark
final searchQueryProvider = valueProvider<String>(() => '');
final searchOpenProvider = valueProvider<bool>(() => false);

// ---------------------------------------------------------------------------
// Presentations — GET /presentations, PATCH /presentations/{id},
// DELETE /presentations/{id}. AsyncNotifier so favorite/delete can update
// the in-memory list optimistically without a full refetch.
// ---------------------------------------------------------------------------

class PresentationsController extends AsyncNotifier<List<PresentationModel>> {
  @override
  Future<List<PresentationModel>> build() =>
      ref.read(presentationsRepositoryProvider).fetchAll();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(presentationsRepositoryProvider).fetchAll(),
    );
  }

  Future<void> toggleFavorite(String id, bool value) async {
    final repo = ref.read(presentationsRepositoryProvider);
    final updated = await repo.setFavorite(id, value);
    state = state.whenData(
      (list) => [for (final p in list) p.id == id ? updated : p],
    );
  }

  Future<void> deletePresentation(String id) async {
    final repo = ref.read(presentationsRepositoryProvider);
    await repo.delete(id);
    state = state.whenData((list) => list.where((p) => p.id != id).toList());
  }

  /// Called once an upload finishes so the new presentation shows up
  /// without waiting for the next full refetch.
  void addLocally(PresentationModel presentation) {
    state = state.whenData((list) => [presentation, ...list]);
  }
}

final presentationsProvider =
    AsyncNotifierProvider<PresentationsController, List<PresentationModel>>(
      PresentationsController.new,
    );

/// GET /presentations/{id} — used by the workspace screen, which always
/// fetches the full presentation (including slides) by id rather than
/// reusing whatever partial data the list view had.
final presentationDetailProvider =
    FutureProvider.family<PresentationModel, String>((ref, id) {
      return ref.watch(presentationsRepositoryProvider).fetchById(id);
    });

// ---------------------------------------------------------------------------
// Dashboard / templates — read-only, so plain FutureProviders are enough.
// ---------------------------------------------------------------------------

final dashboardStatsProvider = FutureProvider<List<StatDatum>>((ref) {
  return ref.watch(dashboardRepositoryProvider).fetchStats();
});

final templatesProvider = FutureProvider<List<TemplateModel>>((ref) {
  return ref.watch(templatesRepositoryProvider).fetchAll();
});

// ---------------------------------------------------------------------------
// Notifications — GET /notifications, PATCH /notifications/read-all.
// ---------------------------------------------------------------------------

class NotificationsController extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() =>
      ref.read(notificationsRepositoryProvider).fetchAll();

  Future<void> markAllRead() async {
    final repo = ref.read(notificationsRepositoryProvider);
    await repo.markAllRead();
    state = state.whenData(
      (list) => [for (final n in list) n.copyWith(isRead: true)],
    );
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsController, List<AppNotification>>(
      NotificationsController.new,
    );

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider).value ?? const [];
  return notifications.where((n) => !n.isRead).length;
});

// ---------------------------------------------------------------------------
// Presentation workspace / viewer UI state — local, per-session, not data.
// ---------------------------------------------------------------------------

final currentSlideIndexProvider = valueProvider<int>(() => 0);
final zoomLevelProvider = valueProvider<double>(() => 1.0);
final presenterModeProvider = valueProvider<bool>(() => false);
final notesVisibleProvider = valueProvider<bool>(() => false);
final annotationsEnabledProvider = valueProvider<bool>(() => false);
final elapsedSecondsProvider = valueProvider<int>(() => 0);
final aiModeEnabledProvider = valueProvider<bool>(() => true);

// ---------------------------------------------------------------------------
// AI Assistant — live state now lives in ai_session_provider.dart
// (aiSessionProvider), driven by a real WebSocket connection instead of
// canned data. Nothing here duplicates it.
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Church mode — GET endpoints under /church/*.
// ---------------------------------------------------------------------------

final currentVerseProvider = FutureProvider((ref) {
  return ref.watch(churchRepositoryProvider).fetchCurrentVerse();
});
final upcomingVersesProvider = FutureProvider((ref) {
  return ref.watch(churchRepositoryProvider).fetchUpcomingVerses();
});
final currentSongProvider = FutureProvider((ref) {
  return ref.watch(churchRepositoryProvider).fetchCurrentSong();
});
final churchQueueProvider = FutureProvider((ref) {
  return ref.watch(churchRepositoryProvider).fetchQueue();
});
final churchMediaProvider = FutureProvider((ref) {
  return ref.watch(churchRepositoryProvider).fetchMedia();
});
