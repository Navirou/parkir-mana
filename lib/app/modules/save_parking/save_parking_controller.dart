import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';

class SaveParkingController extends GetxController {
  static const int customDurationCode = -1;

  static const List<String> quickNoteSuggestions = [
    'B1',
    'B2',
    'Lantai 2',
    'Dekat Lift',
    'Outdoor',
  ];

  final StorageService _storage = Get.find<StorageService>();
  final PhotoService _photoService = Get.find<PhotoService>();
  final NotificationService _notificationService =
      Get.find<NotificationService>();
  final LocationService _locationService = Get.find<LocationService>();

  final noteController = TextEditingController();
  final customDurationController = TextEditingController(text: '90');

  final photoPath = RxnString();
  final vehicleType = 'motor'.obs;
  final selectedDuration = 120.obs;
  final customMinutes = 90.obs;
  final latitude = (-7.78288).obs;
  final longitude = 110.36708.obs;
  final hasLiveGps = false.obs;
  final isRefreshingGps = false.obs;
  final isSaving = false.obs;

  late AppSettings settings;

  @override
  void onInit() {
    super.onInit();
    settings = _storage.getSettings();
    selectedDuration.value = settings.defaultDurationMinutes;

    if (Get.isRegistered<AuthService>()) {
      final user = Get.find<AuthService>().currentUser.value;
      if (user != null) {
        vehicleType.value = user.defaultVehicle;
      }
    }

    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      if (args['latitude'] is num && args['longitude'] is num) {
        latitude.value = (args['latitude'] as num).toDouble();
        longitude.value = (args['longitude'] as num).toDouble();
        hasLiveGps.value = true;
      }
      if (args['durationMinutes'] is int) {
        selectedDuration.value = args['durationMinutes'] as int;
      }
      if (args['vehicleType'] is String) {
        final v = args['vehicleType'] as String;
        if (v == 'motor' || v == 'mobil') {
          vehicleType.value = v;
        }
      }
      if (args['presetNote'] is String) {
        final preset = (args['presetNote'] as String).trim();
        if (preset.isNotEmpty) {
          noteController.text = preset;
        }
      }
    }
  }

  @override
  void onClose() {
    noteController.dispose();
    customDurationController.dispose();
    super.onClose();
  }

  int get effectiveDurationMinutes {
    if (selectedDuration.value == customDurationCode) {
      return customMinutes.value.clamp(5, 720);
    }
    return selectedDuration.value;
  }

  String get notificationPreviewText {
    final dur = effectiveDurationMinutes;
    final rem = settings.reminderMinutes;
    if (dur <= 0) {
      return 'Tanpa timer: tidak ada notifikasi pengingat yang dijadwalkan.';
    }
    if (rem >= dur) {
      return 'Notifikasi dikirim saat waktu parkir habis ($dur menit lagi). Pengingat awal dilewati karena durasi lebih singkat.';
    }
    return 'Pengingat awal dijadwalkan $rem menit sebelum habis dan saat waktu habis ($dur menit dari sekarang).';
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final pickedPath = await _photoService.pickPhoto(source);
      if (pickedPath != null) {
        photoPath.value = pickedPath;
      }
    } catch (_) {
      Get.snackbar(
        'Gagal membuka foto',
        'Pastikan izin kamera atau galeri sudah diaktifkan. Foto juga boleh dilewati.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    }
  }

  void removePhoto() {
    photoPath.value = null;
  }

  Future<void> refreshGpsLocation() async {
    if (isRefreshingGps.value) return;
    isRefreshingGps.value = true;
    try {
      final result = await _locationService.getCurrentLocation();
      if (result.isSuccess) {
        latitude.value = result.position!.latitude;
        longitude.value = result.position!.longitude;
        hasLiveGps.value = true;
      } else {
        Get.snackbar(
          'GPS belum terkunci',
          'Pastikan GPS dan izin lokasi aktif, lalu coba lagi.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(14),
        );
      }
    } finally {
      isRefreshingGps.value = false;
    }
  }

  void selectVehicle(String type) {
    vehicleType.value = type;
  }

  void selectDuration(int durationCode) {
    selectedDuration.value = durationCode;
  }

  void updateCustomMinutes(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed != null && parsed > 0) {
      customMinutes.value = parsed.clamp(5, 720);
    }
  }

  void applyQuickNote(String tag) {
    final current = noteController.text.trim();
    if (current.isEmpty) {
      noteController.text = tag;
    } else if (!current.toLowerCase().contains(tag.toLowerCase())) {
      noteController.text = '$current, $tag';
    }
    noteController.selection = TextSelection.fromPosition(
      TextPosition(offset: noteController.text.length),
    );
  }

  Future<void> submitParking() async {
    if (isSaving.value) return;

    final existing = _storage.getActiveParking();
    if (existing != null) {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Ganti sesi parkir aktif?'),
          content: const Text(
            'Saat ini masih ada sesi parkir yang berjalan. Menyimpan lokasi baru akan mengganti sesi dan menghapus foto parkir lama.',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Ganti Parkir'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await _notificationService.cancelSessionNotifications(existing.id);
      await _photoService.deletePhoto(existing.photoPath);
    }

    isSaving.value = true;
    try {
      final now = DateTime.now();
      final id = now.millisecondsSinceEpoch.toString();

      String? savedPhotoPath;
      if (photoPath.value != null) {
        savedPhotoPath = await _photoService.savePhotoLocally(
          sourcePath: photoPath.value!,
          sessionId: id,
        );
      }

      final durMinutes = effectiveDurationMinutes;
      final endAt = durMinutes > 0
          ? now.add(Duration(minutes: durMinutes))
          : null;
      final trimmedNote = noteController.text.trim();

      final session = ParkingSession(
        id: id,
        latitude: latitude.value,
        longitude: longitude.value,
        photoPath: savedPhotoPath,
        note: trimmedNote.isEmpty ? null : trimmedNote,
        vehicleType: vehicleType.value,
        startAt: now,
        endAt: endAt,
        reminderMinutes: settings.reminderMinutes,
        status: 'active',
      );

      await _storage.saveActiveParking(session);
      final notificationPermitted =
          await _notificationService.scheduleParkingNotifications(session);

      Get.back(
        result: {
          'session': session,
          'notificationPermitted': notificationPermitted,
        },
      );
    } catch (_) {
      Get.snackbar(
        'Gagal menyimpan',
        'Terjadi kesalahan saat menyimpan data parkir. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    } finally {
      isSaving.value = false;
    }
  }
}
