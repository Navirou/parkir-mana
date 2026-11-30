import 'package:flutter_test/flutter_test.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/weather_info.dart';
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
}
