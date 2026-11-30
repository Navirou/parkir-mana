import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:parkir_mana/app/data/models/weather_info.dart';

class WeatherApiService extends GetxService {
  WeatherApiService({http.Client? client})
      : _client = client ?? http.Client();

  static const Duration requestTimeout = Duration(seconds: 10);

  final http.Client _client;

  /// Mengambil informasi cuaca di lokasi parkir via Open-Meteo `/forecast`.
  /// Mengembalikan `null` bila offline, timeout, atau respons tidak valid.
  Future<WeatherInfo?> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,weather_code',
      'hourly': 'precipitation_probability',
      'timezone': 'auto',
    });

    try {
      final response = await _client.get(uri).timeout(requestTimeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      return WeatherInfo.fromOpenMeteoJson(decoded);
    } catch (_) {
      return null;
    }
  }
}
