import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/safe_local_image.dart';

class PhotoViewerView extends StatefulWidget {
  const PhotoViewerView({super.key});

  @override
  State<PhotoViewerView> createState() => _PhotoViewerViewState();
}

class _PhotoViewerViewState extends State<PhotoViewerView> {
  static const double _minScale = 1.0;
  static const double _maxScale = 4.0;

  final TransformationController _transformController =
      TransformationController();
  double _currentScale = _minScale;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _setScale(double nextScale) {
    final clamped = nextScale.clamp(_minScale, _maxScale);
    setState(() {
      _currentScale = clamped;
      if (clamped <= _minScale + 0.01) {
        _currentScale = _minScale;
        _transformController.value = Matrix4.identity();
      } else {
        _transformController.value = Matrix4.diagonal3Values(
          clamped,
          clamped,
          1.0,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final photoPath = args['photoPath'] as String?;
    final note = (args['note'] as String?)?.trim();
    final subtitle = args['subtitle'] as String?;
    final heroTag = (args['heroTag'] as String?) ?? 'parking-photo';

    final fileExists =
        photoPath != null && photoPath.isNotEmpty && File(photoPath).existsSync();
    final canZoomOut = _currentScale > _minScale + 0.01;
    final canZoomIn = _currentScale < _maxScale - 0.01;
    final titleText =
        (note != null && note.isNotEmpty) ? note : 'Foto lokasi parkir';

    return Scaffold(
      backgroundColor: AppColors.photoCanvas,
      body: Stack(
        children: [
          Positioned.fill(
            child: fileExists
                ? InteractiveViewer(
                    transformationController: _transformController,
                    minScale: _minScale,
                    maxScale: _maxScale,
                    onInteractionEnd: (_) {
                      final scale =
                          _transformController.value.getMaxScaleOnAxis();
                      if (scale != _currentScale) {
                        setState(
                          () => _currentScale = scale.clamp(_minScale, _maxScale),
                        );
                      }
                    },
                    child: Center(
                      child: Hero(
                        tag: heroTag,
                        child: SafeLocalImage(
                          path: photoPath,
                          semanticLabel: 'Foto layar penuh: $titleText',
                          fit: BoxFit.contain,
                          fallbackIconSize: 48,
                          darkFallback: true,
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.broken_image_rounded,
                            size: 48,
                            color: AppColors.photoMutedIcon,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'File foto tidak ditemukan di perangkat',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.scrimInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // Top bar with solid-backed contrast scrim (>= 80% across entire text area: R-25)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.78, 1.0],
                  colors: [
                    AppColors.scrimBarStrong,
                    AppColors.scrimTextSafe,
                    AppColors.scrimBarTransparent,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 16, 22),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: Get.back,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.scrimInk,
                        ),
                        tooltip: 'Kembali',
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: AppColors.scrimInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (subtitle != null && subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.scrimInkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom zoom controls with >= 80% scrim, overflow protection, and bound disabled states
          if (fileExists)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: [0.0, 0.78, 1.0],
                    colors: [
                      AppColors.scrimBarStrong,
                      AppColors.scrimTextSafe,
                      AppColors.scrimBarTransparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Cubit atau geser foto untuk zoom',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.scrimInkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.scrimControlBg,
                            borderRadius: AppRadii.brPill,
                            border: Border.all(
                              color: AppColors.scrimControlBorder,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: canZoomOut
                                    ? () => _setScale(_currentScale - 0.5)
                                    : null,
                                icon: Icon(
                                  Icons.remove_rounded,
                                  color: canZoomOut
                                      ? AppColors.scrimInk
                                      : AppColors.photoDisabledIcon,
                                  size: 20,
                                ),
                                tooltip: 'Perkecil',
                              ),
                              Tooltip(
                                message: canZoomOut
                                    ? 'Reset zoom ke 100%'
                                    : 'Ukuran normal 100%',
                                child: InkWell(
                                  onTap: canZoomOut
                                      ? () => _setScale(_minScale)
                                      : null,
                                  borderRadius: AppRadii.brXs,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: 46,
                                      minHeight: AppBreakpoints.minTouchTarget,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${(_currentScale * 100).round()}%',
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: AppColors.scrimInk,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: canZoomIn
                                    ? () => _setScale(_currentScale + 0.5)
                                    : null,
                                icon: Icon(
                                  Icons.add_rounded,
                                  color: canZoomIn
                                      ? AppColors.scrimInk
                                      : AppColors.photoDisabledIcon,
                                  size: 20,
                                ),
                                tooltip: 'Perbesar',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
