import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HomeController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final PhotoService _photoService = Get.find<PhotoService>();

  final currentTabIndex = 0.obs;
  final activeParking = Rxn<ParkingSession>();
  final history = <ParkingSession>[].obs;
  final settings = const AppSettings().obs;
  final nowTick = DateTime.now().obs;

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
    super.onClose();
  }

  void loadLocalData() {
    settings.value = _storage.getSettings();
    history.assignAll(_storage.getHistory());
    activeParking.value = _storage.getActiveParking();
    _syncTicker(activeParking.value);
  }

  void _syncTicker(ParkingSession? session) {
    _ticker?.cancel();
    if (session == null) return;
    nowTick.value = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      nowTick.value = DateTime.now();
    });
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  Future<void> openSaveParking() async {
    final result = await Get.toNamed(AppRoutes.save);
    if (result is ParkingSession) {
      activeParking.value = result;
      nowTick.value = DateTime.now();
      Get.snackbar(
        'Parkir tersimpan',
        result.hasTimer
            ? 'Countdown aktif dan pengingat siap dijadwalkan.'
            : 'Lokasi parkir tersimpan tanpa timer.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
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

    Get.snackbar(
      'Waktu diperpanjang',
      'Batas parkir ditambah $extraMinutes menit.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
    );
  }

  Future<String?> pickReplacementPhoto(ImageSource source) async {
    try {
      return await _photoService.pickPhoto(source);
    } catch (_) {
      Get.snackbar(
        'Gagal membuka foto',
        'Pastikan izin kamera atau galeri sudah diizinkan.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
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

    Get.snackbar(
      'Perubahan disimpan',
      'Catatan dan foto sesi parkir diperbarui.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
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
    );

    final finished = current.copyWith(
      status: 'finished',
      finishedAt: now,
      estimatedFee: finalFee,
    );

    final updatedHistory = [finished, ...history];
    await _storage.saveHistory(updatedHistory);
    await _storage.clearActiveParking();

    history.assignAll(updatedHistory);
    activeParking.value = null;

    Get.snackbar(
      'Parkir selesai',
      'Sesi dipindahkan ke Riwayat (estimasi ${AppFormatters.formatRupiah(finalFee)}).',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
    );
  }

  Future<void> toggleDarkMode(bool enabled) async {
    final updated = settings.value.copyWith(isDarkMode: enabled);
    settings.value = updated;
    await _storage.saveSettings(updated);
    Get.changeThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}
