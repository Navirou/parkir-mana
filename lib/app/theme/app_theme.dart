import 'package:flutter/material.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightPrimaryOn,
          primaryContainer: AppColors.lightPrimaryTint,
          onPrimaryContainer: AppColors.lightPrimaryTintInk,
          secondary: AppColors.lightPrimaryTintInk,
          onSecondary: AppColors.lightPrimaryOn,
          secondaryContainer: AppColors.lightPrimaryTint,
          onSecondaryContainer: AppColors.lightPrimaryTintInk,
          surface: AppColors.lightSurface,
          onSurface: AppColors.lightInk,
          onSurfaceVariant: AppColors.lightInkMuted,
          inverseSurface: AppColors.lightInk,
          onInverseSurface: AppColors.lightSurface,
          outline: AppColors.lightBorderStrong,
          outlineVariant: AppColors.lightBorder,
          error: AppColors.lightDanger,
          onError: AppColors.lightDangerOn,
          errorContainer: AppColors.lightDangerBg,
          onErrorContainer: AppColors.lightDangerInk,
        ),
        scaffoldBg: AppColors.lightBg,
        semantic: AppSemanticColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkPrimaryOn,
          primaryContainer: AppColors.darkPrimaryTint,
          onPrimaryContainer: AppColors.darkPrimaryTintInk,
          secondary: AppColors.darkPrimaryTintInk,
          onSecondary: AppColors.darkPrimaryOn,
          secondaryContainer: AppColors.darkPrimaryTint,
          onSecondaryContainer: AppColors.darkPrimaryTintInk,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkInk,
          onSurfaceVariant: AppColors.darkInkMuted,
          inverseSurface: AppColors.darkInk,
          onInverseSurface: AppColors.darkBg,
          outline: AppColors.darkBorderStrong,
          outlineVariant: AppColors.darkBorder,
          error: AppColors.darkDanger,
          onError: AppColors.darkDangerOn,
          errorContainer: AppColors.darkDangerBg,
          onErrorContainer: AppColors.darkDangerInk,
        ),
        scaffoldBg: AppColors.darkBg,
        semantic: AppSemanticColors.dark,
      );

  static TextTheme _buildTextTheme(ColorScheme scheme, AppSemanticColors sem) {
    return TextTheme(
      displayMedium: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w900,
        letterSpacing: -1.1,
        height: 1.06,
        color: scheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.85,
        height: 1.12,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.16,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.35,
        height: 1.24,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.35,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.42,
        color: sem.inkMuted,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.05,
        height: 1.2,
        color: scheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.2,
        color: sem.inkMuted,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required AppSemanticColors semantic,
  }) {
    final textTheme = _buildTextTheme(colorScheme, semantic);
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      focusColor: colorScheme.primary.withValues(alpha: 0.16),
      hoverColor: colorScheme.primary.withValues(alpha: 0.08),
      extensions: [semantic],
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.35,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.brLg,
          side: BorderSide(color: semantic.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.brMd,
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: semantic.border, width: 1.2),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.brMd,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppBreakpoints.minTouchTarget,
            AppBreakpoints.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.brSm,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppBreakpoints.minTouchTarget,
            AppBreakpoints.minTouchTarget,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: semantic.inkMuted, fontSize: 14),
        floatingLabelStyle: TextStyle(
          color: colorScheme.primary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: TextStyle(color: semantic.inkMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: semantic.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: semantic.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        showCheckmark: false,
        selectedColor: semantic.primaryTint,
        backgroundColor: colorScheme.surface,
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: colorScheme.primary, width: 1.5);
          }
          return BorderSide(color: semantic.border, width: 1);
        }),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.brSm,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: semantic.primaryTintInk,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: colorScheme.surface,
        elevation: 0,
        indicatorColor: semantic.primaryTint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? semantic.primaryTintInk : semantic.inkMuted,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? semantic.primaryTintInk : semantic.inkMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: semantic.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.brSm),
      ),
    );
  }
}
