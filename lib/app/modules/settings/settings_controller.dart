import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/profile/profile_controller.dart';
import 'package:parkir_mana/utils/app_feedback.dart';

class SettingsController extends GetxController {
  SettingsController({
    StorageService? storage,
    PhotoService? photoService,
    this.onSettingsChanged,
  })  : _storageOverride = storage,
        _photoOverride = photoService;

  static const List<int> reminderOptions = [5, 10, 15, 30];
  static const List<int> defaultDurationOptions = [30, 60, 120, 0];

  final StorageService? _storageOverride;
  final PhotoService? _photoOverride;
  final ValueChanged<AppSettings>? onSettingsChanged;

  StorageService get _storage => _storageOverride ?? Get.find<StorageService>();
  PhotoService get _photoService =>
      _photoOverride ?? Get.find<PhotoService>();

  final settings = const AppSettings().obs;
  final photoCount = 0.obs;
  final photoTotalBytes = 0.obs;
  final isLoadingStorage = false.obs;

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
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().syncSettings(updated);
    }
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().isDarkMode.value = updated.isDarkMode;
    }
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
    int? eventMotorFlatRate,
    int? eventCarFlatRate,
  }) async {
    final updated = settings.value.copyWith(
      motorFirstHourRate: motorFirstHourRate,
      motorNextHourRate: motorNextHourRate,
      carFirstHourRate: carFirstHourRate,
      carNextHourRate: carNextHourRate,
      eventMotorFlatRate: eventMotorFlatRate,
      eventCarFlatRate: eventCarFlatRate,
    );
    await _persist(updated);

    AppFeedback.show(
      title: 'Tarif diperbarui',
      message: 'Estimasi tarif parkir lokal akan memakai tarif terbaru.',
      tone: AppFeedbackTone.success,
    );
  }

  Future<void> resetDefaultRates() async {
    const defaults = AppSettings();
    await updateParkingRates(
      motorFirstHourRate: defaults.motorFirstHourRate,
      motorNextHourRate: defaults.motorNextHourRate,
      carFirstHourRate: defaults.carFirstHourRate,
      carNextHourRate: defaults.carNextHourRate,
      eventMotorFlatRate: defaults.eventMotorFlatRate,
      eventCarFlatRate: defaults.eventCarFlatRate,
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

  static String durationLabel(int minutes) {
    if (minutes <= 0) return 'Tanpa timer';
    if (minutes < 60) return '$minutes mnt';
    final hours = minutes ~/ 60;
    return '$hours jam';
  }
}
