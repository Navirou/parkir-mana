import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/utils/formatters.dart';

class NavMapController extends GetxController {
  final LocationService _locationService = Get.find<LocationService>();
  final StorageService _storage = Get.find<StorageService>();

  final MapController mapController = MapController();

  final userPosition = Rxn<LatLng>();
  final distanceMeters = RxnDouble();
  final bearingDegrees = RxnDouble();
  final isTracking = false.obs;
  final locationError = RxnString();
  final hasTileError = false.obs;
  final currentZoom = 17.5.obs;

  late final ParkingSession session;
  StreamSubscription<Position>? _positionSub;
  bool _hasFittedInitialBounds = false;

  LatLng get vehicleLatLng => LatLng(session.latitude, session.longitude);

  bool get isNearby =>
      distanceMeters.value != null &&
      _locationService.isNearby(distanceMeters.value!);

  String get formattedDistance {
    if (distanceMeters.value != null) {
      return AppFormatters.formatDistance(distanceMeters.value!);
    }
    if (locationError.value != null) {
      return 'GPS nonaktif';
    }
    return 'Mencari...';
  }

  String get bearingDescription {
    if (locationError.value != null) {
      return 'Aktifkan GPS untuk melihat jarak dan arah';
    }
    final deg = bearingDegrees.value;
    if (deg == null) return 'Mencari arah kendaraan...';
    final cardinal = AppFormatters.bearingToCardinal(deg);
    return '$cardinal (${deg.round()}°)';
  }

  void markTileError() {
    if (!hasTileError.value) {
      hasTileError.value = true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is ParkingSession) {
      session = arg;
    } else {
      session = _storage.getActiveParking() ??
          ParkingSession(
            id: 'fallback',
            latitude: -7.78288,
            longitude: 110.36708,
            startAt: DateTime.now(),
          );
    }
    startTracking();
  }

  @override
  void onClose() {
    _positionSub?.cancel();
    _positionSub = null;
    isTracking.value = false;
    mapController.dispose();
    super.onClose();
  }

  Future<void> startTracking() async {
    await _positionSub?.cancel();
    _positionSub = null;
    hasTileError.value = false;

    final status = await _locationService.ensurePermission();
    if (status != LocationReadinessStatus.ready) {
      isTracking.value = false;
      locationError.value = status == LocationReadinessStatus.serviceDisabled
          ? 'GPS mati. Aktifkan layanan lokasi untuk melacak jarak.'
          : 'Izin lokasi ditolak. Aktifkan di pengaturan aplikasi.';
      return;
    }

    locationError.value = null;
    isTracking.value = true;

    final initial = await _locationService.getCurrentLocation(
      timeLimit: const Duration(seconds: 10),
    );
    if (isClosed) return;
    if (initial.isSuccess) {
      _applyPosition(initial.position!);
    }

    _positionSub = _locationService
        .getPositionStream(
          distanceFilter: LocationService.defaultDistanceFilterMeters,
        )
        .listen(
          _applyPosition,
          onError: (_) {
            if (isClosed) return;
            isTracking.value = false;
            locationError.value = 'Pelacakan GPS terhenti sementara.';
          },
        );
  }

  void _applyPosition(Position pos) {
    final point = LatLng(pos.latitude, pos.longitude);
    userPosition.value = point;

    distanceMeters.value = _locationService.distanceBetween(
      startLat: pos.latitude,
      startLon: pos.longitude,
      endLat: session.latitude,
      endLon: session.longitude,
    );
    bearingDegrees.value = _locationService.bearingBetween(
      startLat: pos.latitude,
      startLon: pos.longitude,
      endLat: session.latitude,
      endLon: session.longitude,
    );

    if (!_hasFittedInitialBounds) {
      _hasFittedInitialBounds = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!isClosed) recenterMarkers();
      });
    }
  }

  void zoomIn() {
    final next = (currentZoom.value + 1).clamp(3.0, 19.0);
    currentZoom.value = next;
    try {
      mapController.move(mapController.camera.center, next);
    } catch (_) {}
  }

  void zoomOut() {
    final next = (currentZoom.value - 1).clamp(3.0, 19.0);
    currentZoom.value = next;
    try {
      mapController.move(mapController.camera.center, next);
    } catch (_) {}
  }

  void recenterMarkers() {
    final user = userPosition.value;
    try {
      if (user == null ||
          (user.latitude == vehicleLatLng.latitude &&
              user.longitude == vehicleLatLng.longitude)) {
        mapController.move(vehicleLatLng, 17.5);
        return;
      }
      final bounds = LatLngBounds.fromPoints([user, vehicleLatLng]);
      mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(56, 96, 56, 48),
          maxZoom: 18.0,
        ),
      );
    } catch (_) {}
  }

  Future<void> openLocationOrAppSettings() async {
    final status = await _locationService.ensurePermission();
    if (status == LocationReadinessStatus.serviceDisabled) {
      await _locationService.openLocationSettings();
    } else {
      await _locationService.openAppSettings();
    }
  }

  void openPhotoViewer() {
    if (!session.hasPhoto) return;
    Get.toNamed(
      AppRoutes.photo,
      arguments: {
        'photoPath': session.photoPath,
        'note': session.note,
        'subtitle':
            'Disimpan pukul ${AppFormatters.formatClock(session.startAt)}',
        'heroTag': 'parking-photo-${session.id}',
      },
    );
  }

  Future<void> finishParkingFromMap() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Sudah mengambil kendaraan?'),
        content: const Text(
          'Sesi parkir akan dipindahkan ke Riwayat dan pelacakan peta ditutup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Selesaikan Parkir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().finishParking();
    }
    Get.back();
  }
}
