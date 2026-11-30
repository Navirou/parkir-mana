import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';

class SplashController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final AuthService _auth = Get.find<AuthService>();

  @override
  void onReady() {
    super.onReady();
    _prepareAndNavigate();
  }

  String get _nextRoute =>
      _auth.isLoggedIn ? AppRoutes.home : AppRoutes.login;

  Future<void> _prepareAndNavigate() async {
    final settings = _storage.getSettings();
    Get.changeThemeMode(settings.isDarkMode ? ThemeMode.dark : ThemeMode.light);
    _auth.loadSession();

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (Get.currentRoute == AppRoutes.splash) {
      Get.offAllNamed(_nextRoute);
    }
  }

  void openHomeNow() {
    Get.offAllNamed(_nextRoute);
  }
}
