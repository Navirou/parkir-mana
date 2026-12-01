import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/utils/app_feedback.dart';

class ProfileController extends GetxController {
  ProfileController({
    StorageService? storage,
    AuthService? authService,
  })  : _storageOverride = storage,
        _authOverride = authService;

  final StorageService? _storageOverride;
  final AuthService? _authOverride;

  StorageService get _storage => _storageOverride ?? Get.find<StorageService>();
  AuthService get _auth => _authOverride ?? Get.find<AuthService>();

  Rxn<UserAccount> get currentUser => _auth.currentUser;

  final historyCount = 0.obs;
  final hasActiveParking = false.obs;
  final isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshSummary();
  }

  void refreshSummary() {
    historyCount.value = _storage.getHistory().length;
    hasActiveParking.value = _storage.getActiveParking() != null;
    isDarkMode.value = _storage.getSettings().isDarkMode;
  }

  Future<void> setDarkMode(bool enabled) async {
    isDarkMode.value = enabled;
    final updated = _storage.getSettings().copyWith(isDarkMode: enabled);
    await _storage.saveSettings(updated);
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().syncSettings(updated);
    }
    if (Get.isRegistered<SettingsController>()) {
      Get.find<SettingsController>().loadSettings();
    }
    if (Get.context != null) {
      Get.changeThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
    }
  }

  void openLoginFromProfile() {
    Get.toNamed(AppRoutes.login, arguments: {'fromProfile': true});
  }

  Future<void> openSettings() async {
    await Get.toNamed(AppRoutes.settings);
    refreshSummary();
  }

  void openHistoryTab() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changeTab(1);
    } else {
      Get.toNamed(AppRoutes.history);
    }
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
    AppFeedback.show(
      title: result.success ? 'Profil disimpan' : 'Gagal menyimpan profil',
      message: result.message,
      tone: result.success ? AppFeedbackTone.success : AppFeedbackTone.error,
    );
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    bool showFeedback = false,
  }) async {
    final result = await _auth.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (showFeedback && result.success) {
      AppFeedback.show(
        title: 'Kata sandi diperbarui',
        message: result.message,
        tone: AppFeedbackTone.success,
      );
    }
    return result;
  }

  Future<void> logout() async {
    final active = _storage.getActiveParking();
    if (Get.isRegistered<NotificationService>()) {
      final notif = Get.find<NotificationService>();
      if (active != null) {
        await notif.cancelSessionNotifications(active.id);
      } else {
        await notif.cancelOngoingNotification();
      }
    }
    await _auth.logout();
    if (Get.key.currentState != null) {
      Get.offAllNamed(AppRoutes.login);
    }
    AppFeedback.show(
      title: 'Berhasil keluar',
      message: 'Data parkir dan riwayat lokal tersimpan terpisah untuk akun ini.',
      tone: AppFeedbackTone.info,
    );
  }
}
