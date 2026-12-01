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
import 'package:parkir_mana/utils/app_feedback.dart';
import 'package:parkir_mana/utils/formatters.dart';

enum QuickParkingPreset { mampir, basement, event }

class SaveParkingController extends GetxController {
  static const int customDurationCode = -1;
  static const int minCustomMinutes = 5;
  static const int maxCustomMinutes = 720;

  static const List<String> quickNoteSuggestions = [
    'B1',
    'B2',
    'Lantai 2',
    'Dekat Lift',
    'Outdoor',
    'Lapangan Konser',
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
  final pricingMode = ParkingSession.pricingProgressive.obs;
  final selectedDuration = 120.obs;
  final selectedQuickPreset = Rxn<QuickParkingPreset>();
  final customMinutes = 90.obs;
  final customDurationError = RxnString();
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
      if (args['pricingMode'] is String) {
        final mode = args['pricingMode'] as String;
        if (mode == ParkingSession.pricingFlat ||
            mode == ParkingSession.pricingProgressive) {
          pricingMode.value = mode;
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
      return customMinutes.value.clamp(minCustomMinutes, maxCustomMinutes);
    }
    return selectedDuration.value;
  }

  int get customHours => customMinutes.value ~/ 60;

  int get customRemainingMinutes => customMinutes.value % 60;

  String get formattedCustomDuration {
    final h = customHours;
    final m = customRemainingMinutes;
    if (h == 0) return '$m menit';
    if (m == 0) return '$h jam';
    return '$h jam $m menit';
  }

  String estimatedEndClockText({DateTime? referenceNow}) {
    final dur = effectiveDurationMinutes;
    if (dur <= 0) return '-';
    final base = referenceNow ?? DateTime.now();
    return AppFormatters.formatClock(base.add(Duration(minutes: dur)));
  }

  String get notificationPreviewText {
    if (selectedDuration.value == customDurationCode &&
        customDurationError.value != null) {
      return 'Perbaiki durasi kustom ($minCustomMinutes sampai $maxCustomMinutes menit) sebelum menyimpan.';
    }
    final dur = effectiveDurationMinutes;
    final rem = settings.reminderMinutes;
    if (dur <= 0) {
      return 'Tanpa timer: status parkir aktif tetap tampil di bilah notifikasi atas, tanpa pengingat waktu habis.';
    }
    final endClock = estimatedEndClockText();
    if (rem >= dur) {
      return 'Berakhir pukul $endClock. Status parkir aktif tampil di bilah atas, lalu notifikasi habis dikirim $dur menit lagi.';
    }
    return 'Berakhir pukul $endClock. Status aktif tampil di bilah atas, pengingat dikirim $rem menit sebelum habis.';
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final pickedPath = await _photoService.pickPhoto(source);
      if (pickedPath != null) {
        photoPath.value = pickedPath;
      }
    } catch (_) {
      AppFeedback.show(
        title: 'Gagal membuka foto',
        message:
            'Pastikan izin kamera atau galeri sudah diaktifkan. Foto juga boleh dilewati.',
        tone: AppFeedbackTone.error,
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
        AppFeedback.show(
          title: 'GPS belum terkunci',
          message: 'Pastikan GPS dan izin lokasi aktif, lalu coba lagi.',
          tone: AppFeedbackTone.warning,
        );
      }
    } finally {
      isRefreshingGps.value = false;
    }
  }

  void selectVehicle(String type) {
    vehicleType.value = type;
  }

  void selectPricingMode(String mode) {
    pricingMode.value = mode;
    selectedQuickPreset.value = null;
  }

  void applyQuickPreset(QuickParkingPreset preset) {
    selectedQuickPreset.value = preset;
    customDurationError.value = null;
    switch (preset) {
      case QuickParkingPreset.mampir:
        pricingMode.value = ParkingSession.pricingProgressive;
        selectedDuration.value = 30;
      case QuickParkingPreset.basement:
        pricingMode.value = ParkingSession.pricingProgressive;
        selectedDuration.value = 0;
        applyQuickNote('Basement');
      case QuickParkingPreset.event:
        pricingMode.value = ParkingSession.pricingFlat;
        selectedDuration.value = 0;
        applyQuickNote('Lapangan Konser');
    }
  }

