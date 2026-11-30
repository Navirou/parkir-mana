import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HistoryController extends GetxController {
  HistoryController({
    StorageService? storage,
    PhotoService? photoService,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.onHistoryMutated,
  })  : _storageOverride = storage,
        _photoOverride = photoService;

  final StorageService? _storageOverride;
  final PhotoService? _photoOverride;
  final Duration debounceDuration;
  final VoidCallback? onHistoryMutated;

  StorageService get _storage => _storageOverride ?? Get.find<StorageService>();
  PhotoService get _photoService =>
      _photoOverride ?? Get.find<PhotoService>();

  final searchController = TextEditingController();

  final sessions = <ParkingSession>[].obs;
  final searchQuery = ''.obs;
  final debouncedQuery = ''.obs;
  final filteredSessions = <ParkingSession>[].obs;

  Worker? _searchDebounceWorker;

  @override
  void onInit() {
    super.onInit();
    _searchDebounceWorker = debounce<String>(
      searchQuery,
      _onDebouncedSearch,
      time: debounceDuration,
    );
    loadHistory();
  }

  @override
  void onClose() {
    _searchDebounceWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void loadHistory() {
    final stored = _storage.getHistory();
    sessions.assignAll(stored);
    _applyFilter(debouncedQuery.value);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    debouncedQuery.value = '';
    _applyFilter('');
  }

  void _onDebouncedSearch(String rawQuery) {
    debouncedQuery.value = rawQuery;
    _applyFilter(rawQuery);
  }

  void _applyFilter(String rawQuery) {
    final keyword = rawQuery.trim().toLowerCase();
    if (keyword.isEmpty) {
      filteredSessions.assignAll(sessions);
      return;
    }

    final matches = sessions.where((session) {
      final note = (session.note ?? '').toLowerCase();
      final address = (session.address ?? '').toLowerCase();
      final vehicle = session.vehicleType.toLowerCase();
      final coords = AppFormatters.formatCoordinates(
        session.latitude,
        session.longitude,
      ).toLowerCase();

      return note.contains(keyword) ||
          address.contains(keyword) ||
          vehicle.contains(keyword) ||
          coords.contains(keyword);
    }).toList();

    filteredSessions.assignAll(matches);
  }

  int resolveEstimatedFee(ParkingSession session) {
    if (session.estimatedFee != null) {
      return session.estimatedFee!;
    }
    final settings = _storage.getSettings();
    return AppFormatters.calculateParkingFee(
      elapsed: session.elapsed,
      vehicleType: session.vehicleType,
      settings: settings,
    );
  }

  AppSettings get currentSettings => _storage.getSettings();

  Future<int?> getPhotoSizeBytes(String? path) {
    return _photoService.getPhotoSizeBytes(path);
  }

  Future<void> deleteSession(
    ParkingSession session, {
    bool showFeedback = true,
  }) async {
    await _photoService.deletePhoto(session.photoPath);

    final updated = sessions.where((item) => item.id != session.id).toList();
    await _storage.saveHistory(updated);
    sessions.assignAll(updated);
    _applyFilter(debouncedQuery.value);
    onHistoryMutated?.call();

    if (showFeedback && Get.context != null) {
      Get.snackbar(
        'Riwayat dihapus',
        session.hasPhoto
            ? 'Data sesi parkir dan file fotonya sudah dihapus.'
            : 'Data sesi parkir sudah dihapus.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    }
  }

  Future<void> openDetail(ParkingSession session) async {
    final deleted = await Get.toNamed(
      AppRoutes.historyDetail,
      arguments: session,
    );
    if (deleted == true) {
      loadHistory();
    }
  }

  void openPhotoViewer(ParkingSession session) {
    if (!session.hasPhoto) return;
    Get.toNamed(
      AppRoutes.photo,
      arguments: {
        'photoPath': session.photoPath,
        'note': session.note,
        'subtitle':
            'Disimpan ${AppFormatters.formatDateTime(session.startAt)}',
        'heroTag': 'history-photo-${session.id}',
      },
    );
  }
}
