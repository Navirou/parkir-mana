import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/weather_info.dart';
import 'package:parkir_mana/app/data/services/geocoding_api_service.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/weather_api_service.dart';
import 'package:parkir_mana/app/routes/app_pages.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/app/theme/app_theme.dart';
import 'package:parkir_mana/app/widgets/weather_chip.dart';
import 'package:parkir_mana/utils/formatters.dart';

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

    test('AppPages registers navigation map route', () {
      expect(
        AppPages.routes.any((page) => page.name == AppRoutes.map),
        isTrue,
      );
    });
  });
}
