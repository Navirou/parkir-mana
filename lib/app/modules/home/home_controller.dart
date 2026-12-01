import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/data/models/weather_info.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/geocoding_api_service.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/data/services/weather_api_service.dart';
import 'package:parkir_mana/app/modules/history/history_controller.dart';
import 'package:parkir_mana/app/modules/profile/profile_controller.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/app/widgets/mini_live_parking_card.dart';
import 'package:parkir_mana/utils/app_feedback.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HomeController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final AuthService _auth = Get.find<AuthService>();
  final PhotoService _photoService = Get.find<PhotoService>();
  final NotificationService _notificationService =
      Get.find<NotificationService>();
  final GeocodingApiService _geocodingApi = Get.find<GeocodingApiService>();
  final WeatherApiService _weatherApi = Get.find<WeatherApiService>();
  final LocationService _locationService = Get.find<LocationService>();

  Rxn<UserAccount> get currentUser => _auth.currentUser;

  final currentTabIndex = 0.obs;
  final activeParking = Rxn<ParkingSession>();
  final history = <ParkingSession>[].obs;
  final settings = const AppSettings().obs;
  final weather = Rxn<WeatherInfo>();
  final isLoadingMetadata = false.obs;
  final isFetchingLocation = false.obs;
  final nowTick = DateTime.now().obs;

  // Empty-home mini live map & surrounding weather preview state
  final previewPosition = Rxn<LatLng>();
  final previewAddress = RxnString();
  final previewWeather = Rxn<WeatherInfo>();
  final previewLocationStatus = Rxn<LocationReadinessStatus>();
  final isLoadingPreviewLocation = false.obs;
  final previewMapController = MapController();

  DateTime? _previewFetchedAt;
  Timer? _ticker;
  Worker? _activeParkingWorker;

  @override
  void onInit() {
    super.onInit();
    _activeParkingWorker = ever<ParkingSession?>(activeParking, _syncTicker);
    loadLocalData();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    _activeParkingWorker?.dispose();
    previewMapController.dispose();
    super.onClose();
  }

  String get greetingSalutation {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat pagi';
    if (hour >= 11 && hour < 15) return 'Selamat siang';
    if (hour >= 15 && hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String get greetingDateLabel => AppFormatters.formatDayDate(DateTime.now());

  String get greetingHeadline {
    final user = currentUser.value;
    if (user != null && !user.isGuest) {
      return user.firstName;
    }
    return 'Siap parkir?';
  }

  String get greetingTitle {
    final user = currentUser.value;
    if (user != null && !user.isGuest) {
      return '$greetingSalutation, ${user.firstName}';
    }
    return '$greetingSalutation, siap parkir?';
  }

  String? get activePlateNumber {
    final plate = currentUser.value?.plateNumber?.trim();
    return (plate != null && plate.isNotEmpty) ? plate : null;
  }

  String get activeVehicleTariffLabel {
    final user = currentUser.value;
    final cfg = settings.value;
    final isCar = user?.defaultVehicle == 'mobil';
    final vehicleLabel = isCar ? 'Mobil' : 'Motor';
    final firstHourRate =
        isCar ? cfg.carFirstHourRate : cfg.motorFirstHourRate;
    return '$vehicleLabel · ${AppFormatters.formatRupiah(firstHourRate)}/jam';
  }

  String get activeVehicleTariffSummary {
    final plate = activePlateNumber;
    if (plate != null) {
      return '$activeVehicleTariffLabel · $plate';
    }
    return activeVehicleTariffLabel;
  }

  Future<void> toggleTheme() async {
    final next = !settings.value.isDarkMode;
    final updated = settings.value.copyWith(isDarkMode: next);
    settings.value = updated;
    await _storage.saveSettings(updated);
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().isDarkMode.value = next;
    }
    if (Get.isRegistered<SettingsController>()) {
      Get.find<SettingsController>().loadSettings();
    }
    if (Get.context != null) {
      Get.changeThemeMode(next ? ThemeMode.dark : ThemeMode.light);
    }
  }

  int get totalHistoryEstimatedFee {
    final cfg = settings.value;
    return history.fold<int>(0, (sum, session) {
      final fee = session.estimatedFee ??
          AppFormatters.calculateParkingFee(
            elapsed: session.elapsed,
            vehicleType: session.vehicleType,
            settings: cfg,
            pricingMode: session.pricingMode,
          );
      return sum + fee;
    });
  }

  List<ParkingSession> get thisMonthHistory {
    final now = DateTime.now();
    return history
        .where(
          (session) =>
              session.startAt.year == now.year &&
              session.startAt.month == now.month,
        )
        .toList();
  }

  int get thisMonthSessionCount => thisMonthHistory.length;

  int get thisMonthEstimatedFee {
    final cfg = settings.value;
    return thisMonthHistory.fold<int>(0, (sum, session) {
      final fee = session.estimatedFee ??
          AppFormatters.calculateParkingFee(
            elapsed: session.elapsed,
            vehicleType: session.vehicleType,
            settings: cfg,
            pricingMode: session.pricingMode,
          );
      return sum + fee;
    });
  }

  String get thisMonthLabel => AppFormatters.formatMonthYear(DateTime.now());

  String get activePreferenceSummary {
    final cfg = settings.value;
    final durLabel = cfg.defaultDurationMinutes <= 0
        ? 'Tanpa timer'
        : cfg.defaultDurationMinutes < 60
            ? '${cfg.defaultDurationMinutes} mnt'
            : '${cfg.defaultDurationMinutes ~/ 60} jam';
    return 'Default $durLabel · Pengingat ${cfg.reminderMinutes} mnt';
  }

  Future<void> openSettings() async {
    await Get.toNamed(AppRoutes.settings);
    syncSettings(_storage.getSettings());
  }

  void loadLocalData() {
    settings.value = _storage.getSettings();
    history.assignAll(_storage.getHistory());
    activeParking.value = _storage.getActiveParking();
    _syncTicker(activeParking.value);

    if (activeParking.value != null) {
      unawaited(
        _notificationService.syncActiveParkingNotification(
          activeParking.value,
        ),
      );
      unawaited(refreshAddressAndWeather(showFeedback: false));
    } else {
      unawaited(_notificationService.cancelOngoingNotification());
      unawaited(refreshPreviewLocation(requestPermission: false));
    }
  }

  Future<void> refreshPreviewLocation({
    bool requestPermission = false,
    bool showFeedback = false,
  }) async {
    if (isLoadingPreviewLocation.value) return;

    isLoadingPreviewLocation.value = true;
    try {
      final result = await _locationService.getCurrentLocation(
        requestPermission: requestPermission,
        timeLimit: const Duration(seconds: 10),
      );
      previewLocationStatus.value = result.status;

      if (!result.isSuccess) {
        if (requestPermission &&
            (result.status == LocationReadinessStatus.serviceDisabled ||
                result.status == LocationReadinessStatus.permissionDenied ||
                result.status ==
                    LocationReadinessStatus.permissionDeniedForever)) {
          await _handleLocationIssue(result.status);
        }
        return;
      }

      final nextPos = LatLng(
        result.position!.latitude,
        result.position!.longitude,
      );
      previewPosition.value = nextPos;
      _previewFetchedAt = DateTime.now();

      try {
        previewMapController.move(nextPos, MiniLiveParkingCard.previewZoom);
      } catch (_) {
        // MapController may not be attached yet on first render.
      }

      final addressFuture = _geocodingApi.reverseGeocode(
        latitude: nextPos.latitude,
        longitude: nextPos.longitude,
      );
      final weatherFuture = _weatherApi.fetchWeather(
        latitude: nextPos.latitude,
        longitude: nextPos.longitude,
      );

      final fetchedAddress = await addressFuture;
      final fetchedWeather = await weatherFuture;

      if (fetchedAddress != null && fetchedAddress.isNotEmpty) {
        previewAddress.value = fetchedAddress;
      }
      if (fetchedWeather != null) {
        previewWeather.value = fetchedWeather;
      }

      if (showFeedback) {
        if (fetchedWeather == null && fetchedAddress == null) {
          AppFeedback.show(
            title: 'Gagal memuat info sekitar',
            message: 'Pastikan koneksi internet aktif untuk memperbarui cuaca.',
            tone: AppFeedbackTone.warning,
          );
        } else {
          AppFeedback.show(
            title: 'Info sekitar diperbarui',
            message: 'Posisi peta dan cuaca sekitar berhasil dimuat.',
            tone: AppFeedbackTone.success,
          );
        }
      }
    } finally {
      isLoadingPreviewLocation.value = false;
    }
  }

  void _syncTicker(ParkingSession? session) {
    _ticker?.cancel();
    if (session == null) {
      weather.value = null;
      return;
    }
    nowTick.value = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      nowTick.value = DateTime.now();
    });
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
    if (index == 1 && Get.isRegistered<HistoryController>()) {
      Get.find<HistoryController>().loadHistory();
    } else if (index == 2 && Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().refreshSummary();
    }
  }

  void syncHistoryFromStorage() {
    history.assignAll(_storage.getHistory());
  }

  void syncSettings(AppSettings updated) {
    settings.value = updated;
  }

  void _refreshRelatedTabs() {
    if (Get.isRegistered<HistoryController>()) {
      Get.find<HistoryController>().loadHistory();
    }
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().refreshSummary();
    }
    if (Get.isRegistered<SettingsController>()) {
      unawaited(Get.find<SettingsController>().refreshStorageSummary());
    }
  }

  Future<void> openSaveParking({
    int? presetDurationMinutes,
    String? presetNote,
    String? presetPricingMode,
  }) async {
    if (isFetchingLocation.value) return;

    final routeArgs = <String, dynamic>{
      'durationMinutes': ?presetDurationMinutes,
      if (presetNote != null && presetNote.isNotEmpty) 'presetNote': presetNote,
      'pricingMode': ?presetPricingMode,
    };

    final cachedPreview = previewPosition.value;
    final hasFreshPreview = activeParking.value == null &&
        cachedPreview != null &&
        _previewFetchedAt != null &&
        DateTime.now().difference(_previewFetchedAt!) <
            const Duration(seconds: 25);

    if (hasFreshPreview) {
      routeArgs['latitude'] = cachedPreview.latitude;
      routeArgs['longitude'] = cachedPreview.longitude;
    } else {
      isFetchingLocation.value = true;
      LocationFetchResult gpsResult;
      try {
        gpsResult = await _locationService.getCurrentLocation();
      } finally {
        isFetchingLocation.value = false;
      }

      if (gpsResult.isSuccess) {
        routeArgs['latitude'] = gpsResult.position!.latitude;
        routeArgs['longitude'] = gpsResult.position!.longitude;
        previewPosition.value = LatLng(
          gpsResult.position!.latitude,
          gpsResult.position!.longitude,
        );
        previewLocationStatus.value = LocationReadinessStatus.ready;
        _previewFetchedAt = DateTime.now();
      } else {
        final proceedFallback = await _handleLocationIssue(gpsResult.status);
        if (!proceedFallback) return;
      }
    }

    final result = await Get.toNamed(
      AppRoutes.save,
      arguments: routeArgs.isEmpty ? null : routeArgs,
    );

    ParkingSession? session;
    var notificationPermitted = true;
    if (result is Map<String, dynamic> && result['session'] is ParkingSession) {
      session = result['session'] as ParkingSession;
      notificationPermitted = (result['notificationPermitted'] as bool?) ?? true;
    } else if (result is ParkingSession) {
      session = result;
    }

    if (session == null) return;

    activeParking.value = session;
    weather.value = null;
    nowTick.value = DateTime.now();
    _refreshRelatedTabs();

    if (!notificationPermitted) {
      AppFeedback.show(
        title: 'Parkir tersimpan (notifikasi nonaktif)',
        message: session.hasTimer
            ? 'Izin notifikasi ditolak sehingga pengingat dan status bar tidak aktif.'
            : 'Izin notifikasi ditolak sehingga status parkir di bilah atas tidak tampil.',
        tone: AppFeedbackTone.warning,
      );
    } else {
      AppFeedback.show(
        title: 'Parkir tersimpan',
        message: session.hasTimer
            ? 'Status aktif tampil di bilah atas dan notifikasi pengingat dijadwalkan.'
            : 'Status parkir aktif tampil di bilah notifikasi tanpa batas waktu.',
        tone: AppFeedbackTone.success,
      );
    }

    unawaited(refreshAddressAndWeather(showFeedback: false));
  }

  Future<bool> _handleLocationIssue(LocationReadinessStatus status) async {
    if (status == LocationReadinessStatus.serviceDisabled) {
      await Get.dialog<void>(
        AlertDialog(
          title: const Text('GPS tidak aktif'),
          content: const Text(
            'Aktifkan layanan lokasi (GPS) di perangkat agar koordinat parkir dapat dikunci dengan akurat.',
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: const Text('Tutup'),
            ),
            FilledButton(
              onPressed: () {
                Get.back();
                _locationService.openLocationSettings();
              },
              child: const Text('Pengaturan Lokasi'),
            ),
          ],
        ),
      );
      return false;
    }

    if (status == LocationReadinessStatus.permissionDenied ||
        status == LocationReadinessStatus.permissionDeniedForever) {
      await Get.dialog<void>(
        AlertDialog(
          title: const Text('Izin lokasi diperlukan'),
          content: const Text(
            'ParkirMana memerlukan akses lokasi untuk mencatat titik parkir dan mengarahkan Anda kembali ke kendaraan.',
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Get.back();
                _locationService.openAppSettings();
              },
              child: const Text('Pengaturan Aplikasi'),
            ),
          ],
        ),
      );
      return false;
    }

    final proceed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Sinyal GPS belum terkunci'),
        content: const Text(
          'Koordinat GPS gagal diambil (misalnya di area basement). Anda bisa tetap lanjut menyimpan foto dan catatan lokasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Tetap Lanjut'),
          ),
        ],
      ),
    );
    return proceed ?? false;
  }

  Future<void> refreshAddressAndWeather({bool showFeedback = true}) async {
    final current = activeParking.value;
    if (current == null || isLoadingMetadata.value) return;

    isLoadingMetadata.value = true;
    try {
      final shouldFetchAddress =
          showFeedback || current.address == null || current.address!.isEmpty;

      final addressFuture = shouldFetchAddress
          ? _geocodingApi.reverseGeocode(
              latitude: current.latitude,
              longitude: current.longitude,
            )
          : Future<String?>.value(current.address);

      final weatherFuture = _weatherApi.fetchWeather(
        latitude: current.latitude,
        longitude: current.longitude,
      );

      final fetchedAddress = await addressFuture;
      final fetchedWeather = await weatherFuture;

      final latest = activeParking.value;
      if (latest == null || latest.id != current.id) return;

      if (fetchedAddress != null &&
          fetchedAddress.isNotEmpty &&
          fetchedAddress != latest.address) {
        final updated = latest.copyWith(address: fetchedAddress);
        await _storage.saveActiveParking(updated);
        activeParking.value = updated;
        unawaited(
          _notificationService.syncActiveParkingNotification(updated),
        );
      }

      weather.value = fetchedWeather;

      if (showFeedback) {
        if (fetchedAddress == null && fetchedWeather == null) {
          AppFeedback.show(
            title: 'Gagal memuat alamat dan cuaca',
            message: 'Pastikan koneksi internet aktif, lalu coba muat ulang.',
            tone: AppFeedbackTone.warning,
          );
        } else {
          AppFeedback.show(
            title: 'Informasi lokasi diperbarui',
            message: fetchedAddress != null && fetchedWeather != null
                ? 'Alamat dan cuaca di lokasi parkir berhasil dimuat.'
                : fetchedAddress != null
                    ? 'Alamat parkir dimuat, cuaca belum tersedia.'
                    : 'Cuaca lokasi parkir dimuat, alamat belum tersedia.',
            tone: AppFeedbackTone.success,
          );
        }
      }
    } finally {
      isLoadingMetadata.value = false;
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
            'Disimpan pukul ${AppFormatters.formatClock(session.startAt)}',
        'heroTag': 'parking-photo-${session.id}',
      },
    );
  }

  void openMap() {
    final active = activeParking.value;
    if (active == null) return;
    Get.toNamed(AppRoutes.map, arguments: active);
  }

  Future<void> extendParking(int extraMinutes) async {
    final current = activeParking.value;
    if (current == null) return;

    final now = DateTime.now();
    final baseTime =
        (current.endAt != null && current.endAt!.isAfter(now))
            ? current.endAt!
            : now;

    final updated = current.copyWith(
      endAt: baseTime.add(Duration(minutes: extraMinutes)),
    );

    await _storage.saveActiveParking(updated);
    activeParking.value = updated;
    nowTick.value = DateTime.now();

    final permitted =
        await _notificationService.scheduleParkingNotifications(updated);

    AppFeedback.show(
      title: 'Waktu diperpanjang',
      message: permitted
          ? 'Batas parkir ditambah $extraMinutes menit dan pengingat diperbarui.'
          : 'Batas parkir ditambah $extraMinutes menit (izin notifikasi belum aktif).',
      tone: permitted ? AppFeedbackTone.success : AppFeedbackTone.warning,
    );
  }

  Future<String?> pickReplacementPhoto(ImageSource source) async {
    try {
      return await _photoService.pickPhoto(source);
    } catch (_) {
      AppFeedback.show(
        title: 'Gagal membuka foto',
        message: 'Pastikan izin kamera atau galeri sudah diizinkan.',
        tone: AppFeedbackTone.error,
      );
      return null;
    }
  }

  Future<void> updateActiveSession({
    required String note,
    String? newPhotoSourcePath,
    bool removePhoto = false,
  }) async {
    final current = activeParking.value;
    if (current == null) return;

    final trimmedNote = note.trim();
    String? nextPhotoPath = current.photoPath;
    bool clearPhoto = false;

    if (removePhoto) {
      await _photoService.deletePhoto(current.photoPath);
      nextPhotoPath = null;
      clearPhoto = true;
    } else if (newPhotoSourcePath != null &&
        newPhotoSourcePath != current.photoPath) {
      final newId = '${current.id}_${DateTime.now().millisecondsSinceEpoch}';
      final savedPath = await _photoService.savePhotoLocally(
        sourcePath: newPhotoSourcePath,
        sessionId: newId,
      );
      await _photoService.deletePhoto(current.photoPath);
      nextPhotoPath = savedPath;
    }

    final updated = current.copyWith(
      note: trimmedNote.isEmpty ? null : trimmedNote,
      photoPath: nextPhotoPath,
      clearPhoto: clearPhoto,
    );

    await _storage.saveActiveParking(updated);
    activeParking.value = updated;
    await _notificationService.syncActiveParkingNotification(updated);
    _refreshRelatedTabs();

    AppFeedback.show(
      title: 'Perubahan disimpan',
      message: 'Catatan dan foto sesi parkir diperbarui.',
      tone: AppFeedbackTone.success,
    );
  }

  Future<void> finishParking() async {
    final current = activeParking.value;
    if (current == null) return;

    final now = DateTime.now();
    final elapsed = now.difference(current.startAt);
    final finalFee = AppFormatters.calculateParkingFee(
      elapsed: elapsed.isNegative ? Duration.zero : elapsed,
      vehicleType: current.vehicleType,
      settings: settings.value,
      pricingMode: current.pricingMode,
    );

    final finished = current.copyWith(
      status: 'finished',
      finishedAt: now,
      estimatedFee: finalFee,
    );

    final updatedHistory = [finished, ...history];
    await _storage.saveHistory(updatedHistory);
    await _storage.clearActiveParking();
    await _notificationService.cancelSessionNotifications(current.id);

    history.assignAll(updatedHistory);
    activeParking.value = null;
    weather.value = null;
    _refreshRelatedTabs();
    unawaited(refreshPreviewLocation(requestPermission: false));

    AppFeedback.show(
      title: 'Parkir selesai',
      message:
          'Sesi dipindahkan ke Riwayat (estimasi ${AppFormatters.formatRupiah(finalFee)}).',
      tone: AppFeedbackTone.success,
    );
  }

  Future<void> toggleDarkModeQuick() async {
    final next = !settings.value.isDarkMode;
    if (Get.isRegistered<SettingsController>()) {
      await Get.find<SettingsController>().setDarkMode(next);
      return;
    }
    final updated = settings.value.copyWith(isDarkMode: next);
    settings.value = updated;
    await _storage.saveSettings(updated);
    Get.changeThemeMode(next ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> openHistoryDetail(ParkingSession session) async {
    final deleted = await Get.toNamed(
      AppRoutes.historyDetail,
      arguments: session,
    );
    if (deleted == true) {
      syncHistoryFromStorage();
      _refreshRelatedTabs();
    }
  }
}
