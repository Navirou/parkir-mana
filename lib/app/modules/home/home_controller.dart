import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';

class HomeController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final currentTabIndex = 0.obs;
  final activeParking = Rxn<ParkingSession>();
  final settings = const AppSettings().obs;

  @override
  void onInit() {
    super.onInit();
    loadLocalData();
  }

  void loadLocalData() {
    activeParking.value = _storage.getActiveParking();
    settings.value = _storage.getSettings();
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  Future<void> toggleDarkMode(bool enabled) async {
    final updated = settings.value.copyWith(isDarkMode: enabled);
    settings.value = updated;
    await _storage.saveSettings(updated);
    Get.changeThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}
