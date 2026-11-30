import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoStorageSummary {
  const PhotoStorageSummary({
    required this.photoCount,
    required this.totalBytes,
  });

  final int photoCount;
  final int totalBytes;
}

class PhotoService extends GetxService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickPhoto(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1080,
    );
    return picked?.path;
  }

  Future<String> savePhotoLocally({
    required String sourcePath,
    required String sessionId,
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${appDir.path}/parking_photos');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    final targetPath = '${photosDir.path}/$sessionId.jpg';
    final sourceFile = File(sourcePath);

    if (sourceFile.path == targetPath) {
      return targetPath;
    }

    final copied = await sourceFile.copy(targetPath);
    return copied.path;
  }

  Future<void> deletePhoto(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  bool photoExists(String? path) {
    if (path == null || path.isEmpty) return false;
    return File(path).existsSync();
  }

  Future<int?> getPhotoSizeBytes(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      return await file.length();
    } catch (_) {
      return null;
    }
  }

  Future<PhotoStorageSummary> getStorageSummary() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${appDir.path}/parking_photos');
      if (!await photosDir.exists()) {
        return const PhotoStorageSummary(photoCount: 0, totalBytes: 0);
      }

      var count = 0;
      var totalBytes = 0;
      await for (final entity in photosDir.list(followLinks: false)) {
        if (entity is File) {
          count += 1;
          totalBytes += await entity.length();
        }
      }
      return PhotoStorageSummary(photoCount: count, totalBytes: totalBytes);
    } catch (_) {
      return const PhotoStorageSummary(photoCount: 0, totalBytes: 0);
    }
  }
}
