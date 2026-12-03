import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';

class StorageService extends GetxService {
  StorageService({
    @visibleForTesting Map<String, dynamic>? backingMap,
    @visibleForTesting this._box,
  }) : _memoryBox = backingMap;

  static const boxName = 'parkir_mana_box';
  static const activeParkingKey = 'active_parking';
  static const parkingHistoryKey = 'parking_history';
  static const appSettingsKey = 'app_settings';
  static const registeredUsersKey = 'registered_users';
  static const currentUserKey = 'current_user';
  static const legacyMigrationKey = 'legacy_scoped_migrated_v1';
  static const guestScopeKey = 'guest';

  final Map<String, dynamic>? _memoryBox;
  Box<dynamic>? _box;

  Future<StorageService> init() async {
    if (_memoryBox == null && _box == null) {
      await Hive.initFlutter();
      _box = await Hive.openBox<dynamic>(boxName);
    }
    await migrateLegacyDataIfNeeded();
    return this;
  }

  /// Resolves the storage partition for [user]. Guests and pre-login state
  /// share the local `guest` partition, while registered accounts use their id.
  static String scopeKeyForUser(UserAccount? user) {
    if (user == null || user.isGuest) return guestScopeKey;
    final trimmed = user.id.trim();
    return trimmed.isEmpty ? guestScopeKey : trimmed;
  }

  String get activeScopeKey => scopeKeyForUser(getCurrentUser());

  String scopedKey(String baseKey, {String? scope}) {
    final resolved = (scope ?? activeScopeKey).trim();
    final safeScope = resolved.isEmpty ? guestScopeKey : resolved;
    return '${baseKey}__$safeScope';
  }

  T? read<T>(String key) {
    final mem = _memoryBox;
    if (mem != null) {
      final value = mem[key];
      return value is T ? value : null;
    }
    final value = _box?.get(key);
    return value is T ? value : null;
  }

  Future<void> write(String key, dynamic value) async {
    final mem = _memoryBox;
    if (mem != null) {
      mem[key] = value;
      return;
    }
    await _box?.put(key, value);
  }

  Future<void> remove(String key) async {
    final mem = _memoryBox;
    if (mem != null) {
      mem.remove(key);
      return;
    }
    await _box?.delete(key);
  }

  /// Moves pre-scoping global parking/settings entries once into the active
  /// user's partition so newly registered accounts start with empty data.
  Future<void> migrateLegacyDataIfNeeded() async {
    if (read<bool>(legacyMigrationKey) == true) return;

    final targetScope = activeScopeKey;
    for (final baseKey in [
      activeParkingKey,
      parkingHistoryKey,
      appSettingsKey,
    ]) {
      final legacyValue = read<dynamic>(baseKey);
      final target = scopedKey(baseKey, scope: targetScope);
      if (legacyValue != null && read<dynamic>(target) == null) {
        await write(target, legacyValue);
      }
      if (legacyValue != null) {
        await remove(baseKey);
      }
    }

    await write(legacyMigrationKey, true);
  }

  ParkingSession? getActiveParking() {
    final raw = read<Map>(scopedKey(activeParkingKey));
    if (raw == null) return null;
    return ParkingSession.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveActiveParking(ParkingSession session) {
    return write(scopedKey(activeParkingKey), session.toJson());
  }

  Future<void> clearActiveParking() {
    return remove(scopedKey(activeParkingKey));
  }

  List<ParkingSession> getHistory() {
    final rawList = read<List<dynamic>>(scopedKey(parkingHistoryKey));
    if (rawList == null) return [];
    return rawList
        .whereType<Map>()
        .map((e) => ParkingSession.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveHistory(List<ParkingSession> sessions) {
    return write(
      scopedKey(parkingHistoryKey),
      sessions.map((e) => e.toJson()).toList(),
    );
  }

  AppSettings getSettings() {
    final raw = read<Map>(scopedKey(appSettingsKey));
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveSettings(AppSettings settings) {
    return write(scopedKey(appSettingsKey), settings.toJson());
  }

  List<UserAccount> getRegisteredUsers() {
    final rawList = read<List<dynamic>>(registeredUsersKey);
    if (rawList == null) return [];
    return rawList
        .whereType<Map>()
        .map((e) => UserAccount.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveRegisteredUsers(List<UserAccount> users) {
    return write(
      registeredUsersKey,
      users.map((e) => e.toJson()).toList(),
    );
  }

  UserAccount? getCurrentUser() {
    final raw = read<Map>(currentUserKey);
    if (raw == null) return null;
    return UserAccount.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveCurrentUser(UserAccount user) {
    return write(currentUserKey, user.toJson());
  }

  Future<void> clearCurrentUser() {
    return remove(currentUserKey);
  }
}
