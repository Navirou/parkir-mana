import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/auth/login_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Obx(() {
                        if (!controller.fromSettings.value) {
                          return const SizedBox.shrink();
                        }
                        return IconButton(
                          onPressed: Get.back,
                          tooltip: 'Kembali',
                          icon: const Icon(Icons.arrow_back_rounded),
                        );
                      }),
                      const Spacer(),
                      Obx(
                        () => IconButton(
                          onPressed: controller.toggleTheme,
                          tooltip: controller.isDarkMode.value
                              ? 'Ganti ke tema terang'
                              : 'Ganti ke tema gelap basement',
                          icon: Icon(
                            controller.isDarkMode.value
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const BrandSign(size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ParkirMana',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Masuk ke akun lokal Anda',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: semantic.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Simpan profil kendaraan utama agar pencatatan lokasi, foto patokan, dan pengingat parkir lebih cepat.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: semantic.inkMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masuk',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: controller.emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              validator: controller.validateEmail,
                              onChanged: (_) => controller.clearError(),
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'nama@email.com',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Obx(
                              () => TextFormField(
                                controller: controller.passwordController,
                                obscureText: controller.obscurePassword.value,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                validator: controller.validatePassword,
                                onChanged: (_) => controller.clearError(),
                                onFieldSubmitted: (_) =>
                                    controller.submitLogin(),
                                decoration: InputDecoration(
                                  labelText: 'Kata sandi',
                                  hintText: 'Minimal 6 karakter',
                                  prefixIcon:
                                      const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    onPressed:
                                        controller.togglePasswordVisibility,
                                    tooltip: controller.obscurePassword.value
                                        ? 'Tampilkan kata sandi'
                                        : 'Sembunyikan kata sandi',
                                    icon: Icon(
                                      controller.obscurePassword.value
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Obx(() {
                              final message = controller.errorMessage.value;
                              if (message == null) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: semantic.dangerBg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.error_outline_rounded,
                                        size: 18,
                                        color: semantic.dangerInk,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          message,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: semantic.dangerInk,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 18),
                            Obx(
                              () => SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: controller.isSubmitting.value
                                      ? null
                                      : controller.submitLogin,
                                  child: controller.isSubmitting.value
                                      ? SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        )
                                      : const Text('Masuk'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Belum punya akun?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: semantic.inkMuted,
                                  ),
                                ),
                                TextButton(
                                  onPressed: controller.openRegister,
                                  child: const Text('Daftar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Obx(() {
                    if (controller.fromSettings.value) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'atau langsung pakai',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: semantic.inkMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: controller.isSubmitting.value
                                ? null
                                : controller.continueAsGuest,
                            icon: const Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                            ),
                            label: const Text('Lanjut sebagai Tamu'),
                          ),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.phonelink_lock_outlined,
                        size: 16,
                        color: semantic.inkMuted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Akun, foto, dan riwayat parkir hanya disimpan lokal di perangkat ini tanpa koneksi server.',
                          style: TextStyle(
                            fontSize: 12,
                            color: semantic.inkMuted,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
