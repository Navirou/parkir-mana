import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/data/models/weather_info.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/geocoding_api_service.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/data/services/weather_api_service.dart';
import 'package:parkir_mana/app/modules/auth/login_controller.dart';
import 'package:parkir_mana/app/modules/auth/login_view.dart';
import 'package:parkir_mana/app/modules/auth/register_controller.dart';
import 'package:parkir_mana/app/modules/auth/register_view.dart';
import 'package:parkir_mana/app/modules/history/history_controller.dart';
import 'package:parkir_mana/app/modules/history/history_view.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';
import 'package:parkir_mana/app/modules/settings/settings_view.dart';
import 'package:parkir_mana/app/routes/app_pages.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/app/theme/app_theme.dart';
import 'package:parkir_mana/app/widgets/mini_live_parking_card.dart';
import 'package:parkir_mana/app/widgets/weather_chip.dart';
import 'package:parkir_mana/utils/formatters.dart';

class _InMemoryStorageService extends StorageService {
  AppSettings _settings = const AppSettings();
  List<UserAccount> _users = [];
  UserAccount? _currentUser;
  List<ParkingSession> _history = [];

  @override
  AppSettings getSettings() => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  List<ParkingSession> getHistory() => List<ParkingSession>.from(_history);

  @override
  Future<void> saveHistory(List<ParkingSession> sessions) async {
    _history = List<ParkingSession>.from(sessions);
  }

  @override
  List<UserAccount> getRegisteredUsers() => List<UserAccount>.from(_users);

  @override
  Future<void> saveRegisteredUsers(List<UserAccount> users) async {
    _users = List<UserAccount>.from(users);
  }

  @override
  UserAccount? getCurrentUser() => _currentUser;

  @override
  Future<void> saveCurrentUser(UserAccount user) async {
    _currentUser = user;
  }

  @override
  Future<void> clearCurrentUser() async {
    _currentUser = null;
  }
}

class _FakePhotoService extends PhotoService {
  final deletedPaths = <String>[];
  PhotoStorageSummary summary =
      const PhotoStorageSummary(photoCount: 2, totalBytes: 245760);

  @override
  Future<void> deletePhoto(String? path) async {
    if (path != null && path.isNotEmpty) {
      deletedPaths.add(path);
    }
  }

  @override
  Future<PhotoStorageSummary> getStorageSummary() async => summary;

  @override
  Future<int?> getPhotoSizeBytes(String? path) async =>
      path != null && path.isNotEmpty ? 122880 : null;
}

