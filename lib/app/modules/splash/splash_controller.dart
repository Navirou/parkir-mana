import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';

class SplashController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  @override
  void onReady() {
    super.onReady();
    _prepareAndNavigate();
  }

  Future<void> _prepareAndNavigate() async {
    final settings = _storage.getSettings();
    Get.changeThemeMode(settings.isDarkMode ? ThemeMode.dark : ThemeMode.light);

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (Get.currentRoute == AppRoutes.splash) {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  void openHomeNow() {
    Get.offAllNamed(AppRoutes.home);
  }
}
