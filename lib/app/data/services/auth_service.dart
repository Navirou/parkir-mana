import 'dart:convert';

import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
    this.user,
  });

  final bool success;
  final String message;
  final UserAccount? user;
}

class AuthService extends GetxService {
  AuthService({StorageService? storage}) : _storageOverride = storage;

  final StorageService? _storageOverride;
  StorageService get _storage => _storageOverride ?? Get.find<StorageService>();

  final currentUser = Rxn<UserAccount>();

  bool get isLoggedIn => currentUser.value != null;
  bool get isGuest => currentUser.value?.isGuest ?? false;

  Future<AuthService> init() async {
    loadSession();
    return this;
  }

  @override
  void onInit() {
    super.onInit();
    loadSession();
  }

  void loadSession() {
    currentUser.value = _storage.getCurrentUser();
  }

  List<UserAccount> getRegisteredUsers() => _storage.getRegisteredUsers();

  static String normalizeEmail(String raw) => raw.trim().toLowerCase();

  static String? normalizePlate(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.isEmpty ? null : cleaned;
  }

  /// Deterministic local-only password digest so raw passwords are not stored
  /// in plain text inside local Hive storage (offline demo without extra packages).
  static String hashPassword({
    required String email,
    required String password,
  }) {
    final bytes = utf8.encode('parkir_mana_v1:${normalizeEmail(email)}:$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x01000193;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2 + b) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String defaultVehicle = 'motor',
    String? plateNumber,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = normalizeEmail(email);

    if (trimmedName.length < 2) {
      return const AuthResult(
        success: false,
        message: 'Nama minimal terdiri dari 2 karakter.',
      );
    }
    if (!GetUtils.isEmail(normalizedEmail)) {
      return const AuthResult(
        success: false,
        message: 'Format email tidak valid.',
      );
    }
    if (password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi minimal 6 karakter.',
      );
    }

    final existingUsers = _storage.getRegisteredUsers();
    final alreadyExists = existingUsers.any(
      (user) => normalizeEmail(user.email) == normalizedEmail,
    );
    if (alreadyExists) {
      return const AuthResult(
        success: false,
        message: 'Email sudah terdaftar di perangkat ini. Silakan masuk.',
      );
    }

    final now = DateTime.now();
    final newUser = UserAccount(
      id: 'usr_${now.millisecondsSinceEpoch}',
      name: trimmedName,
      email: normalizedEmail,
      passwordHash: hashPassword(email: normalizedEmail, password: password),
      defaultVehicle: defaultVehicle == 'mobil' ? 'mobil' : 'motor',
      plateNumber: normalizePlate(plateNumber),
      isGuest: false,
      createdAt: now,
    );

    final updatedUsers = [...existingUsers, newUser];
    await _storage.saveRegisteredUsers(updatedUsers);
    await _storage.saveCurrentUser(newUser);
    currentUser.value = newUser;

    return AuthResult(
      success: true,
      message: 'Akun berhasil dibuat.',
      user: newUser,
    );
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = normalizeEmail(email);
    if (!GetUtils.isEmail(normalizedEmail)) {
      return const AuthResult(
        success: false,
        message: 'Format email tidak valid.',
      );
    }
    if (password.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi wajib diisi.',
      );
    }

    final users = _storage.getRegisteredUsers();
    UserAccount? match;
    for (final user in users) {
      if (normalizeEmail(user.email) == normalizedEmail) {
        match = user;
        break;
      }
    }

    if (match == null) {
      return const AuthResult(
        success: false,
        message: 'Akun dengan email ini belum terdaftar di perangkat ini.',
      );
    }

    final expectedHash =
        hashPassword(email: normalizedEmail, password: password);
    if (match.passwordHash != expectedHash) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi salah. Periksa kembali lalu coba lagi.',
      );
    }

    await _storage.saveCurrentUser(match);
    currentUser.value = match;

    return AuthResult(
      success: true,
      message: 'Berhasil masuk.',
      user: match,
    );
  }

  Future<UserAccount> loginAsGuest() async {
    final guest = UserAccount.guest();
    await _storage.saveCurrentUser(guest);
    currentUser.value = guest;
    return guest;
  }

  Future<AuthResult> updateProfile({
    required String name,
    required String defaultVehicle,
    String? plateNumber,
  }) async {
    final current = currentUser.value;
    if (current == null) {
      return const AuthResult(
        success: false,
        message: 'Tidak ada sesi akun aktif.',
      );
    }

    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      return const AuthResult(
        success: false,
        message: 'Nama minimal terdiri dari 2 karakter.',
      );
    }

    final cleanedPlate = normalizePlate(plateNumber);
    final updated = current.copyWith(
      name: trimmedName,
      defaultVehicle: defaultVehicle == 'mobil' ? 'mobil' : 'motor',
      plateNumber: cleanedPlate,
      clearPlateNumber: cleanedPlate == null,
    );

    if (!current.isGuest) {
      final users = _storage.getRegisteredUsers();
      final nextUsers = users
          .map((u) => u.id == current.id ? updated : u)
          .toList();
      await _storage.saveRegisteredUsers(nextUsers);
    }

    await _storage.saveCurrentUser(updated);
    currentUser.value = updated;

    return AuthResult(
      success: true,
      message: 'Profil diperbarui.',
      user: updated,
    );
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final current = currentUser.value;
    if (current == null || current.isGuest) {
      return const AuthResult(
        success: false,
        message: 'Fitur ganti kata sandi hanya tersedia untuk akun terdaftar.',
      );
    }
    if (currentPassword.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi saat ini wajib diisi.',
      );
    }

    final currentHash = hashPassword(
      email: current.email,
      password: currentPassword,
    );
    if (current.passwordHash != currentHash) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi saat ini tidak cocok.',
      );
    }
    if (newPassword.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi baru minimal 6 karakter.',
      );
    }
    if (newPassword == currentPassword) {
      return const AuthResult(
        success: false,
        message: 'Kata sandi baru harus berbeda dari kata sandi saat ini.',
      );
    }

    final updated = current.copyWith(
      passwordHash: hashPassword(
        email: current.email,
        password: newPassword,
      ),
    );

    final users = _storage.getRegisteredUsers();
    final nextUsers = users
        .map((u) => u.id == current.id ? updated : u)
        .toList();
    await _storage.saveRegisteredUsers(nextUsers);
    await _storage.saveCurrentUser(updated);
    currentUser.value = updated;

    return AuthResult(
      success: true,
      message: 'Kata sandi berhasil diperbarui.',
      user: updated,
    );
  }

  Future<void> logout() async {
    await _storage.clearCurrentUser();
    currentUser.value = null;
  }
}
