import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/auth/login_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: AppResponsiveBody(
            maxWidth: AppBreakpoints.authMaxWidth,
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
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const BrandSign(size: 44),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ParkirMana',
                            style: theme.textTheme.headlineSmall,
                          ),
                          Text(
                            'Catat lokasi, foto pilar, dan pengingat parkir',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Fast-entry guest action prioritized above the login form so both actions fit above the fold (R-05)
                Obx(() {
                  if (controller.fromSettings.value) {
                    return const SizedBox(height: AppSpacing.md);
                  }
                  return Column(
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.continueAsGuest,
                          icon: const Icon(Icons.flash_on_rounded, size: 19),
                          label: const Text('Lanjut sebagai Tamu'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'atau masuk akun lokal',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: semantic.inkMuted,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  );
                }),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionSignageHeader(
                            title: 'Masuk Akun Lokal',
                          ),
                          const SizedBox(height: AppSpacing.md),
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
                              prefixIcon: Icon(Icons.mail_rounded),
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
                              onFieldSubmitted: (_) => controller.submitLogin(),
                              decoration: InputDecoration(
                                labelText: 'Kata sandi',
                                hintText: 'Minimal 6 karakter',
                                prefixIcon: const Icon(Icons.lock_rounded),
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
                                  borderRadius: AppRadii.brSm,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.error_rounded,
                                      size: 18,
                                      color: semantic.dangerInk,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        message,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: semantic.dangerInk,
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
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Belum punya akun?',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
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
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.phonelink_lock_rounded,
                      size: 16,
                      color: semantic.inkMuted,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Akun, foto, dan riwayat parkir hanya disimpan lokal di perangkat ini tanpa koneksi server.',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
