import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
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
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/home/home_view.dart';
import 'package:parkir_mana/app/modules/profile/profile_controller.dart';
import 'package:parkir_mana/app/modules/profile/profile_view.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_view.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';
import 'package:parkir_mana/app/modules/settings/settings_view.dart';
import 'package:parkir_mana/app/modules/splash/splash_view.dart';
import 'package:parkir_mana/app/routes/app_pages.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_theme.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';
import 'package:parkir_mana/app/widgets/countdown_text.dart';
import 'package:parkir_mana/app/widgets/mini_live_parking_card.dart';
import 'package:parkir_mana/app/widgets/weather_chip.dart';
import 'package:parkir_mana/utils/formatters.dart';

class _InMemoryStorageService extends StorageService {
  _InMemoryStorageService() : super(backingMap: <String, dynamic>{});
}

class _FakeNotificationService extends NotificationService {
  final List<ParkingSession> scheduledSessions = [];
  final List<ParkingSession?> syncedSessions = [];
  final List<String> cancelledSessionIds = [];
  int cancelOngoingCount = 0;

  @override
  Future<NotificationService> init() async => this;

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<bool> scheduleParkingNotifications(ParkingSession session) async {
    scheduledSessions.add(session);
    return true;
  }

  @override
  Future<void> syncActiveParkingNotification(ParkingSession? session) async {
    syncedSessions.add(session);
  }

  @override
  Future<void> cancelOngoingNotification() async {
    cancelOngoingCount++;
  }

  @override
  Future<void> cancelSessionNotifications(String sessionId) async {
    cancelledSessionIds.add(sessionId);
    cancelOngoingCount++;
  }
}

