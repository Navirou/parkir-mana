import 'package:flutter/material.dart';
import 'package:parkir_mana/app/data/models/weather_info.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';

class WeatherChip extends StatelessWidget {
  const WeatherChip({
    super.key,
    required this.weather,
    this.onTap,
  });

  final WeatherInfo weather;
  final VoidCallback? onTap;

  IconData _iconForCode(int code) {
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code <= 3) return Icons.wb_cloudy_outlined;
    if (code <= 48) return Icons.cloud_outlined;
    if (code <= 82) return Icons.umbrella_outlined;
    return Icons.thunderstorm_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final tempText = '${weather.temperature.round()}°C';
    final rainText = '${weather.precipitationProbability}% hujan';

    return Tooltip(
      message:
          '${weather.shortCondition}, ${weather.temperature.toStringAsFixed(1)}°C, peluang hujan $rainText',
      child: Material(
        color: semantic.surfaceTonal,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _iconForCode(weather.weatherCode),
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '$tempText, ${weather.precipitationProbability}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
