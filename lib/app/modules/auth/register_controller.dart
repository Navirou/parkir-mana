import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/utils/app_feedback.dart';

class RegisterController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final plateController = TextEditingController();

  final defaultVehicle = 'motor'.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    plateController.dispose();
    super.onClose();
  }

  void selectVehicle(String type) {
    defaultVehicle.value = type;
  }

  void togglePasswordVisibility() {
    obscurePassword.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.toggle();
  }

  void clearError() {
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
  }

  String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    if (trimmed.length < 2) {
      return 'Nama minimal 2 karakter.';
    }
    return null;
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

  String? validateConfirmPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi.';
    }
    if (raw != passwordController.text) {
      return 'Konfirmasi kata sandi belum cocok.';
    }
    return null;
  }

  Future<void> submitRegister() async {
    clearError();
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isSubmitting.value) return;

    isSubmitting.value = true;
    try {
      final result = await _auth.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        defaultVehicle: defaultVehicle.value,
        plateNumber: plateController.text,
      );

      if (!result.success) {
        errorMessage.value = result.message;
        return;
      }

      if (Get.isRegistered<StorageService>() && Get.context != null) {
        final userSettings = Get.find<StorageService>().getSettings();
        Get.changeThemeMode(
          userSettings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        );
      }

      Get.offAllNamed(AppRoutes.home);
      AppFeedback.show(
        title: 'Akun siap dipakai',
        message:
            'Halo ${result.user?.firstName ?? ''}, profil tersimpan di perangkat ini.',
        tone: AppFeedbackTone.success,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}
