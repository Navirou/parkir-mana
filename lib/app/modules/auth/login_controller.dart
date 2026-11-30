import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();
  final StorageService _storage = Get.find<StorageService>();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();
  final isDarkMode = false.obs;
  final fromSettings = false.obs;

  @override
  void onInit() {
    super.onInit();
    isDarkMode.value = _storage.getSettings().isDarkMode;
    final args = Get.arguments;
    if (args is Map<String, dynamic> && args['fromSettings'] == true) {
      fromSettings.value = true;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.toggle();
  }

  void clearError() {
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
  }

  Future<void> toggleTheme() async {
    final next = !isDarkMode.value;
    isDarkMode.value = next;
    final updated = _storage.getSettings().copyWith(isDarkMode: next);
    await _storage.saveSettings(updated);
    Get.changeThemeMode(next ? ThemeMode.dark : ThemeMode.light);
  }

  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!GetUtils.isEmail(trimmed)) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  String? validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (raw.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  Future<void> submitLogin() async {
    clearError();
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isSubmitting.value) return;

    isSubmitting.value = true;
    try {
      final result = await _auth.login(
        email: emailController.text,
        password: passwordController.text,
      );

      if (!result.success) {
        errorMessage.value = result.message;
        return;
      }

      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        'Selamat datang, ${result.user?.firstName ?? 'Pengguna'}',
        'Sesi akun aktif di perangkat ini.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> continueAsGuest() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      await _auth.loginAsGuest();
      Get.offAllNamed(AppRoutes.home);
    } finally {
      isSubmitting.value = false;
    }
  }

  void openRegister() {
    clearError();
    Get.toNamed(AppRoutes.register);
  }
}
