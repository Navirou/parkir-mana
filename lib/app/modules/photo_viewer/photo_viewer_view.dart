import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PhotoViewerView extends StatefulWidget {
  const PhotoViewerView({super.key});

  @override
  State<PhotoViewerView> createState() => _PhotoViewerViewState();
}

class _PhotoViewerViewState extends State<PhotoViewerView> {
  final TransformationController _transformController =
      TransformationController();
  double _currentScale = 1.0;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _setScale(double nextScale) {
    final clamped = nextScale.clamp(1.0, 4.0);
    setState(() {
      _currentScale = clamped;
      if (clamped == 1.0) {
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
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final photoPath = args['photoPath'] as String?;
    final note = (args['note'] as String?)?.trim();
    final subtitle = args['subtitle'] as String?;
    final heroTag = (args['heroTag'] as String?) ?? 'parking-photo';

    final fileExists =
        photoPath != null && photoPath.isNotEmpty && File(photoPath).existsSync();

    return Scaffold(
      backgroundColor: const Color(0xFF080B10),
      body: Stack(
        children: [
          Positioned.fill(
            child: fileExists
                ? InteractiveViewer(
                    transformationController: _transformController,
                    minScale: 1.0,
                    maxScale: 4.0,
                    onInteractionEnd: (_) {
                      final scale = _transformController.value.getMaxScaleOnAxis();
                      if (scale != _currentScale) {
                        setState(() => _currentScale = scale.clamp(1.0, 4.0));
                      }
                    },
                    child: Center(
                      child: Hero(
                        tag: heroTag,
                        child: Image.file(
                          File(photoPath),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  )
                : const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.broken_image_outlined,
                            size: 48,
                            color: Color(0xFF94A3B8),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'File foto tidak ditemukan di perangkat',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFF1F5F9),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // Top bar with dark contrast scrim
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xE0080B10),
                    Color(0x00080B10),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 16, 14),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: Get.back,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        tooltip: 'Kembali',
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (note != null && note.isNotEmpty)
                                  ? note
                                  : 'Foto lokasi parkir',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (subtitle != null && subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12,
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

          // Bottom zoom controls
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
                    colors: [
                      Color(0xEB080B10),
                      Color(0x00080B10),
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Cubit atau geser foto untuk zoom',
                          style: TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 12,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xE6171F2C),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _setScale(_currentScale - 0.5),
                                icon: const Icon(
                                  Icons.remove_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                tooltip: 'Perkecil',
                              ),
                              SizedBox(
                                width: 46,
                                child: Text(
                                  '${(_currentScale * 100).round()}%',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFF1F5F9),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _setScale(_currentScale + 0.5),
                                icon: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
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
