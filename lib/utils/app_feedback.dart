import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';

enum AppFeedbackTone { info, success, warning, error }

/// Theme-aware floating feedback banner replacing unstyled GetX default snackbars
/// (R-34 theme fidelity, R-10 no unintended glass blur, R-25 WCAG AA contrast).
class AppFeedback {
  AppFeedback._();

  static void show({
    required String title,
    required String message,
    AppFeedbackTone tone = AppFeedbackTone.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final context = Get.context;
    if (context == null) return;

    final theme = Theme.of(context);
    final semantic = context.semantic;
    final scheme = theme.colorScheme;

    final Color bg;
    final Color fg;
    final Color border;
    final IconData icon;

    switch (tone) {
      case AppFeedbackTone.success:
        bg = semantic.successBg;
        fg = semantic.successInk;
        border = semantic.success;
        icon = Icons.check_circle_rounded;
      case AppFeedbackTone.warning:
        bg = semantic.amberBg;
        fg = semantic.amberInk;
        border = semantic.amberBorder;
        icon = Icons.warning_amber_rounded;
      case AppFeedbackTone.error:
        bg = semantic.dangerBg;
        fg = semantic.dangerInk;
        border = scheme.error;
        icon = Icons.error_rounded;
      case AppFeedbackTone.info:
        bg = scheme.inverseSurface;
        fg = scheme.onInverseSurface;
        border = semantic.border;
        icon = Icons.info_rounded;
    }

    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: bg,
      colorText: fg,
      borderColor: border,
      borderWidth: 1,
      borderRadius: AppRadii.sm,
      barBlur: 0,
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      duration: duration,
      icon: Icon(icon, color: fg, size: 22),
      shouldIconPulse: false,
      titleText: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(color: fg),
      ),
      messageText: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(color: fg, height: 1.35),
      ),
    );
  }
}
