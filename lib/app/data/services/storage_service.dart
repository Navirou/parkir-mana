import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';

class StorageService extends GetxService {
  static const activeParkingKey = 'active_parking';
  static const parkingHistoryKey = 'parking_history';
  static const appSettingsKey = 'app_settings';
  static const registeredUsersKey = 'registered_users';
  static const currentUserKey = 'current_user';

  late final GetStorage _box;

  Future<StorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();
    return this;
  }

  T? read<T>(String key) => _box.read<T>(key);

  Future<void> write(String key, dynamic value) => _box.write(key, value);

  Future<void> remove(String key) => _box.remove(key);

  ParkingSession? getActiveParking() {
    final raw = _box.read<Map<String, dynamic>>(activeParkingKey);
    if (raw == null) return null;
    return ParkingSession.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveActiveParking(ParkingSession session) {
    return _box.write(activeParkingKey, session.toJson());
  }

  Future<void> clearActiveParking() {
    return _box.remove(activeParkingKey);
  }

  List<ParkingSession> getHistory() {
    final rawList = _box.read<List<dynamic>>(parkingHistoryKey);
    if (rawList == null) return [];
    return rawList
        .whereType<Map>()
        .map((e) => ParkingSession.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveHistory(List<ParkingSession> sessions) {
    return _box.write(
      parkingHistoryKey,
      sessions.map((e) => e.toJson()).toList(),
    );
  }

  AppSettings getSettings() {
    final raw = _box.read<Map<String, dynamic>>(appSettingsKey);
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveSettings(AppSettings settings) {
    return _box.write(appSettingsKey, settings.toJson());
  }

  List<UserAccount> getRegisteredUsers() {
    final rawList = _box.read<List<dynamic>>(registeredUsersKey);
    if (rawList == null) return [];
    return rawList
        .whereType<Map>()
        .map((e) => UserAccount.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveRegisteredUsers(List<UserAccount> users) {
    return _box.write(
      registeredUsersKey,
      users.map((e) => e.toJson()).toList(),
    );
  }

  UserAccount? getCurrentUser() {
    final raw = _box.read<Map<String, dynamic>>(currentUserKey);
    if (raw == null) return null;
    return UserAccount.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveCurrentUser(UserAccount user) {
    return _box.write(currentUserKey, user.toJson());
  }

  Future<void> clearCurrentUser() {
    return _box.remove(currentUserKey);
  }
}
