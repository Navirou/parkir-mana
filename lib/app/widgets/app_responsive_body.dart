import 'package:flutter/material.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';

/// Centers and constrains screen content on tablets and landscape viewports
/// while staying edge-to-edge on standard phones (R-03).
class AppResponsiveBody extends StatelessWidget {
  const AppResponsiveBody({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Clean typographic section header without decorative side bars.
class SectionSignageHeader extends StatelessWidget {
  const SectionSignageHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    final titleWidget = Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        color: theme.colorScheme.onSurface,
      ),
    );

    if (trailing == null) {
      return titleWidget;
    }

    final styledTrailing = DefaultTextStyle.merge(
      style: TextStyle(color: semantic.primaryTintInk),
      child: trailing!,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledBody = MediaQuery.textScalerOf(context).scale(14);
        final useStacked = constraints.maxWidth < 260 || scaledBody >= 22;

        final headerRow = Row(
          children: [
            Expanded(child: titleWidget),
            if (!useStacked) ...[
              const SizedBox(width: AppSpacing.sm),
              styledTrailing,
            ],
          ],
        );

        if (!useStacked) return headerRow;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            headerRow,
            const SizedBox(height: AppSpacing.xs),
            styledTrailing,
          ],
        );
      },
    );
  }
}

/// Miniature municipal plate tag for vehicle plate numbers (tabular, high contrast).
class VehiclePlateBadge extends StatelessWidget {
  const VehiclePlateBadge({
    super.key,
    required this.plateNumber,
    this.onDarkHeader = false,
  });

  final String plateNumber;
  final bool onDarkHeader;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = onDarkHeader
        ? AppColors.scrimBadgeBg
        : (isDark ? AppColors.plateBgDark : AppColors.plateBgLight);
    final fg = onDarkHeader
        ? AppColors.signageHeaderInk
        : (isDark ? AppColors.plateInkDark : AppColors.plateInkLight);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
        border: Border.all(
          color: onDarkHeader
              ? AppColors.signageHeaderBorder
              : fg.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      child: Text(
        plateNumber,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
