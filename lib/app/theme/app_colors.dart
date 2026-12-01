import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light Mode: Crisp Daylight Mobility Signage
  static const lightBg = Color(0xFFF1F4F9);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceTonal = Color(0xFFE5ECF7);
  static const lightSurfaceSubtle = Color(0xFFECF1F8);
  static const lightBorder = Color(0xFFDCE3EE);
  // Slate 500: >= 4.4:1 contrast on light surfaces (WCAG 1.4.11 non-text PASS)
  static const lightBorderStrong = Color(0xFF64748B);
  static const lightInk = Color(0xFF0B1526);
  static const lightInkMuted = Color(0xFF4B5B73);
  static const lightPrimary = Color(0xFF155DFC);
  static const lightPrimaryOn = Color(0xFFFFFFFF);
  static const lightPrimaryTint = Color(0xFFEBF2FF);
  static const lightPrimaryTintInk = Color(0xFF0F3FA8);

  static const lightAmberBg = Color(0xFFFEF3C7);
  static const lightAmberInk = Color(0xFF92400E);
  // Amber 700: >= 4.1:1 contrast on light surface/tonal (WCAG 1.4.11 PASS)
  static const lightAmberBorder = Color(0xFFB45309);

  static const lightDanger = Color(0xFFB91C1C);
  static const lightDangerOn = Color(0xFFFFFFFF);
  static const lightDangerBg = Color(0xFFFEE2E2);
  static const lightDangerInk = Color(0xFF991B1B);

  static const lightSuccess = Color(0xFF15803D);
  static const lightSuccessBg = Color(0xFFDCFCE7);
  static const lightSuccessInk = Color(0xFF166534);

  // Dark Mode: Obsidian Basement Garage
  static const darkBg = Color(0xFF090D14);
  static const darkSurface = Color(0xFF121A27);
  static const darkSurfaceTonal = Color(0xFF1C273B);
  static const darkSurfaceSubtle = Color(0xFF101723);
  static const darkBorder = Color(0xFF233047);
  static const darkBorderStrong = Color(0xFF64748B);
  static const darkInk = Color(0xFFF3F6FC);
  static const darkInkMuted = Color(0xFF94A6C2);
  static const darkPrimary = Color(0xFF5EA2FF);
  static const darkPrimaryOn = Color(0xFF051329);
  static const darkPrimaryTint = Color(0xFF1B2B45);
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

  // Shared Media Overlay, Scrim, & Map Tokens (eliminates hardcoded UI literals)
  static const photoCanvas = Color(0xFF080B10);
  static const photoMutedIcon = Color(0xFF94A3B8);
  static const photoDisabledIcon = Color(0xFF64748B);
  static const scrimTransparent = Color(0x00080C12);
  static const scrimTopSoft = Color(0x33080C12);
  // >= 80% opacity over white ensures >= 8.9:1 text contrast (WCAG AA PASS)
  static const scrimTextSafe = Color(0xCC080C12);
  static const scrimBottomStrong = Color(0xF2080C12);
  static const scrimBarStrong = Color(0xEB080B10);
  static const scrimBarTransparent = Color(0x00080B10);
  static const scrimBadgeBg = Color(0xE60F1926);
  static const scrimControlBg = Color(0xEB171F2C);
  static const scrimControlBorder = Color(0x47FFFFFF);
  static const scrimInk = Color(0xFFFFFFFF);
  static const scrimInkMuted = Color(0xFFE2E8F0);
  static const scrimSuccessDot = Color(0xFF4ADE80);

  static const mapMarkerBorder = Color(0xFFFFFFFF);
  static const mapMarkerShadow = Color(0x400F1926);
  static const mapPanelShadow = Color(0x140F1926);

  // Sculpted signage depth & driver identity accents
  static const heroCardShadowLight = Color(0x160F3FA8);
  static const heroCardShadowDark = Color(0x52020617);
  static const signageHeaderLight = Color(0xFFFFFFFF);
  static const signageHeaderLightEnd = Color(0xFFE3EEFF);
  static const signageHeaderLightBorder = Color(0xFFC7DAFA);
  static const signageHeaderLightStripe = Color(0x14155DFC);
  static const signageHeaderDark = Color(0xFF0F1E36);
  static const signageHeaderDarkEnd = Color(0xFF193054);
  static const signageHeaderStripe = Color(0x12FFFFFF);
  static const signageHeaderInk = Color(0xFFFFFFFF);
  static const signageHeaderMuted = Color(0xFFBFDBFE);
  static const signageHeaderBorder = Color(0x33FFFFFF);
  static const signageSignalAmber = Color(0xFFFBBF24);
  static const plateBgLight = Color(0xFF0F1926);
  static const plateInkLight = Color(0xFFFFFFFF);
  static const plateBgDark = Color(0xFFE2E8F0);
  static const plateInkDark = Color(0xFF0F1926);

  // iOS Liquid Glass Brand Icon tokens (light luminous cobalt & dark smoked glass)
  static const glassIconLightTop = Color(0xFF52A5FF);
  static const glassIconLightMid = Color(0xFF155DFC);
  static const glassIconLightBottom = Color(0xFF0B3AA8);
  static const glassIconDarkTop = Color(0xFF1F3D6E);
  static const glassIconDarkMid = Color(0xFF102344);
  static const glassIconDarkBottom = Color(0xFF091428);
  static const glassIconSheenLightTop = Color(0x88FFFFFF);
  static const glassIconSheenLightMid = Color(0x1EFFFFFF);
  static const glassIconSheenDarkTop = Color(0x52BAE6FD);
  static const glassIconSheenDarkMid = Color(0x1260A5FA);
  static const glassIconSheenClear = Color(0x00FFFFFF);
  static const glassIconRimLightStart = Color(0xD9FFFFFF);
  static const glassIconRimLightMid = Color(0x45FFFFFF);
  static const glassIconRimLightEnd = Color(0x8093C5FD);
  static const glassIconRimDarkStart = Color(0x99E0F2FE);
  static const glassIconRimDarkMid = Color(0x2860A5FA);
  static const glassIconRimDarkEnd = Color(0x6693C5FD);
  static const glassIconShadowLight = Color(0x3D155DFC);
  static const glassIconShadowDark = Color(0x66020617);
  static const glassIconGlyphLight = Color(0xFFFFFFFF);
  static const glassIconGlyphDark = Color(0xFFEFF6FF);
  static const glassIconGlyphShadow = Color(0x40071B3D);
  static const splashHaloLight = Color(0x24155DFC);
  static const splashHaloDark = Color(0x2E5EA2FF);

  /// Dark basement matrix for OpenStreetMap raster tiles in Dark Mode:
  /// inverts brightness while preserving cool basement blue-slate legibility.
  static const ColorFilter darkMapTileFilter = ColorFilter.matrix(<double>[
    -0.82, 0, 0, 0, 224,
    0, -0.82, 0, 0, 228,
    0, 0, -0.78, 0, 236,
    0, 0, 0, 1, 0,
  ]);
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
