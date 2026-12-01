import 'dart:io';

import 'package:flutter/material.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';

/// Displays a local parking photo file with graceful fallback when the file is
/// unreadable or corrupted (R-27) and an accessible semantic label (R-39).
class SafeLocalImage extends StatelessWidget {
  const SafeLocalImage({
    super.key,
    required this.path,
    required this.semanticLabel,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIconSize = 24,
    this.darkFallback = false,
  });

  final String path;
  final String semanticLabel;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double fallbackIconSize;
  final bool darkFallback;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: darkFallback ? AppColors.photoCanvas : semantic.surfaceTonal,
        alignment: Alignment.center,
        child: Icon(
          Icons.broken_image_rounded,
          size: fallbackIconSize,
          color: darkFallback ? AppColors.photoMutedIcon : semantic.inkMuted,
        ),
      ),
    );
  }
}
