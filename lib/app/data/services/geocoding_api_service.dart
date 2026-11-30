import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class GeocodingApiService extends GetxService {
  GeocodingApiService({http.Client? client})
      : _client = client ?? http.Client();

  static const Duration requestTimeout = Duration(seconds: 10);
  static const String userAgent = 'ParkirMana/1.0 (Flutter Android)';

  final http.Client _client;
  DateTime? _lastRequestAt;

  /// Mengambil nama alamat dari koordinat via Nominatim `/reverse`.
  /// Mengembalikan `null` bila offline, timeout, atau respons tidak valid.
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    await _respectRateLimit();

    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'accept-language': 'id',
    });

    try {
      _lastRequestAt = DateTime.now();
      final response = await _client.get(
        uri,
        headers: const {
          'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(requestTimeout);

      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final displayName = decoded['display_name']?.toString().trim();
      if (displayName == null || displayName.isEmpty) return null;
      return displayName;
    } catch (_) {
      return null;
    }
  }

  Future<void> _respectRateLimit() async {
    final last = _lastRequestAt;
    if (last == null) return;
    final elapsed = DateTime.now().difference(last);
    const minInterval = Duration(seconds: 1);
    if (elapsed < minInterval) {
      await Future<void>.delayed(minInterval - elapsed);
    }
  }
}