class _FakeLocationService extends LocationService {
  @override
  Future<LocationFetchResult> getCurrentLocation({
    bool requestPermission = true,
    Duration timeLimit = const Duration(seconds: 8),
  }) async {
    return const LocationFetchResult(
      status: LocationReadinessStatus.permissionDenied,
    );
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
      expect(
        AppFormatters.calculateParkingFee(
          elapsed: const Duration(hours: 6),
          vehicleType: 'motor',
          settings: settings,
          pricingMode: ParkingSession.pricingFlat,
        ),
        5000,
      );
      expect(
        AppFormatters.calculateParkingFee(
          elapsed: const Duration(hours: 6),
          vehicleType: 'mobil',
          settings: settings,
          pricingMode: ParkingSession.pricingFlat,
        ),
        10000,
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
          AppRoutes.profile,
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
      AppSettings? latestCallback;

      final controller = SettingsController(
        storage: storage,
        photoService: photoService,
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

    testWidgets('SettingsView renders timer chips and rates without Tampilan & Penyimpanan',
        (tester) async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();

      Get.put<StorageService>(storage);
      Get.put<PhotoService>(photoService);
      Get.put<SettingsController>(
        SettingsController(
          storage: storage,
          photoService: photoService,
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const SettingsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Akun Lokal'), findsNothing);
      expect(find.text('Pengingat dan Timer'), findsOneWidget);
      expect(find.text('10 mnt'), findsOneWidget);
      expect(find.text('2 jam'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Flat Konser / Event'),
        250,
      );
      expect(find.text('Flat Konser / Event'), findsOneWidget);
      expect(find.text('Tampilan & Penyimpanan'), findsNothing);
      expect(find.text('Penyimpanan Lokal'), findsNothing);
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
      expect(MiniLiveParkingCard.previewZoom, greaterThanOrEqualTo(19.5));
      expect(MiniLiveParkingCard.previewRadiusMeters, inInclusiveRange(10, 20));
    });
  });

  group('Antislop UI/UX Audit Regressions', () {
    tearDown(Get.reset);

    test('AppTheme explicitly defines tonal secondaryContainer in both modes',
        () {
      const legacyM2Teal = Color(0xff03dac6);
      expect(AppTheme.light.colorScheme.secondaryContainer, isNot(legacyM2Teal));
      expect(AppTheme.dark.colorScheme.secondaryContainer, isNot(legacyM2Teal));
      expect(
        AppTheme.light.colorScheme.secondaryContainer,
        AppColors.lightPrimaryTint,
      );
      expect(
        AppTheme.light.colorScheme.onSecondaryContainer,
        AppColors.lightPrimaryTintInk,
      );
      expect(
        AppTheme.dark.colorScheme.secondaryContainer,
        AppColors.darkPrimaryTint,
      );
      expect(
        AppTheme.dark.colorScheme.onSecondaryContainer,
        AppColors.darkPrimaryTintInk,
      );
    });

    testWidgets(
        'CountdownText shows overtime duration without duplicating Waktu habis',
        (tester) async {
      final start = DateTime(2026, 12, 1, 10, 0);
      final end = DateTime(2026, 12, 1, 11, 0);
      final now = DateTime(2026, 12, 1, 11, 5, 12);
      final session = ParkingSession(
        id: 'exp-1',
        latitude: -7.78,
        longitude: 110.36,
        startAt: start,
        endAt: end,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: CountdownText(session: session, now: now),
            ),
          ),
        ),
      );

      expect(find.text('Waktu habis'), findsOneWidget);
      expect(find.text('+00:05:12'), findsOneWidget);
    });

    testWidgets(
        'MiniLiveParkingCard fallback survives 320px width at 2.0x text scale with >=44dp touch targets',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: MiniLiveParkingCard(
                  previewPosition: null,
                  previewAddress: null,
                  locationStatus: LocationReadinessStatus.permissionDenied,
                  isLoadingPreview: false,
                  isSavingNavigation: false,
                  onSaveParking: () {},
                  onRefreshLocation: () {},
                  enableLiveTiles: false,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final refreshBtn = find.byTooltip('Perbarui posisi peta sekitar');
      expect(refreshBtn, findsOneWidget);
      final size = tester.getSize(refreshBtn);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('HistoryView empty state offers actionable CTA to Beranda',
        (tester) async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      final historyCtrl = HistoryController(
        storage: storage,
        photoService: photoService,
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
      expect(find.text('Catat Parkir di Beranda'), findsOneWidget);
    });
  });

  group('Profile Menu & Change Password', () {
    tearDown(Get.reset);

    test('AuthService.changePassword validates current password and updates hash',
        () async {
      final storage = _InMemoryStorageService();
      final auth = AuthService(storage: storage);

      final guestRes = await auth.changePassword(
        currentPassword: 'old',
        newPassword: 'newpassword1',
      );
      expect(guestRes.success, isFalse);

      await auth.register(
        name: 'Budi Santoso',
        email: 'budi@parkir.id',
        password: 'password123',
      );

      final wrongOld = await auth.changePassword(
        currentPassword: 'salahpassword',
        newPassword: 'passwordBaru1',
      );
      expect(wrongOld.success, isFalse);

      final tooShort = await auth.changePassword(
        currentPassword: 'password123',
        newPassword: '123',
      );
      expect(tooShort.success, isFalse);

      final samePass = await auth.changePassword(
        currentPassword: 'password123',
        newPassword: 'password123',
      );
      expect(samePass.success, isFalse);

      final ok = await auth.changePassword(
        currentPassword: 'password123',
        newPassword: 'passwordBaru1',
      );
      expect(ok.success, isTrue);

      await auth.logout();
      final oldLogin = await auth.login(
        email: 'budi@parkir.id',
        password: 'password123',
      );
      expect(oldLogin.success, isFalse);

      final newLogin = await auth.login(
        email: 'budi@parkir.id',
        password: 'passwordBaru1',
      );
      expect(newLogin.success, isTrue);
    });

    testWidgets(
        'ProfileView displays clean profile menu without settings clutter and handles Change Password',
        (tester) async {
      final storage = _InMemoryStorageService();
      final auth = AuthService(storage: storage);
      await auth.register(
        name: 'Rina Kusuma',
        email: 'rina@parkir.id',
        password: 'password123',
        defaultVehicle: 'mobil',
        plateNumber: 'AB 1234 XY',
      );

      Get.put<StorageService>(storage);
      Get.put<AuthService>(auth);
      Get.put<ProfileController>(
        ProfileController(storage: storage, authService: auth),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const ProfileView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profil'), findsOneWidget);
      expect(find.byTooltip('Pengaturan'), findsOneWidget);
      expect(find.text('Rina Kusuma'), findsOneWidget);
      expect(find.text('rina@parkir.id'), findsOneWidget);
      expect(find.text('Mobil'), findsOneWidget);
      expect(find.text('AB 1234 XY'), findsOneWidget);
      expect(find.text('Tema Gelap'), findsOneWidget);
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Ganti Kata Sandi'), findsOneWidget);
      expect(find.text('Keluar dari Akun'), findsOneWidget);

      // No redundant Activity/History link or deep settings clutter on Profile screen
      expect(find.text('Aktivitas'), findsNothing);
      expect(find.text('Riwayat Parkir'), findsNothing);
      expect(find.text('Pengingat dan Timer'), findsNothing);
      expect(find.text('Tarif Parkir Default'), findsNothing);

      // Quick dark theme toggle directly inside Profile persists to storage
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(storage.getSettings().isDarkMode, isTrue);

      // Open Change Password bottom sheet & test inline validation + submit
      await tester.scrollUntilVisible(find.text('Ganti Kata Sandi'), 120);
      await tester.tap(find.text('Ganti Kata Sandi'));
      await tester.pumpAndSettle();

      expect(find.text('Ganti kata sandi'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Kata sandi saat ini'),
        'salah123',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Kata sandi baru'),
        'sandibaru99',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Konfirmasi kata sandi baru'),
        'sandibaru99',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan Sandi'));
      await tester.pumpAndSettle();

      expect(find.text('Kata sandi saat ini tidak cocok.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Kata sandi saat ini'),
        'password123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan Sandi'));
      await tester.pumpAndSettle();

      expect(find.text('Ganti kata sandi'), findsNothing);
      expect(find.text('Kata sandi diperbarui'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      await auth.logout();
      final relogin = await auth.login(
        email: 'rina@parkir.id',
        password: 'sandibaru99',
      );
      expect(relogin.success, isTrue);
    });

    testWidgets('ProfileView guest mode hides Change Password and Logout',
        (tester) async {
      final storage = _InMemoryStorageService();
      final auth = AuthService(storage: storage);
      await auth.loginAsGuest();

      Get.put<StorageService>(storage);
      Get.put<AuthService>(auth);
      Get.put<ProfileController>(
        ProfileController(storage: storage, authService: auth),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.dark,
          home: const ProfileView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mode Tamu'), findsOneWidget);
      expect(find.text('Masuk atau Daftar Akun'), findsOneWidget);
      expect(find.text('Ganti Kata Sandi'), findsNothing);
      expect(find.text('Keluar dari Akun'), findsNothing);
      expect(find.byTooltip('Pengaturan'), findsOneWidget);
    });
  });

  group('History Period Grouping (Harian, Mingguan, Bulanan)', () {
    test(
        'AppFormatters formats Indonesian day, week range, and month-year without intl locale',
        () {
      expect(
        AppFormatters.formatDayDate(DateTime(2026, 12, 1)),
        'Selasa, 1 Des 2026',
      );
      expect(
        AppFormatters.formatWeekRange(
          DateTime(2026, 11, 30),
          DateTime(2026, 12, 6),
        ),
        '30 Nov - 6 Des 2026',
      );
      expect(
        AppFormatters.formatWeekRange(
          DateTime(2026, 11, 23),
          DateTime(2026, 11, 29),
        ),
        '23 - 29 Nov 2026',
      );
      expect(
        AppFormatters.formatWeekRange(
          DateTime(2026, 12, 28),
          DateTime(2027, 1, 3),
        ),
        '28 Des 2026 - 3 Jan 2027',
      );
      expect(
        AppFormatters.formatMonthYear(DateTime(2026, 12, 1)),
        'Desember 2026',
      );
    });

    test(
        'HistoryController groups sessions into Harian, Mingguan, and Bulanan and respects search',
        () async {
      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      final now = DateTime(2026, 12, 1, 16, 0);

      final todayEarly = ParkingSession(
        id: '3001',
        latitude: -7.78,
        longitude: 110.36,
        address: 'Plaza Ambarrukmo, Sleman',
        note: 'B1-12',
        vehicleType: 'mobil',
        startAt: DateTime(2026, 12, 1, 9, 0),
        finishedAt: DateTime(2026, 12, 1, 10, 0),
        estimatedFee: 5000,
        status: 'finished',
      );
      final todayLate = ParkingSession(
        id: '3002',
        latitude: -7.79,
        longitude: 110.37,
        address: 'Malioboro Mall, Yogyakarta',
        note: 'Utara-04',
        vehicleType: 'mobil',
        startAt: DateTime(2026, 12, 1, 13, 0),
        finishedAt: DateTime(2026, 12, 1, 14, 30),
        estimatedFee: 6000,
        status: 'finished',
      );
      final yesterday = ParkingSession(
        id: '3003',
        latitude: -7.76,
        longitude: 110.39,
        address: 'Pakuwon Mall, Sleman',
        note: 'B2-08',
        vehicleType: 'motor',
        startAt: DateTime(2026, 11, 30, 14, 0),
        finishedAt: DateTime(2026, 11, 30, 16, 0),
        estimatedFee: 4000,
        status: 'finished',
      );
      final lastWeek = ParkingSession(
        id: '3004',
        latitude: -7.789,
        longitude: 110.363,
        address: 'Stasiun Tugu, Yogyakarta',
        note: 'Pintu Selatan',
        vehicleType: 'motor',
        startAt: DateTime(2026, 11, 26, 11, 0),
        finishedAt: DateTime(2026, 11, 26, 12, 0),
        estimatedFee: 3000,
        status: 'finished',
      );
      final octSession = ParkingSession(
        id: '3005',
        latitude: -7.77,
        longitude: 110.38,
        address: 'Jogja City Mall, Sleman',
        note: 'B1-02',
        vehicleType: 'mobil',
        startAt: DateTime(2026, 10, 15, 10, 0),
        finishedAt: DateTime(2026, 10, 15, 12, 0),
        estimatedFee: 7000,
        status: 'finished',
      );

      await storage.saveHistory([
        todayEarly,
        todayLate,
        yesterday,
        lastWeek,
        octSession,
      ]);

      final controller = HistoryController(
        storage: storage,
        photoService: photoService,
        debounceDuration: const Duration(milliseconds: 50),
        nowProvider: () => now,
      );
      controller.onInit();

      expect(controller.selectedPeriod.value, HistoryPeriod.daily);
      expect(controller.groupedSessions.length, 4);
      expect(controller.groupedSessions[0].title, 'Hari ini');
      expect(controller.groupedSessions[0].subtitle, 'Selasa, 1 Des 2026');
      expect(controller.groupedSessions[0].sessions.map((s) => s.id),
          ['3002', '3001']);
      expect(controller.groupedSessions[0].totalFee, 11000);
      expect(controller.groupedSessions[1].title, 'Kemarin');
      expect(controller.groupedSessions[1].subtitle, 'Senin, 30 Nov 2026');
      expect(controller.groupedSessions[2].title, 'Kamis, 26 Nov 2026');
      expect(controller.groupedSessions[2].subtitle, isNull);
      expect(controller.groupedSessions[3].title, 'Kamis, 15 Okt 2026');

      controller.setPeriod(HistoryPeriod.weekly);
      expect(controller.groupedSessions.length, 3);
      expect(controller.groupedSessions[0].title, 'Minggu ini');
      expect(controller.groupedSessions[0].subtitle, '30 Nov - 6 Des 2026');
      expect(controller.groupedSessions[0].sessions.length, 3);
      expect(controller.groupedSessions[0].totalFee, 15000);
      expect(controller.groupedSessions[1].title, 'Minggu lalu');
      expect(controller.groupedSessions[1].subtitle, '23 - 29 Nov 2026');
      expect(controller.groupedSessions[1].totalFee, 3000);
      expect(controller.groupedSessions[2].title, '12 - 18 Okt 2026');
      expect(controller.groupedSessions[2].subtitle, isNull);
      expect(controller.groupedSessions[2].totalFee, 7000);

      controller.setPeriod(HistoryPeriod.monthly);
      expect(controller.groupedSessions.length, 3);
      expect(controller.groupedSessions[0].title, 'Desember 2026');
      expect(controller.groupedSessions[0].subtitle, 'Bulan ini');
      expect(controller.groupedSessions[0].totalFee, 11000);
      expect(controller.groupedSessions[1].title, 'November 2026');
      expect(controller.groupedSessions[1].subtitle, 'Bulan lalu');
      expect(controller.groupedSessions[1].totalFee, 7000);
      expect(controller.groupedSessions[2].title, 'Oktober 2026');
      expect(controller.groupedSessions[2].subtitle, isNull);
      expect(controller.groupedSessions[2].totalFee, 7000);

      controller.onSearchChanged('malioboro');
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(controller.groupedSessions.length, 1);
      expect(controller.groupedSessions.first.title, 'Desember 2026');
      expect(controller.groupedSessions.first.totalFee, 6000);

      controller.onClose();
    });

    testWidgets(
        'HistoryView switches Harian, Mingguan, Bulanan and renders at 320px 2.0x scale without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = _InMemoryStorageService();
      final photoService = _FakePhotoService();
      await storage.saveHistory([
        ParkingSession(
          id: '4001',
          latitude: -7.78,
          longitude: 110.36,
          address: 'Plaza Ambarrukmo, Sleman',
          note: 'Lantai B1',
          vehicleType: 'mobil',
          startAt: DateTime(2026, 12, 1, 9, 0),
          finishedAt: DateTime(2026, 12, 1, 10, 0),
          estimatedFee: 5000,
          status: 'finished',
        ),
        ParkingSession(
          id: '4002',
          latitude: -7.79,
          longitude: 110.37,
          address: 'Pakuwon Mall, Sleman',
          note: 'Lantai B2',
          vehicleType: 'motor',
          startAt: DateTime(2026, 11, 30, 14, 0),
          finishedAt: DateTime(2026, 11, 30, 15, 0),
          estimatedFee: 3000,
          status: 'finished',
        ),
        ParkingSession(
          id: '4003',
          latitude: -7.77,
          longitude: 110.38,
          address: 'Jogja City Mall, Sleman',
          note: 'Outdoor',
          vehicleType: 'mobil',
          startAt: DateTime(2026, 10, 15, 11, 0),
          finishedAt: DateTime(2026, 10, 15, 12, 0),
          estimatedFee: 7000,
          status: 'finished',
        ),
      ]);

      final historyCtrl = HistoryController(
        storage: storage,
        photoService: photoService,
        debounceDuration: const Duration(milliseconds: 50),
        nowProvider: () => DateTime(2026, 12, 1, 16, 0),
      );
      Get.put<StorageService>(storage);
      Get.put<PhotoService>(photoService);
      Get.put<HistoryController>(historyCtrl);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: GetMaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2.0),
              ),
              child: child!,
            ),
            home: const HistoryView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Harian'), findsOneWidget);
      expect(find.text('Mingguan'), findsOneWidget);
      expect(find.text('Bulanan'), findsOneWidget);

      for (final label in ['Harian', 'Mingguan', 'Bulanan']) {
        final tapBox = tester.getSize(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(InkWell),
          ).first,
        );
        expect(tapBox.height, greaterThanOrEqualTo(44.0));
      }

      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('1 sesi · Rp 5.000'), findsOneWidget);

      await tester.tap(find.text('Mingguan'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Minggu ini'), findsOneWidget);
      expect(find.text('2 sesi · Rp 8.000'), findsOneWidget);

      await tester.tap(find.text('Bulanan'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Desember 2026'), findsOneWidget);
      expect(find.text('1 sesi · Rp 5.000'), findsOneWidget);
    });
  });

  group('Per-Account Storage, Ongoing Notification, Quick-Fill & Home', () {
    tearDown(Get.reset);

    test(
        'StorageService isolates history, active parking, and settings per account and migrates legacy keys once',
        () async {
      final legacySession = ParkingSession(
        id: 'legacy-1',
        latitude: -7.78,
        longitude: 110.36,
        note: 'Legacy Mall',
        vehicleType: 'motor',
        startAt: DateTime(2026, 11, 15, 9, 0),
        finishedAt: DateTime(2026, 11, 15, 11, 0),
        estimatedFee: 5000,
        status: 'finished',
      );
      final userA = UserAccount(
        id: 'usr_a',
        name: 'User A',
        email: 'a@email.com',
        passwordHash: AuthService.hashPassword(
          email: 'a@email.com',
          password: 'password123',
        ),
        defaultVehicle: 'motor',
        isGuest: false,
        createdAt: DateTime(2026, 11, 1),
      );

      final backingMap = <String, dynamic>{
        StorageService.registeredUsersKey: [userA.toJson()],
        StorageService.currentUserKey: userA.toJson(),
        StorageService.parkingHistoryKey: [legacySession.toJson()],
        StorageService.appSettingsKey: const AppSettings(isDarkMode: true).toJson(),
      };

      final storage = StorageService(backingMap: backingMap);
      await storage.init();

      // Legacy entries migrated to User A scope and removed from global keys
      expect(backingMap.containsKey(StorageService.parkingHistoryKey), isFalse);
      expect(backingMap.containsKey(StorageService.appSettingsKey), isFalse);
      expect(storage.getHistory().map((e) => e.id), ['legacy-1']);
      expect(storage.getSettings().isDarkMode, isTrue);

      final auth = AuthService(storage: storage);
      auth.loadSession();
      await auth.logout();

      // Registering User B starts cleanly with empty history/active/default settings
      final regB = await auth.register(
        name: 'User B',
        email: 'b@email.com',
        password: 'password123',
      );
      expect(regB.success, isTrue);
      expect(storage.getHistory(), isEmpty);
      expect(storage.getActiveParking(), isNull);
      expect(storage.getSettings().isDarkMode, isFalse);

      final bSession = ParkingSession(
        id: 'b-1',
        latitude: -7.79,
        longitude: 110.37,
        note: 'Parkir User B',
        vehicleType: 'mobil',
        startAt: DateTime(2026, 12, 1, 10, 0),
        status: 'active',
      );
      await storage.saveActiveParking(bSession);
      await storage.saveHistory([
        bSession.copyWith(
          status: 'finished',
          finishedAt: DateTime(2026, 12, 1, 12, 0),
          estimatedFee: 8000,
        ),
      ]);
      expect(storage.getHistory().map((e) => e.id), ['b-1']);
      expect(storage.getActiveParking()?.id, 'b-1');

      // Guest mode has its own separate scope
      await auth.logout();
      await auth.loginAsGuest();
      expect(storage.getHistory(), isEmpty);
      expect(storage.getActiveParking(), isNull);

      // Logging back into User A restores User A's isolated data
      await auth.logout();
      final loginA = await auth.login(
        email: 'a@email.com',
        password: 'password123',
      );
      expect(loginA.success, isTrue);
      expect(storage.getHistory().map((e) => e.id), ['legacy-1']);
      expect(storage.getActiveParking(), isNull);
      expect(storage.getSettings().isDarkMode, isTrue);
    });

    test('NotificationService builds clear ongoing bar copy for timed and timeless parking',
        () {
      final timed = ParkingSession(
        id: 'on-1',
        latitude: -7.78,
        longitude: 110.36,
        note: 'Basement B2',
        vehicleType: 'mobil',
        startAt: DateTime(2026, 12, 1, 10, 0),
        endAt: DateTime(2026, 12, 1, 12, 0),
        reminderMinutes: 10,
      );
      final timeless = ParkingSession(
        id: 'on-2',
        latitude: -7.78,
        longitude: 110.36,
        address: 'Plaza Ambarrukmo',
        vehicleType: 'motor',
        startAt: DateTime(2026, 12, 1, 10, 15),
      );

      final timedTitle = NotificationService.buildOngoingTitle(timed);
      final timedBody = NotificationService.buildOngoingBody(timed);
      expect(timedTitle, 'Parkir aktif (Mobil) - Basement B2');
      expect(timedBody, 'Berakhir pukul 12:00, pengingat 10 mnt sebelum');
      expect(timedTitle.contains('\u2014'), isFalse);
      expect(timedBody.contains('\u2014'), isFalse);

      expect(
        NotificationService.buildOngoingTitle(timeless),
        'Parkir aktif (Motor) - Plaza Ambarrukmo',
      );
      expect(
        NotificationService.buildOngoingBody(timeless),
        'Mulai pukul 10:15, tanpa batas waktu',
      );
    });

    test('ProfileController.logout cancels active parking and ongoing notifications',
        () async {
      final storage = _InMemoryStorageService();
      final auth = AuthService(storage: storage);
      final notif = _FakeNotificationService();
      await auth.register(
        name: 'Siti',
        email: 'siti@email.com',
        password: 'password123',
      );
      await storage.saveActiveParking(
        ParkingSession(
          id: 'active-99',
          latitude: -7.78,
          longitude: 110.36,
          startAt: DateTime(2026, 12, 1, 10, 0),
          endAt: DateTime(2026, 12, 1, 12, 0),
        ),
      );

      Get.put<StorageService>(storage);
      Get.put<AuthService>(auth);
      Get.put<NotificationService>(notif);
      final profileCtrl = ProfileController(storage: storage, authService: auth);

      await profileCtrl.logout();
      expect(notif.cancelledSessionIds, ['active-99']);
      expect(notif.cancelOngoingCount, 1);
      expect(auth.isLoggedIn, isFalse);
    });

    testWidgets(
        'SaveParkingView includes Isi cepat chips inside the form without 320px overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = _InMemoryStorageService();
      Get.put<StorageService>(storage);
      Get.put<PhotoService>(_FakePhotoService());
      Get.put<NotificationService>(_FakeNotificationService());
      Get.put<LocationService>(_FakeLocationService());
      final saveCtrl = Get.put<SaveParkingController>(SaveParkingController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: const SaveParkingView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('Isi cepat'),
        80,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Isi cepat'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Mampir (30 mnt)'),
        80,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mampir (30 mnt)'));
      await tester.pumpAndSettle();
      expect(saveCtrl.selectedDuration.value, 30);
      expect(saveCtrl.pricingMode.value, ParkingSession.pricingProgressive);

      await tester.scrollUntilVisible(
        find.text('Basement'),
        80,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Basement'));
      await tester.pumpAndSettle();
      expect(saveCtrl.selectedDuration.value, 0);
      expect(saveCtrl.noteController.text, contains('Basement'));

      await tester.scrollUntilVisible(
        find.text('Konser / Event'),
        80,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Konser / Event'));
      await tester.pumpAndSettle();
      expect(saveCtrl.selectedDuration.value, 0);
      expect(saveCtrl.pricingMode.value, ParkingSession.pricingFlat);
      expect(saveCtrl.noteController.text, contains('Lapangan Konser'));
      expect(
        saveCtrl.notificationPreviewText,
        contains('bilah notifikasi atas'),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'HomeView Beranda removes Mulai cepat and renders monthly summary cleanly at 320px 2.0x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = _InMemoryStorageService();
      final auth = AuthService(storage: storage);
      await auth.register(
        name: 'Budi Pratama',
        email: 'budi@email.com',
        password: 'password123',
        defaultVehicle: 'mobil',
      );
      final now = DateTime.now();
      final previousMonth = DateTime(now.year, now.month - 1, 10, 9, 0);
      await storage.saveHistory([
        ParkingSession(
          id: 'm1',
          latitude: -7.78,
          longitude: 110.36,
          note: 'Basement B1',
          vehicleType: 'mobil',
          startAt: now.subtract(const Duration(hours: 3)),
          finishedAt: now.subtract(const Duration(hours: 1)),
          estimatedFee: 8000,
          status: 'finished',
        ),
        ParkingSession(
          id: 'm2',
          latitude: -7.79,
          longitude: 110.37,
          note: 'Parkir Utara',
          vehicleType: 'motor',
          startAt: now.subtract(const Duration(hours: 5)),
          finishedAt: now.subtract(const Duration(hours: 4)),
          estimatedFee: 3000,
          status: 'finished',
        ),
        ParkingSession(
          id: 'old-month',
          latitude: -7.77,
          longitude: 110.38,
          note: 'Bulan Lalu',
          vehicleType: 'mobil',
          startAt: previousMonth,
          finishedAt: previousMonth.add(const Duration(hours: 2)),
          estimatedFee: 10000,
          status: 'finished',
        ),
      ]);

      final photoService = _FakePhotoService();
      Get.put<StorageService>(storage);
      Get.put<AuthService>(auth);
      Get.put<PhotoService>(photoService);
      Get.put<NotificationService>(_FakeNotificationService());
      Get.put<GeocodingApiService>(
        GeocodingApiService(
          client: MockClient((_) async => http.Response('{}', 404)),
        ),
      );
      Get.put<WeatherApiService>(
        WeatherApiService(
          client: MockClient((_) async => http.Response('{}', 404)),
        ),
      );
      Get.put<LocationService>(_FakeLocationService());
      Get.put<HistoryController>(
        HistoryController(storage: storage, photoService: photoService),
      );
      Get.put<ProfileController>(
        ProfileController(storage: storage, authService: auth),
      );
      Get.put<HomeController>(HomeController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: const HomeView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(AppTheme.light.chipTheme.showCheckmark, isFalse);
      expect(AppTheme.dark.chipTheme.showCheckmark, isFalse);
      expect(find.byTooltip('Aktifkan tema gelap'), findsOneWidget);
      expect(find.textContaining(', Budi'), findsOneWidget);
      expect(find.text('Mulai cepat'), findsNothing);

      await tester.tap(find.byTooltip('Aktifkan tema gelap'));
      await tester.pumpAndSettle();
      expect(storage.getSettings().isDarkMode, isTrue);
      expect(find.byTooltip('Aktifkan tema terang'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Ringkasan bulan ini'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan bulan ini'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Rp 11.000'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('2 sesi'), findsOneWidget);
      expect(find.text('Rp 11.000'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Default 2 jam · Pengingat 10 mnt'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Default 2 jam · Pengingat 10 mnt'), findsOneWidget);
      expect(find.text('Tes Notifikasi'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'SplashView and Liquid Glass BrandSign render cleanly in Light and Dark themes',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 740),
              disableAnimations: true,
            ),
            child: SplashView(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(BrandSign), findsOneWidget);
      expect(find.text('ParkirMana'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 740),
              disableAnimations: true,
            ),
            child: SplashView(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(BrandSign), findsOneWidget);
      expect(find.text('ParkirMana'), findsOneWidget);
    });

    test(
        'SaveParkingController digital clock stepper and target end time work accurately',
        () {
      final storage = _InMemoryStorageService();
      Get.put<StorageService>(storage);
      Get.put<PhotoService>(_FakePhotoService());
      Get.put<NotificationService>(_FakeNotificationService());
      Get.put<LocationService>(_FakeLocationService());

      final ctrl = SaveParkingController();
      ctrl.onInit();

      ctrl.selectDuration(SaveParkingController.customDurationCode);
      expect(ctrl.customHours, 1);
      expect(ctrl.customRemainingMinutes, 30);
      expect(ctrl.formattedCustomDuration, '1 jam 30 menit');

      ctrl.adjustCustomHours(1);
      expect(ctrl.customMinutes.value, 150);
      expect(ctrl.formattedCustomDuration, '2 jam 30 menit');

      ctrl.adjustCustomMinutes(5);
      expect(ctrl.customMinutes.value, 155);

      final applied = ctrl.applyTargetEndTime(
        const TimeOfDay(hour: 20, minute: 30),
        referenceNow: DateTime(2026, 12, 1, 18, 0),
      );
      expect(applied, isTrue);
      expect(ctrl.customMinutes.value, 150);
      expect(ctrl.customDurationError.value, isNull);

      final midnightApplied = ctrl.applyTargetEndTime(
        const TimeOfDay(hour: 1, minute: 0),
        referenceNow: DateTime(2026, 12, 1, 23, 0),
      );
      expect(midnightApplied, isTrue);
      expect(ctrl.customMinutes.value, 120);

      final tooLong = ctrl.applyTargetEndTime(
        const TimeOfDay(hour: 21, minute: 30),
        referenceNow: DateTime(2026, 12, 1, 8, 0),
      );
      expect(tooLong, isFalse);
      expect(ctrl.customDurationError.value, isNotNull);

      ctrl.onClose();
    });

    testWidgets(
        'SaveParkingView Kustom duration displays digital Jam/Menit stepper and Pilih Jam Selesai without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = _InMemoryStorageService();
      Get.put<StorageService>(storage);
      Get.put<PhotoService>(_FakePhotoService());
      Get.put<NotificationService>(_FakeNotificationService());
      Get.put<LocationService>(_FakeLocationService());
      final saveCtrl = Get.put<SaveParkingController>(SaveParkingController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: const SaveParkingView(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Kustom'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Kustom'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kustom'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Pilih Jam Selesai'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Pilih Jam Selesai'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Jam Selesai'), findsOneWidget);
      expect(find.byTooltip('Tambah 1 jam'), findsOneWidget);
      expect(find.byTooltip('Tambah 5 menit'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('Tambah 1 jam'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambah 1 jam'));
      await tester.pumpAndSettle();
      expect(saveCtrl.customMinutes.value, 150);

      await tester.ensureVisible(find.byTooltip('Tambah 5 menit'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambah 5 menit'));
      await tester.pumpAndSettle();
      expect(saveCtrl.customMinutes.value, 155);
      expect(tester.takeException(), isNull);
    });
  });

  group('Hive local storage persistence', () {
    test('StorageService persists and restores user, sessions, history, and settings via Hive Box',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('parkir_mana_hive_');
      try {
        Hive.init(tempDir.path);
        final box = await Hive.openBox<dynamic>(StorageService.boxName);
        final storage = StorageService(box: box);
        await storage.init();

        final user = UserAccount(
          id: 'usr_hive',
          name: 'Dina Larasati',
          email: 'dina@parkir.id',
          passwordHash: 'hash1234',
          defaultVehicle: 'mobil',
          plateNumber: 'AB 8888 CD',
          createdAt: DateTime(2026, 12, 3, 9, 0),
        );
        await storage.saveCurrentUser(user);
        await storage.saveRegisteredUsers([user]);

        final active = ParkingSession(
          id: 'active_1',
          latitude: -7.78288,
          longitude: 110.36708,
          note: 'Basement B1 Pilar A3',
          address: 'Plaza Ambarrukmo',
          vehicleType: 'mobil',
          startAt: DateTime(2026, 12, 3, 9, 15),
          endAt: DateTime(2026, 12, 3, 11, 15),
        );
        await storage.saveActiveParking(active);

        final finished = active.copyWith(
          id: 'hist_1',
          status: 'finished',
          finishedAt: DateTime(2026, 12, 2, 14, 0),
          estimatedFee: 8000,
        );
        await storage.saveHistory([finished]);
        await storage.saveSettings(
          const AppSettings(
            reminderMinutes: 15,
            defaultDurationMinutes: 60,
            isDarkMode: true,
            carFirstHourRate: 6000,
          ),
        );

        await Hive.close();

        Hive.init(tempDir.path);
        final reopenedBox = await Hive.openBox<dynamic>(StorageService.boxName);
        final restored = StorageService(box: reopenedBox);

        expect(restored.getCurrentUser()?.email, 'dina@parkir.id');
        expect(restored.getRegisteredUsers().length, 1);
        expect(restored.getActiveParking()?.note, 'Basement B1 Pilar A3');
        expect(restored.getHistory().length, 1);
        expect(restored.getHistory().first.estimatedFee, 8000);
        expect(restored.getSettings().isDarkMode, isTrue);
        expect(restored.getSettings().carFirstHourRate, 6000);
      } finally {
        await Hive.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}
