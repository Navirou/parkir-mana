class WeatherInfo {
  const WeatherInfo({
    required this.temperature,
    required this.weatherCode,
    required this.precipitationProbability,
  });

  final double temperature;
  final int weatherCode;
  final int precipitationProbability;

  String get shortCondition {
    if (weatherCode == 0) return 'Cerah';
    if (weatherCode <= 3) return 'Berawan';
    if (weatherCode <= 48) return 'Berkabut';
    if (weatherCode <= 67) return 'Hujan';
    if (weatherCode <= 82) return 'Hujan lokal';
    return 'Badai';
  }

  factory WeatherInfo.fromOpenMeteoJson(Map<String, dynamic> json) {
    final current = (json['current'] as Map<String, dynamic>?) ?? {};
    final hourly = (json['hourly'] as Map<String, dynamic>?) ?? {};
    final probs = (hourly['precipitation_probability'] as List?) ?? [];

    final firstProb = probs.isNotEmpty && probs.first is num
        ? (probs.first as num).round()
        : 0;

    return WeatherInfo(
      temperature: ((current['temperature_2m'] as num?) ?? 0).toDouble(),
      weatherCode: ((current['weather_code'] as num?) ?? 0).toInt(),
      precipitationProbability: firstProb,
    );
  }

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      temperature: (json['temperature'] as num).toDouble(),
      weatherCode: (json['weatherCode'] as num).toInt(),
      precipitationProbability: (json['precipitationProbability'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'weatherCode': weatherCode,
      'precipitationProbability': precipitationProbability,
    };
  }
}
