import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';

class SettingsController extends GetxController {
  SettingsController({
    StorageService? storage,
    PhotoService? photoService,
    AuthService? authService,
    this.onSettingsChanged,
  })  : _storageOverride = storage,
        _photoOverride = photoService,
        _authOverride = authService;

  static const List<int> reminderOptions = [5, 10, 15, 30];
  static const List<int> defaultDurationOptions = [30, 60, 120, 0];

  final StorageService? _storageOverride;
  final PhotoService? _photoOverride;
  final AuthService? _authOverride;
  final ValueChanged<AppSettings>? onSettingsChanged;

  StorageService get _storage => _storageOverride ?? Get.find<StorageService>();
  PhotoService get _photoService =>
      _photoOverride ?? Get.find<PhotoService>();
  AuthService get _auth => _authOverride ?? Get.find<AuthService>();

  final settings = const AppSettings().obs;
  final photoCount = 0.obs;
  final photoTotalBytes = 0.obs;
  final isLoadingStorage = false.obs;

  Rxn<UserAccount> get currentUser => _auth.currentUser;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
    unawaited(refreshStorageSummary());
  }

  void loadSettings() {
    settings.value = _storage.getSettings();
  }

  Future<void> _persist(AppSettings updated) async {
    settings.value = updated;
    await _storage.saveSettings(updated);
    onSettingsChanged?.call(updated);
  }

  Future<void> setReminderMinutes(int minutes) async {
    if (settings.value.reminderMinutes == minutes) return;
    await _persist(settings.value.copyWith(reminderMinutes: minutes));
  }

  Future<void> setDefaultDurationMinutes(int minutes) async {
    if (settings.value.defaultDurationMinutes == minutes) return;
    await _persist(settings.value.copyWith(defaultDurationMinutes: minutes));
  }

  Future<void> setDarkMode(bool enabled) async {
    await _persist(settings.value.copyWith(isDarkMode: enabled));
    if (Get.context != null) {
      Get.changeThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
    }
  }

  Future<void> updateParkingRates({
    required int motorFirstHourRate,
    required int motorNextHourRate,
    required int carFirstHourRate,
    required int carNextHourRate,
  }) async {
    final updated = settings.value.copyWith(
      motorFirstHourRate: motorFirstHourRate,
      motorNextHourRate: motorNextHourRate,
      carFirstHourRate: carFirstHourRate,
      carNextHourRate: carNextHourRate,
    );
    await _persist(updated);

    if (Get.context != null) {
      Get.snackbar(
        'Tarif diperbarui',
        'Estimasi tarif parkir lokal akan memakai tarif terbaru.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    }
  }

  Future<void> resetDefaultRates() async {
    const defaults = AppSettings();
    await updateParkingRates(
      motorFirstHourRate: defaults.motorFirstHourRate,
      motorNextHourRate: defaults.motorNextHourRate,
      carFirstHourRate: defaults.carFirstHourRate,
      carNextHourRate: defaults.carNextHourRate,
    );
  }

  Future<void> refreshStorageSummary() async {
    if (isLoadingStorage.value) return;
    isLoadingStorage.value = true;
    try {
      final summary = await _photoService.getStorageSummary();
      photoCount.value = summary.photoCount;
      photoTotalBytes.value = summary.totalBytes;
    } finally {
      isLoadingStorage.value = false;
    }
  }

  void openLoginFromSettings() {
    Get.toNamed(AppRoutes.login, arguments: {'fromSettings': true});
  }

  Future<void> updateUserProfile({
    required String name,
    required String defaultVehicle,
    String? plateNumber,
  }) async {
    final result = await _auth.updateProfile(
      name: name,
      defaultVehicle: defaultVehicle,
      plateNumber: plateNumber,
    );
    if (Get.context != null) {
      Get.snackbar(
        result.success ? 'Profil disimpan' : 'Gagal menyimpan profil',
        result.message,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    Get.offAllNamed(AppRoutes.login);
    if (Get.context != null) {
      Get.snackbar(
        'Berhasil keluar',
        'Data parkir dan riwayat lokal tetap tersimpan di perangkat ini.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    }
  }

  static String durationLabel(int minutes) {
    if (minutes <= 0) return 'Tanpa timer';
    if (minutes < 60) return '$minutes mnt';
    final hours = minutes ~/ 60;
    return '$hours jam';
  }
}
