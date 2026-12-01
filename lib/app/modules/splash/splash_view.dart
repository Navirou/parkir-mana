import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/splash/splash_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        isDark
                            ? AppColors.splashHaloDark
                            : AppColors.splashHaloLight,
                        AppColors.glassIconSheenClear,
                      ],
                    ),
                  ),
                  child: const BrandSign(size: 84),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'ParkirMana',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Lupa parkir di mana? Buka ParkirMana, lihat fotonya.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: semantic.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: 96,
                  child: ClipRRect(
                    borderRadius: AppRadii.brPill,
                    child: LinearProgressIndicator(
                      value: reduceMotion ? 0.65 : null,
                      minHeight: 3.5,
                      backgroundColor: semantic.surfaceTonal,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
