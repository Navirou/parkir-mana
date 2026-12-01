import 'package:flutter/material.dart';
import 'package:parkir_mana/app/data/models/weather_info.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';

class WeatherChip extends StatelessWidget {
  const WeatherChip({
    super.key,
    required this.weather,
    this.onTap,
    this.isLoading = false,
  });

  final WeatherInfo weather;
  final VoidCallback? onTap;
  final bool isLoading;

  IconData _iconForCode(int code) {
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code <= 3) return Icons.wb_cloudy_rounded;
    if (code <= 48) return Icons.cloud_rounded;
    if (code <= 82) return Icons.umbrella_rounded;
    return Icons.thunderstorm_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final tempText = '${weather.temperature.round()}°C';
    final rainText = '${weather.precipitationProbability}% hujan';

    return Tooltip(
      message:
          '${weather.shortCondition}, ${weather.temperature.toStringAsFixed(1)}°C, peluang hujan $rainText. Ketuk untuk muat ulang.',
      child: Semantics(
        button: onTap != null,
        label:
            'Cuaca ${weather.shortCondition}, $tempText, peluang hujan $rainText',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: isLoading ? null : onTap,
            borderRadius: AppRadii.brPill,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppBreakpoints.minTouchTarget,
                minWidth: AppBreakpoints.minTouchTarget,
              ),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: semantic.surfaceTonal,
                    borderRadius: AppRadii.brPill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLoading)
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.primary,
                          ),
                        )
                      else
                        Icon(
                          _iconForCode(weather.weatherCode),
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                      const SizedBox(width: 6),
                      Text(
                        '$tempText, ${weather.precipitationProbability}%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
