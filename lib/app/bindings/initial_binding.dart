import 'package:get/get.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/geocoding_api_service.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/data/services/weather_api_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<StorageService>()) {
      Get.put(StorageService(), permanent: true);
    }
    if (!Get.isRegistered<AuthService>()) {
      Get.put(AuthService(), permanent: true);
    }
    if (!Get.isRegistered<PhotoService>()) {
      Get.put(PhotoService(), permanent: true);
    }
    if (!Get.isRegistered<NotificationService>()) {
      Get.put(NotificationService(), permanent: true);
    }
    if (!Get.isRegistered<GeocodingApiService>()) {
      Get.put(GeocodingApiService(), permanent: true);
    }
    if (!Get.isRegistered<WeatherApiService>()) {
      Get.put(WeatherApiService(), permanent: true);
    }
    if (!Get.isRegistered<LocationService>()) {
      Get.put(LocationService(), permanent: true);
    }
  }
}