  int get flatRateForSelectedVehicle => vehicleType.value == 'mobil'
      ? settings.eventCarFlatRate
      : settings.eventMotorFlatRate;

  int get firstHourRateForSelectedVehicle => vehicleType.value == 'mobil'
      ? settings.carFirstHourRate
      : settings.motorFirstHourRate;

  int get nextHourRateForSelectedVehicle => vehicleType.value == 'mobil'
      ? settings.carNextHourRate
      : settings.motorNextHourRate;

  void selectDuration(int durationCode) {
    selectedDuration.value = durationCode;
    selectedQuickPreset.value = null;
    customDurationError.value = null;
    if (durationCode == customDurationCode) {
      final safe = customMinutes.value.clamp(minCustomMinutes, maxCustomMinutes);
      customMinutes.value = safe;
      customDurationController.text = '$safe';
    }
  }

  void adjustCustomHours(int delta) {
    selectedDuration.value = customDurationCode;
    selectedQuickPreset.value = null;
    final next = (customMinutes.value + delta * 60)
        .clamp(minCustomMinutes, maxCustomMinutes);
    customMinutes.value = next;
    customDurationController.text = '$next';
    customDurationError.value = null;
  }

  void adjustCustomMinutes(int delta) {
    selectedDuration.value = customDurationCode;
    selectedQuickPreset.value = null;
    final next = (customMinutes.value + delta)
        .clamp(minCustomMinutes, maxCustomMinutes);
    customMinutes.value = next;
    customDurationController.text = '$next';
    customDurationError.value = null;
  }

  bool applyTargetEndTime(TimeOfDay picked, {DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    var target = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }

    final diffMinutes = target.difference(now).inMinutes;
    selectedDuration.value = customDurationCode;
    selectedQuickPreset.value = null;

    if (diffMinutes < minCustomMinutes) {
      customDurationError.value =
          'Pilih jam minimal $minCustomMinutes menit dari sekarang.';
      return false;
    }
    if (diffMinutes > maxCustomMinutes) {
      customDurationError.value =
          'Durasi kustom maksimal 12 jam (720 menit) dari sekarang.';
      return false;
    }

    customDurationError.value = null;
    customMinutes.value = diffMinutes;
    customDurationController.text = '$diffMinutes';
    return true;
  }

  bool updateCustomMinutes(String raw) {
    final trimmed = raw.trim();
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      customDurationError.value = 'Isi angka durasi dalam menit.';
      return false;
    }
    if (parsed < minCustomMinutes || parsed > maxCustomMinutes) {
      customDurationError.value =
          'Durasi harus antara $minCustomMinutes sampai $maxCustomMinutes menit.';
      return false;
    }
    customDurationError.value = null;
    customMinutes.value = parsed;
    return true;
  }

  void applyQuickNote(String tag) {
    final current = noteController.text.trim();
    String next;
    if (current.isEmpty) {
      next = tag;
    } else if (!current.toLowerCase().contains(tag.toLowerCase())) {
      next = '$current, $tag';
    } else {
      next = current;
    }
    if (next.length > 80) {
      next = next.substring(0, 80);
    }
    noteController.text = next;
    noteController.selection = TextSelection.fromPosition(
      TextPosition(offset: noteController.text.length),
    );
  }

  Future<void> submitParking() async {
    if (isSaving.value) return;

    if (selectedDuration.value == customDurationCode &&
        !updateCustomMinutes(customDurationController.text)) {
      return;
    }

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
        pricingMode: pricingMode.value,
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
      AppFeedback.show(
        title: 'Gagal menyimpan',
        message: 'Terjadi kesalahan saat menyimpan data parkir. Silakan coba lagi.',
        tone: AppFeedbackTone.error,
      );
    } finally {
      isSaving.value = false;
    }
  }
}