void main() {
  group('Model serialization', () {
    test('ParkingSession toJson and fromJson round-trip', () {
      final start = DateTime(2026, 11, 29, 18, 30);
      final end = DateTime(2026, 11, 29, 20, 30);
      final session = ParkingSession(
        id: '1732879500000',
        latitude: -7.78288,
        longitude: 110.36708,
        photoPath: '/app/parking_photos/1732879500000.jpg',
        address: 'Plaza Ambarrukmo, Sleman',
        note: 'Lantai P3, dekat Pilar D12',
        vehicleType: 'mobil',
        startAt: start,
        endAt: end,
        reminderMinutes: 10,
      );

      final restored = ParkingSession.fromJson(session.toJson());
      expect(restored.id, session.id);
      expect(restored.latitude, session.latitude);
      expect(restored.longitude, session.longitude);
      expect(restored.photoPath, session.photoPath);
      expect(restored.vehicleType, 'mobil');
      expect(restored.startAt, start);
      expect(restored.endAt, end);
    });

    test('ParkingSession copyWith handles edit, extend, and finish', () {
      final start = DateTime(2026, 11, 30, 10, 0);
      final session = ParkingSession(
        id: '101',
        latitude: -7.78,
        longitude: 110.36,
        photoPath: '/tmp/a.jpg',
        note: 'B1',
        startAt: start,
        endAt: start.add(const Duration(hours: 1)),
      );

      final edited = session.copyWith(note: 'B2 Pilar C4', clearPhoto: true);
      expect(edited.note, 'B2 Pilar C4');
      expect(edited.photoPath, isNull);
      expect(edited.hasPhoto, isFalse);

      final finished = edited.copyWith(
        status: 'finished',
        finishedAt: start.add(const Duration(hours: 2)),
        estimatedFee: 5000,
      );
      expect(finished.isActive, isFalse);
      expect(finished.estimatedFee, 5000);
    });

    test('WeatherInfo parses Open-Meteo response', () {
      final info = WeatherInfo.fromOpenMeteoJson({
        'current': {'temperature_2m': 29.4, 'weather_code': 2},
        'hourly': {
          'precipitation_probability': [20, 30],
        },
      });

      expect(info.temperature, 29.4);
      expect(info.precipitationProbability, 20);
      expect(info.shortCondition, 'Berawan');
    });
  });

  group('AppFormatters', () {
    test('formats countdown, distance, and cardinal bearing', () {
      expect(
        AppFormatters.formatCountdown(const Duration(hours: 1, minutes: 5, seconds: 9)),
        '01:05:09',
      );
      expect(AppFormatters.formatDistance(124.4), '124 m');
      expect(AppFormatters.formatDistance(1250), '1,3 km');
      expect(AppFormatters.bearingToCardinal(45), 'Timur Laut');
      expect(AppFormatters.bearingToCardinal(315), 'Barat Laut');
    });

    test('calculates local progressive parking fee', () {
      const settings = AppSettings(
        motorFirstHourRate: 3000,
        motorNextHourRate: 2000,
        carFirstHourRate: 5000,
        carNextHourRate: 3000,
      );

      expect(
        AppFormatters.calculateParkingFee(
          elapsed: const Duration(minutes: 45),
          vehicleType: 'motor',
          settings: settings,
        ),
        3000,
      );
      expect(
        AppFormatters.calculateParkingFee(
          elapsed: const Duration(minutes: 130),
          vehicleType: 'mobil',
          settings: settings,
        ),
        11000,
      );
      expect(AppFormatters.formatRupiah(11000), 'Rp 11.000');
    });
  });

  group('Session 3 services & WeatherChip', () {
    test('GeocodingApiService parses Nominatim display_name and sets User-Agent',
        () async {
      late Map<String, String> capturedHeaders;
      final client = MockClient((request) async {
        capturedHeaders = request.headers;
        expect(request.url.host, 'nominatim.openstreetmap.org');
        expect(request.url.queryParameters['format'], 'jsonv2');
        expect(request.url.queryParameters['accept-language'], 'id');
        return http.Response(
          jsonEncode({'display_name': 'Plaza Ambarrukmo, Sleman, DIY'}),
          200,
        );
      });

      final service = GeocodingApiService(client: client);
      final address = await service.reverseGeocode(
        latitude: -7.78288,
        longitude: 110.36708,
      );

      expect(address, 'Plaza Ambarrukmo, Sleman, DIY');
      expect(capturedHeaders['User-Agent'], GeocodingApiService.userAgent);
    });

    test('GeocodingApiService returns null when response fails', () async {
      final client = MockClient((_) async => http.Response('error', 503));
      final service = GeocodingApiService(client: client);

      final address = await service.reverseGeocode(
        latitude: -7.78288,
        longitude: 110.36708,
      );
      expect(address, isNull);
    });

    test('WeatherApiService parses Open-Meteo response and handles errors',
        () async {
      final okClient = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        expect(request.url.queryParameters['current'], 'temperature_2m,weather_code');
        return http.Response(
          jsonEncode({
            'current': {'temperature_2m': 28.6, 'weather_code': 3},
            'hourly': {
              'precipitation_probability': [35, 40],
            },
          }),
          200,
        );
      });

      final okService = WeatherApiService(client: okClient);
      final weather = await okService.fetchWeather(
        latitude: -7.78288,
        longitude: 110.36708,
      );
      expect(weather, isNotNull);
      expect(weather!.temperature, 28.6);
      expect(weather.precipitationProbability, 35);
      expect(weather.shortCondition, 'Berawan');

      final failClient = MockClient((_) async => throw Exception('offline'));
      final failService = WeatherApiService(client: failClient);
      expect(
        await failService.fetchWeather(latitude: -7.78, longitude: 110.36),
        isNull,
      );
    });

    test('NotificationService derives distinct positive 32-bit IDs', () {
      const sessionId = '1732879500000';
      final reminderId = NotificationService.reminderIdFor(sessionId);
      final expiredId = NotificationService.expiredIdFor(sessionId);

      expect(reminderId, greaterThanOrEqualTo(0));
      expect(expiredId, reminderId + 1);
      expect(expiredId, lessThanOrEqualTo(0x7FFFFFFF));
    });

    testWidgets('WeatherChip displays rounded temperature and rain probability',
        (tester) async {
      const info = WeatherInfo(
        temperature: 29.4,
        weatherCode: 0,
        precipitationProbability: 20,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Center(child: WeatherChip(weather: info)),
          ),
        ),
      );

      expect(find.text('29°C, 20%'), findsOneWidget);
      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);
    });
  });

  group('Session 4 LocationService calculations', () {
    test('calculates distance, normalized bearing, and nearby threshold', () {
      final locationService = LocationService();

      final sameSpot = locationService.distanceBetween(
        startLat: -7.78288,
        startLon: 110.36708,
        endLat: -7.78288,
        endLon: 110.36708,
      );
      expect(sameSpot, 0);
      expect(locationService.isNearby(sameSpot), isTrue);
      expect(locationService.isNearby(14.9), isTrue);
      expect(locationService.isNearby(15.0), isFalse);

      // Moving east should yield bearing ~90 degrees
      final eastBearing = locationService.bearingBetween(
        startLat: -7.78288,
        startLon: 110.36708,
        endLat: -7.78288,
        endLon: 110.36808,
      );
      expect(eastBearing, inInclusiveRange(85.0, 95.0));

      // Moving west should normalize into 265..275 (not negative -90)
      final westBearing = locationService.bearingBetween(
        startLat: -7.78288,
        startLon: 110.36808,
        endLat: -7.78288,
        endLon: 110.36708,
      );
      expect(westBearing, inInclusiveRange(265.0, 275.0));
    });

    test('AppPages registers navigation map and auth routes', () {
      expect(
        AppPages.routes.any((page) => page.name == AppRoutes.map),
        isTrue,
      );
      expect(
        AppPages.routes.any((page) => page.name == AppRoutes.login),
        isTrue,
      );
      expect(
        AppPages.routes.any((page) => page.name == AppRoutes.register),
        isTrue,
      );
    });
  });

  group('Local Auth (Option A)', () {
    tearDown(Get.reset);

    test('UserAccount serializes and derives initials cleanly', () {
      final created = DateTime(2026, 12, 1, 2, 30);
      final user = UserAccount(
        id: 'usr_1',
        name: 'Ahmad Santosa',
        email: 'ahmad@parkir.id',
        passwordHash: 'deadbeef12345678',
        defaultVehicle: 'mobil',
        plateNumber: 'AB 1234 XY',
        createdAt: created,
      );

      final restored = UserAccount.fromJson(user.toJson());
      expect(restored.id, 'usr_1');
      expect(restored.name, 'Ahmad Santosa');
      expect(restored.email, 'ahmad@parkir.id');
      expect(restored.defaultVehicle, 'mobil');
      expect(restored.plateNumber, 'AB 1234 XY');
      expect(restored.initials, 'AS');
      expect(restored.firstName, 'Ahmad');

      final guest = UserAccount.guest();
      expect(guest.isGuest, isTrue);
      expect(guest.initials, 'TA');
    });

    test('AuthService handles register, duplicate email, login, profile update, guest, and logout',
        () async {
      final storage = _InMemoryStorageService();
      final auth = AuthService(storage: storage);

      expect(auth.isLoggedIn, isFalse);

      final regOk = await auth.register(
        name: 'Ahmad Santosa',
        email: '  Ahmad@Email.com ',
        password: 'password123',
        defaultVehicle: 'mobil',
        plateNumber: ' ab  1234 xy ',
      );
      expect(regOk.success, isTrue);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.currentUser.value?.email, 'ahmad@email.com');
      expect(auth.currentUser.value?.plateNumber, 'AB 1234 XY');

      final duplicate = await auth.register(
        name: 'Lain',
        email: 'ahmad@email.com',
        password: 'password456',
      );
      expect(duplicate.success, isFalse);

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);

      final wrongPass = await auth.login(
        email: 'ahmad@email.com',
        password: 'salahpassword',
      );
      expect(wrongPass.success, isFalse);

      final unknownEmail = await auth.login(
        email: 'belumada@email.com',
        password: 'password123',
      );
      expect(unknownEmail.success, isFalse);

      final loginOk = await auth.login(
        email: 'AHMAD@email.com',
        password: 'password123',
      );
      expect(loginOk.success, isTrue);
      expect(auth.currentUser.value?.name, 'Ahmad Santosa');

      final updated = await auth.updateProfile(
        name: 'Santosa Putra',
        defaultVehicle: 'motor',
        plateNumber: '',
      );
      expect(updated.success, isTrue);
      expect(auth.currentUser.value?.defaultVehicle, 'motor');
      expect(auth.currentUser.value?.plateNumber, isNull);

      await auth.logout();
      final guest = await auth.loginAsGuest();
      expect(guest.isGuest, isTrue);
      expect(auth.isGuest, isTrue);
      expect(auth.isLoggedIn, isTrue);
    });

    testWidgets('LoginView validates empty form and toggles password visibility',
        (tester) async {
      final storage = _InMemoryStorageService();
      Get.put<StorageService>(storage);
      Get.put<AuthService>(AuthService(storage: storage));
      Get.put<LoginController>(LoginController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const LoginView(),
        ),
      );

      expect(find.text('Lanjut sebagai Tamu'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('RegisterView validates mismatched confirmation password',
        (tester) async {
      final storage = _InMemoryStorageService();
      Get.put<StorageService>(storage);
      Get.put<AuthService>(AuthService(storage: storage));
      Get.put<RegisterController>(RegisterController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const RegisterView(),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama lengkap'),
        'Budi',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'budi@email.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kata sandi'),
        'rahasia123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Konfirmasi kata sandi'),
        'berbeda123',
      );

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Buat Akun & Masuk'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Buat Akun & Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi kata sandi belum cocok.'), findsOneWidget);
    });
  });

  group('Session 5 History, Settings, & Final Polish', () {
    tearDown(Get.reset);

    test('AppFormatters formats file sizes accurately', () {
      expect(AppFormatters.formatFileSize(0), '0 B');
      expect(AppFormatters.formatFileSize(850), '850 B');
      expect(AppFormatters.formatFileSize(145 * 1024), '145 KB');
      expect(AppFormatters.formatFileSize(1572864), '1,5 MB');
    });

    test('AppPages registers complete PRD and auth route set', () {
      final names = AppPages.routes.map((page) => page.name).toSet();
      expect(
        names,
        containsAll([
          AppRoutes.splash,
          AppRoutes.login,
          AppRoutes.register,
          AppRoutes.home,
          AppRoutes.save,
          AppRoutes.map,
          AppRoutes.photo,
          AppRoutes.history,
          AppRoutes.historyDetail,
          AppRoutes.settings,
        ]),
      );
    });

    test('HistoryController filters via GetX debounce and deletes photo file',
        () async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      final now = DateTime(2026, 12, 1, 10, 0);

      final s1 = ParkingSession(
        id: '1001',
        latitude: -7.78288,
        longitude: 110.36708,
        photoPath: '/app/parking_photos/1001.jpg',
        address: 'Plaza Ambarrukmo, Sleman',
        note: 'Basement B2 Pilar D12',
        vehicleType: 'mobil',
        startAt: now,
        finishedAt: now.add(const Duration(hours: 2)),
        estimatedFee: 8000,
        status: 'finished',
      );
      final s2 = ParkingSession(
        id: '1002',
        latitude: -7.79558,
        longitude: 110.36949,
        photoPath: '/app/parking_photos/1002.jpg',
        address: 'Malioboro Mall, Yogyakarta',
        note: 'Outdoor Dekat Pintu Utara',
        vehicleType: 'motor',
        startAt: now.add(const Duration(hours: 3)),
        finishedAt: now.add(const Duration(hours: 4)),
        estimatedFee: 3000,
        status: 'finished',
      );
      await storage.saveHistory([s1, s2]);

      final controller = HistoryController(
        storage: storage,
        photoService: photoService,
        debounceDuration: const Duration(milliseconds: 50),
      );
      controller.onInit();

      expect(controller.filteredSessions.length, 2);

      // Typing should wait for debounce before updating filtered list
      controller.onSearchChanged('malioboro');
      expect(controller.filteredSessions.length, 2);

      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(controller.filteredSessions.length, 1);
      expect(controller.filteredSessions.first.id, '1002');

      controller.clearSearch();
      expect(controller.filteredSessions.length, 2);

      // Deleting session removes both storage record and local photo file
      await controller.deleteSession(s1, showFeedback: false);
      expect(controller.sessions.length, 1);
      expect(storage.getHistory().length, 1);
      expect(photoService.deletedPaths, ['/app/parking_photos/1001.jpg']);

      controller.onClose();
    });

    test('SettingsController persists reminder, duration, rates, and dark mode',
        () async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      final auth = AuthService(storage: storage);
      AppSettings? latestCallback;

      final controller = SettingsController(
        storage: storage,
        photoService: photoService,
        authService: auth,
        onSettingsChanged: (updated) => latestCallback = updated,
      );
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.photoCount.value, 2);
      expect(controller.photoTotalBytes.value, 245760);

      await controller.setReminderMinutes(15);
      await controller.setDefaultDurationMinutes(60);
      await controller.setDarkMode(true);
      await controller.updateParkingRates(
        motorFirstHourRate: 4000,
        motorNextHourRate: 2500,
        carFirstHourRate: 6000,
        carNextHourRate: 3500,
      );

      final saved = storage.getSettings();
      expect(saved.reminderMinutes, 15);
      expect(saved.defaultDurationMinutes, 60);
      expect(saved.isDarkMode, isTrue);
      expect(saved.motorFirstHourRate, 4000);
      expect(saved.carNextHourRate, 3500);
      expect(latestCallback?.motorFirstHourRate, 4000);
    });

    testWidgets('HistoryView shows empty state and search results cleanly',
        (tester) async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      final historyCtrl = HistoryController(
        storage: storage,
        photoService: photoService,
        debounceDuration: const Duration(milliseconds: 50),
      );
      Get.put<StorageService>(storage);
      Get.put<PhotoService>(photoService);
      Get.put<HistoryController>(historyCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const HistoryView(),
        ),
      );

      expect(find.text('Riwayat masih kosong'), findsOneWidget);

      await storage.saveHistory([
        ParkingSession(
          id: '2001',
          latitude: -7.78,
          longitude: 110.36,
          note: 'Lantai 2 Dekat Lift',
          address: 'Hartono Mall, Sleman',
          vehicleType: 'mobil',
          startAt: DateTime(2026, 12, 1, 9, 0),
          finishedAt: DateTime(2026, 12, 1, 10, 30),
          estimatedFee: 8000,
          status: 'finished',
        ),
      ]);
      historyCtrl.loadHistory();
      await tester.pumpAndSettle();

      expect(find.text('1 sesi'), findsOneWidget);
      expect(find.text('Lantai 2 Dekat Lift'), findsOneWidget);
      expect(find.text('Rp 8.000'), findsOneWidget);
    });

    testWidgets('SettingsView renders chips, rates, and local photo summary',
        (tester) async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      final auth = AuthService(storage: storage);
      await auth.loginAsGuest();

      Get.put<StorageService>(storage);
      Get.put<PhotoService>(photoService);
      Get.put<AuthService>(auth);
      Get.put<SettingsController>(
        SettingsController(
          storage: storage,
          photoService: photoService,
          authService: auth,
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const SettingsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mode Tamu'), findsOneWidget);
      expect(find.text('Pengingat dan Timer'), findsOneWidget);
      expect(find.text('10 mnt'), findsOneWidget);
      expect(find.text('2 jam'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Penyimpanan Lokal'),
        250,
      );
      expect(find.text('2 foto tersimpan (240 KB)'), findsOneWidget);
    });

    testWidgets(
        'MiniLiveParkingCard shows fallback permission state and live GPS state',
        (tester) async {
      var saveTapped = false;
      var refreshTapped = false;

      // Fallback state when GPS permission is not granted yet (tested at narrow 360px phone width)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328,
                child: SingleChildScrollView(
                  child: MiniLiveParkingCard(
                    previewPosition: null,
                    previewAddress: null,
                    locationStatus: LocationReadinessStatus.permissionDenied,
                    isLoadingPreview: false,
                    isSavingNavigation: false,
                    onSaveParking: () => saveTapped = true,
                    onRefreshLocation: () => refreshTapped = true,
                    enableLiveTiles: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Izin lokasi belum aktif'), findsOneWidget);
      expect(find.text('Aktifkan Lokasi'), findsOneWidget);

      await tester.tap(find.text('Aktifkan Lokasi'));
      expect(refreshTapped, isTrue);

      await tester.ensureVisible(find.text('Simpan Lokasi Parkir'));
      await tester.tap(find.text('Simpan Lokasi Parkir'));
      expect(saveTapped, isTrue);

      // Live GPS state with address (dark basement theme verification)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MiniLiveParkingCard(
                previewPosition: const LatLng(-7.78288, 110.36708),
                previewAddress: 'Plaza Ambarrukmo, Sleman',
                locationStatus: LocationReadinessStatus.ready,
                isLoadingPreview: false,
                isSavingNavigation: false,
                onSaveParking: () {},
                onRefreshLocation: () {},
                enableLiveTiles: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Posisi GPS siap'), findsOneWidget);
      expect(find.text('Plaza Ambarrukmo, Sleman'), findsOneWidget);
      expect(find.text('-7.78288, 110.36708'), findsOneWidget);
    });
  });
}
