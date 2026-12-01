import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

enum LocationReadinessStatus {
  ready,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  failed,
}

class LocationFetchResult {
  const LocationFetchResult({
    required this.status,
    this.position,
  });

  final LocationReadinessStatus status;
  final Position? position;

  bool get isSuccess =>
      status == LocationReadinessStatus.ready && position != null;
}

class LocationService extends GetxService {
  static const double nearbyThresholdMeters = 15.0;
  static const int defaultDistanceFilterMeters = 5;

  Future<LocationReadinessStatus> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationReadinessStatus.serviceDisabled;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return LocationReadinessStatus.permissionDenied;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationReadinessStatus.permissionDeniedForever;
    }

    return LocationReadinessStatus.ready;
  }

  Future<LocationFetchResult> getCurrentLocation({
    Duration timeLimit = const Duration(seconds: 15),
    bool requestPermission = true,
  }) async {
    final status = requestPermission
        ? await ensurePermission()
        : await checkPermissionStatus();
    if (status != LocationReadinessStatus.ready) {
      return LocationFetchResult(status: status);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeLimit,
        ),
      );
      return LocationFetchResult(
        status: LocationReadinessStatus.ready,
        position: position,
      );
    } catch (_) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return LocationFetchResult(
          status: LocationReadinessStatus.ready,
          position: lastKnown,
        );
      }
      return const LocationFetchResult(status: LocationReadinessStatus.failed);
    }
  }

  Future<LocationReadinessStatus> checkPermissionStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationReadinessStatus.serviceDisabled;
    }

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      return LocationReadinessStatus.permissionDenied;
    }
    if (permission == LocationPermission.deniedForever) {
      return LocationReadinessStatus.permissionDeniedForever;
    }
    return LocationReadinessStatus.ready;
  }

  Stream<Position> getPositionStream({
    int distanceFilter = defaultDistanceFilterMeters,
  }) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
      ),
    );
  }

  double distanceBetween({
    required double startLat,
    required double startLon,
    required double endLat,
    required double endLon,
  }) {
    return Geolocator.distanceBetween(startLat, startLon, endLat, endLon);
  }

  /// Menghitung sudut arah (0–360 derajat searah jarum jam dari Utara).
  double bearingBetween({
    required double startLat,
    required double startLon,
    required double endLat,
    required double endLon,
  }) {
    final raw = Geolocator.bearingBetween(startLat, startLon, endLat, endLon);
    return ((raw % 360) + 360) % 360;
  }

  bool isNearby(double distanceMeters) =>
      distanceMeters < nearbyThresholdMeters;

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
