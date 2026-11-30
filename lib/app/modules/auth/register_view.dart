import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/auth/register_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Buat akun lokal',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Atur profil dan kendaraan utama agar Form Simpan otomatis menyesuaikan.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: semantic.inkMuted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: controller.nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              validator: controller.validateName,
                              onChanged: (_) => controller.clearError(),
                              decoration: const InputDecoration(
                                labelText: 'Nama lengkap',
                                hintText: 'Mis. Ahmad Santosa',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                            ),
                            const SizedBox(height: 14),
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
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.newPassword],
                                validator: controller.validatePassword,
                                onChanged: (_) => controller.clearError(),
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
                            const SizedBox(height: 14),
                            Obx(
                              () => TextFormField(
                                controller: controller.confirmPasswordController,
                                obscureText:
                                    controller.obscureConfirmPassword.value,
                                textInputAction: TextInputAction.next,
                                validator: controller.validateConfirmPassword,
                                onChanged: (_) => controller.clearError(),
                                decoration: InputDecoration(
                                  labelText: 'Konfirmasi kata sandi',
                                  hintText: 'Ulangi kata sandi',
                                  prefixIcon: const Icon(
                                    Icons.verified_user_outlined,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: controller
                                        .toggleConfirmPasswordVisibility,
                                    tooltip:
                                        controller.obscureConfirmPassword.value
                                            ? 'Tampilkan kata sandi'
                                            : 'Sembunyikan kata sandi',
                                    icon: Icon(
                                      controller.obscureConfirmPassword.value
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Kendaraan utama',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Obx(
                              () => Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  ChoiceChip(
                                    avatar: Icon(
                                      Icons.two_wheeler_rounded,
                                      size: 18,
                                      color:
                                          controller.defaultVehicle.value ==
                                                  'motor'
                                              ? semantic.primaryTintInk
                                              : semantic.inkMuted,
                                    ),
                                    label: const Text('Motor'),
                                    selected:
                                        controller.defaultVehicle.value ==
                                            'motor',
                                    onSelected: (_) =>
                                        controller.selectVehicle('motor'),
                                  ),
                                  ChoiceChip(
                                    avatar: Icon(
                                      Icons.directions_car_outlined,
                                      size: 18,
                                      color:
                                          controller.defaultVehicle.value ==
                                                  'mobil'
                                              ? semantic.primaryTintInk
                                              : semantic.inkMuted,
                                    ),
                                    label: const Text('Mobil'),
                                    selected:
                                        controller.defaultVehicle.value ==
                                            'mobil',
                                    onSelected: (_) =>
                                        controller.selectVehicle('mobil'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: controller.plateController,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.done,
                              maxLength: 14,
                              onFieldSubmitted: (_) =>
                                  controller.submitRegister(),
                              decoration: const InputDecoration(
                                labelText: 'Nomor plat (opsional)',
                                hintText: 'Mis. AB 1234 XY',
                                counterText: '',
                                prefixIcon:
                                    Icon(Icons.confirmation_number_outlined),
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
                                      : controller.submitRegister,
                                  child: controller.isSubmitting.value
                                      ? SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        )
                                      : const Text('Buat Akun & Masuk'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun?',
                        style: TextStyle(
                          fontSize: 13,
                          color: semantic.inkMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: Get.back,
                        child: const Text('Masuk'),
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
