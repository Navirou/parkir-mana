import 'package:flutter/material.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';

/// iOS Liquid Glass inspired parking signage mark: translucent layered squircle
/// with top-left specular sheen, refractive glass rim, crisp "P" glyph, and
/// signal amber location pin. Adapts between daylight cobalt glass and dark
/// smoked obsidian glass. Excluded from screen readers so "P, ParkirMana" is
/// not announced twice.
class BrandSign extends StatelessWidget {
  const BrandSign({
    super.key,
    this.size = 32,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outerRadius = size * 0.28;
    final pinSize = (size * 0.145).clamp(4.2, 11.0);
    final pinOffset = (size * 0.16).clamp(4.5, 13.0);

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(outerRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.52, 1.0],
            colors: isDark
                ? const [
                    AppColors.glassIconDarkTop,
                    AppColors.glassIconDarkMid,
                    AppColors.glassIconDarkBottom,
                  ]
                : const [
                    AppColors.glassIconLightTop,
                    AppColors.glassIconLightMid,
                    AppColors.glassIconLightBottom,
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? AppColors.glassIconShadowDark
                  : AppColors.glassIconShadowLight,
              blurRadius: (size * 0.30).clamp(6.0, 24.0),
              offset: Offset(0, (size * 0.12).clamp(2.5, 9.0)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(outerRadius),
          child: CustomPaint(
            painter: _LiquidGlassIconPainter(
              radius: outerRadius,
              isDark: isDark,
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    'P',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.glassIconGlyphDark
                          : AppColors.glassIconGlyphLight,
                      fontSize: size * 0.54,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      shadows: [
                        Shadow(
                          color: AppColors.glassIconGlyphShadow,
                          blurRadius: (size * 0.10).clamp(2.0, 8.0),
                          offset: Offset(0, (size * 0.04).clamp(1.0, 3.0)),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: pinOffset,
                  bottom: pinOffset,
                  child: Container(
                    width: pinSize,
                    height: pinSize,
                    decoration: BoxDecoration(
                      color: AppColors.signageSignalAmber,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.glassIconGlyphLight
                            .withValues(alpha: 0.72),
                        width: (size * 0.025).clamp(0.8, 1.8),
                      ),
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

class _LiquidGlassIconPainter extends CustomPainter {
  const _LiquidGlassIconPainter({
    required this.radius,
    required this.isDark,
  });

  final double radius;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Curved upper-left Liquid Glass specular reflection arc
    final sheenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.34)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.56,
        0,
        size.height * 0.44,
      )
      ..close();

    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.55, 1.0],
        colors: isDark
            ? const [
                AppColors.glassIconSheenDarkTop,
                AppColors.glassIconSheenDarkMid,
                AppColors.glassIconSheenClear,
              ]
            : const [
                AppColors.glassIconSheenLightTop,
                AppColors.glassIconSheenLightMid,
                AppColors.glassIconSheenClear,
              ],
      ).createShader(rect);
    canvas.drawPath(sheenPath, sheenPaint);

    // 2. Subtle inner glass lens frame
    final innerInset = (size.width * 0.095).clamp(2.2, 6.5);
    final innerRect = rect.deflate(innerInset);
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular((radius - innerInset * 0.65).clamp(2.0, 20.0)),
    );
    final innerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.width * 0.028).clamp(0.9, 1.8)
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                AppColors.glassIconRimDarkStart,
                AppColors.glassIconRimDarkMid,
                AppColors.glassIconRimDarkEnd,
              ]
            : const [
                AppColors.glassIconRimLightStart,
                AppColors.glassIconRimLightMid,
                AppColors.glassIconRimLightEnd,
              ],
      ).createShader(innerRect);
    canvas.drawRRect(innerRRect, innerRimPaint);

    // 3. Outer specular glass edge refraction rim
    final outerStroke = (size.width * 0.036).clamp(1.1, 2.2);
    final outerRRect = RRect.fromRectAndRadius(
      rect.deflate(outerStroke * 0.5),
      Radius.circular((radius - outerStroke * 0.5).clamp(2.0, 24.0)),
    );
    final outerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStroke
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                AppColors.glassIconRimDarkStart,
                AppColors.glassIconRimDarkMid,
                AppColors.glassIconRimDarkEnd,
              ]
            : const [
                AppColors.glassIconRimLightStart,
                AppColors.glassIconRimLightMid,
                AppColors.glassIconRimLightEnd,
              ],
      ).createShader(rect);
    canvas.drawRRect(outerRRect, outerRimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassIconPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.isDark != isDark;
}
