import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/utils/app_feedback.dart';
import 'package:parkir_mana/utils/formatters.dart';

enum HistoryPeriod { daily, weekly, monthly }

class HistoryGroup {
  const HistoryGroup({
    required this.key,
    required this.title,
    this.subtitle,
    required this.sortDate,
    required this.sessions,
    required this.totalFee,
  });

  final String key;
  final String title;
  final String? subtitle;
  final DateTime sortDate;
  final List<ParkingSession> sessions;
  final int totalFee;
}

class HistoryController extends GetxController {
  HistoryController({
    StorageService? storage,
    PhotoService? photoService,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.onHistoryMutated,
    DateTime Function()? nowProvider,
  })  : _storageOverride = storage,
        _photoOverride = photoService,
        _nowProvider = nowProvider ?? DateTime.now;

  final StorageService? _storageOverride;
  final PhotoService? _photoOverride;
  final Duration debounceDuration;
  final VoidCallback? onHistoryMutated;
  final DateTime Function() _nowProvider;

  StorageService get _storage => _storageOverride ?? Get.find<StorageService>();
  PhotoService get _photoService =>
      _photoOverride ?? Get.find<PhotoService>();

  final searchController = TextEditingController();

  final sessions = <ParkingSession>[].obs;
  final searchQuery = ''.obs;
  final debouncedQuery = ''.obs;
  final filteredSessions = <ParkingSession>[].obs;
  final selectedPeriod = HistoryPeriod.daily.obs;
  final groupedSessions = <HistoryGroup>[].obs;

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

  void setPeriod(HistoryPeriod period) {
    if (selectedPeriod.value == period) return;
    selectedPeriod.value = period;
    _rebuildGroups();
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
    } else {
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
    _rebuildGroups();
  }

  static bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _startOfWeek(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));

  static DateTime _startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

  void _rebuildGroups() {
    if (filteredSessions.isEmpty) {
      groupedSessions.clear();
      return;
    }

    final now = _nowProvider();
    final today = _startOfDay(now);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final thisWeekStart = _startOfWeek(now);
    final lastWeekStart = DateTime(
      thisWeekStart.year,
      thisWeekStart.month,
      thisWeekStart.day - 7,
    );
    final thisMonthStart = _startOfMonth(now);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);

    final period = selectedPeriod.value;
    final buckets = <String, List<ParkingSession>>{};
    final bucketDates = <String, DateTime>{};

    final sortedItems = List<ParkingSession>.from(filteredSessions)
      ..sort((a, b) => b.startAt.compareTo(a.startAt));

    for (final session in sortedItems) {
      final dt = session.startAt;
      final DateTime bucketDate;
      final String key;

      switch (period) {
        case HistoryPeriod.daily:
          bucketDate = _startOfDay(dt);
          key =
              'd-${bucketDate.year}-${bucketDate.month.toString().padLeft(2, '0')}-${bucketDate.day.toString().padLeft(2, '0')}';
        case HistoryPeriod.weekly:
          bucketDate = _startOfWeek(dt);
          key =
              'w-${bucketDate.year}-${bucketDate.month.toString().padLeft(2, '0')}-${bucketDate.day.toString().padLeft(2, '0')}';
        case HistoryPeriod.monthly:
          bucketDate = _startOfMonth(dt);
          key =
              'm-${bucketDate.year}-${bucketDate.month.toString().padLeft(2, '0')}';
      }

      bucketDates.putIfAbsent(key, () => bucketDate);
      buckets.putIfAbsent(key, () => <ParkingSession>[]).add(session);
    }

    final groups = <HistoryGroup>[];
    for (final entry in buckets.entries) {
      final date = bucketDates[entry.key]!;
      final list = entry.value;
      final totalFee = list.fold<int>(
        0,
        (sum, s) => sum + resolveEstimatedFee(s),
      );

      final String title;
      final String? subtitle;

      switch (period) {
        case HistoryPeriod.daily:
          if (_isSameDate(date, today)) {
            title = 'Hari ini';
            subtitle = AppFormatters.formatDayDate(date);
          } else if (_isSameDate(date, yesterday)) {
            title = 'Kemarin';
            subtitle = AppFormatters.formatDayDate(date);
          } else {
            title = AppFormatters.formatDayDate(date);
            subtitle = null;
          }
        case HistoryPeriod.weekly:
          final weekEnd = DateTime(date.year, date.month, date.day + 6);
          final range = AppFormatters.formatWeekRange(date, weekEnd);
          if (_isSameDate(date, thisWeekStart)) {
            title = 'Minggu ini';
            subtitle = range;
          } else if (_isSameDate(date, lastWeekStart)) {
            title = 'Minggu lalu';
            subtitle = range;
          } else {
            title = range;
            subtitle = null;
          }
        case HistoryPeriod.monthly:
          title = AppFormatters.formatMonthYear(date);
          if (_isSameDate(date, thisMonthStart)) {
            subtitle = 'Bulan ini';
          } else if (_isSameDate(date, lastMonthStart)) {
            subtitle = 'Bulan lalu';
          } else {
            subtitle = null;
          }
      }

      groups.add(
        HistoryGroup(
          key: entry.key,
          title: title,
          subtitle: subtitle,
          sortDate: date,
          sessions: list,
          totalFee: totalFee,
        ),
      );
    }

    groups.sort((a, b) => b.sortDate.compareTo(a.sortDate));
    groupedSessions.assignAll(groups);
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
      pricingMode: session.pricingMode,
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

    if (showFeedback) {
      AppFeedback.show(
        title: 'Riwayat dihapus',
        message: session.hasPhoto
            ? 'Data sesi parkir dan file fotonya sudah dihapus.'
            : 'Data sesi parkir sudah dihapus.',
        tone: AppFeedbackTone.info,
      );
    }
  }

  void openHomeForNewParking() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changeTab(0);
    } else {
      Get.offAllNamed(AppRoutes.home);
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
