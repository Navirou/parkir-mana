import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light Mode: Daylight Parking Lot
  static const lightBg = Color(0xFFF3F5F8);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceTonal = Color(0xFFE7ECF3);
  static const lightSurfaceSubtle = Color(0xFFEEF2F7);
  static const lightBorder = Color(0xFFD4DCE6);
  static const lightBorderStrong = Color(0xFF94A3B8);
  static const lightInk = Color(0xFF0F1926);
  static const lightInkMuted = Color(0xFF475569);
  static const lightPrimary = Color(0xFF0B57D0);
  static const lightPrimaryOn = Color(0xFFFFFFFF);
  static const lightPrimaryTint = Color(0xFFE8F0FE);
  static const lightPrimaryTintInk = Color(0xFF0842A0);

  static const lightAmberBg = Color(0xFFFEF3C7);
  static const lightAmberInk = Color(0xFF92400E);
  static const lightAmberBorder = Color(0xFFF59E0B);

  static const lightDanger = Color(0xFFB91C1C);
  static const lightDangerOn = Color(0xFFFFFFFF);
  static const lightDangerBg = Color(0xFFFEE2E2);
  static const lightDangerInk = Color(0xFF991B1B);

  static const lightSuccess = Color(0xFF15803D);
  static const lightSuccessBg = Color(0xFFDCFCE7);
  static const lightSuccessInk = Color(0xFF166534);

  // Dark Mode: Basement Parking Garage
  static const darkBg = Color(0xFF0E131B);
  static const darkSurface = Color(0xFF171F2C);
  static const darkSurfaceTonal = Color(0xFF1E293B);
  static const darkSurfaceSubtle = Color(0xFF131B26);
  static const darkBorder = Color(0xFF2A3649);
  static const darkBorderStrong = Color(0xFF64748B);
  static const darkInk = Color(0xFFF1F5F9);
  static const darkInkMuted = Color(0xFF94A3B8);
  static const darkPrimary = Color(0xFF60A5FA);
  static const darkPrimaryOn = Color(0xFF061529);
  static const darkPrimaryTint = Color(0xFF1E293B);
  static const darkPrimaryTintInk = Color(0xFF93C5FD);

  static const darkAmberBg = Color(0xFF3B2809);
  static const darkAmberInk = Color(0xFFFDE68A);
  static const darkAmberBorder = Color(0xFFD97706);

  static const darkDanger = Color(0xFFF87171);
  static const darkDangerOn = Color(0xFF2B080A);
  static const darkDangerBg = Color(0xFF3F1215);
  static const darkDangerInk = Color(0xFFFECACA);

  static const darkSuccess = Color(0xFF4ADE80);
  static const darkSuccessBg = Color(0xFF0F2E1C);
  static const darkSuccessInk = Color(0xFFBBF7D0);
}

class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.surfaceTonal,
    required this.surfaceSubtle,
    required this.border,
    required this.inkMuted,
    required this.primaryTint,
    required this.primaryTintInk,
    required this.amberBg,
    required this.amberInk,
    required this.amberBorder,
    required this.dangerBg,
    required this.dangerInk,
    required this.success,
    required this.successBg,
    required this.successInk,
  });

  final Color surfaceTonal;
  final Color surfaceSubtle;
  final Color border;
  final Color inkMuted;
  final Color primaryTint;
  final Color primaryTintInk;
  final Color amberBg;
  final Color amberInk;
  final Color amberBorder;
  final Color dangerBg;
  final Color dangerInk;
  final Color success;
  final Color successBg;
  final Color successInk;

  static const light = AppSemanticColors(
    surfaceTonal: AppColors.lightSurfaceTonal,
    surfaceSubtle: AppColors.lightSurfaceSubtle,
    border: AppColors.lightBorder,
    inkMuted: AppColors.lightInkMuted,
    primaryTint: AppColors.lightPrimaryTint,
    primaryTintInk: AppColors.lightPrimaryTintInk,
    amberBg: AppColors.lightAmberBg,
    amberInk: AppColors.lightAmberInk,
    amberBorder: AppColors.lightAmberBorder,
    dangerBg: AppColors.lightDangerBg,
    dangerInk: AppColors.lightDangerInk,
    success: AppColors.lightSuccess,
    successBg: AppColors.lightSuccessBg,
    successInk: AppColors.lightSuccessInk,
  );

  static const dark = AppSemanticColors(
    surfaceTonal: AppColors.darkSurfaceTonal,
    surfaceSubtle: AppColors.darkSurfaceSubtle,
    border: AppColors.darkBorder,
    inkMuted: AppColors.darkInkMuted,
    primaryTint: AppColors.darkPrimaryTint,
    primaryTintInk: AppColors.darkPrimaryTintInk,
    amberBg: AppColors.darkAmberBg,
    amberInk: AppColors.darkAmberInk,
    amberBorder: AppColors.darkAmberBorder,
    dangerBg: AppColors.darkDangerBg,
    dangerInk: AppColors.darkDangerInk,
    success: AppColors.darkSuccess,
    successBg: AppColors.darkSuccessBg,
    successInk: AppColors.darkSuccessInk,
  );

  @override
  AppSemanticColors copyWith({
    Color? surfaceTonal,
    Color? surfaceSubtle,
    Color? border,
    Color? inkMuted,
    Color? primaryTint,
    Color? primaryTintInk,
    Color? amberBg,
    Color? amberInk,
    Color? amberBorder,
    Color? dangerBg,
    Color? dangerInk,
    Color? success,
    Color? successBg,
    Color? successInk,
  }) {
    return AppSemanticColors(
      surfaceTonal: surfaceTonal ?? this.surfaceTonal,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      inkMuted: inkMuted ?? this.inkMuted,
      primaryTint: primaryTint ?? this.primaryTint,
      primaryTintInk: primaryTintInk ?? this.primaryTintInk,
      amberBg: amberBg ?? this.amberBg,
      amberInk: amberInk ?? this.amberInk,
      amberBorder: amberBorder ?? this.amberBorder,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerInk: dangerInk ?? this.dangerInk,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      successInk: successInk ?? this.successInk,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      surfaceTonal: Color.lerp(surfaceTonal, other.surfaceTonal, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      primaryTintInk: Color.lerp(primaryTintInk, other.primaryTintInk, t)!,
      amberBg: Color.lerp(amberBg, other.amberBg, t)!,
      amberInk: Color.lerp(amberInk, other.amberInk, t)!,
      amberBorder: Color.lerp(amberBorder, other.amberBorder, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerInk: Color.lerp(dangerInk, other.dangerInk, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successInk: Color.lerp(successInk, other.successInk, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
