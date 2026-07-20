import 'package:flutter/material.dart';
import '../theme.dart';

/// The location + temperature card shown near the top of Home.
class WeatherCard extends StatelessWidget {
  final String location;
  final int temperatureC;
  final String condition;

  const WeatherCard({
    super.key,
    required this.location,
    required this.temperatureC,
    required this.condition,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.weatherCardGradient,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(location,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        )),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$temperatureC°',
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 4, left: 2),
                      child: Text(
                        'C',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(condition,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    )),
              ],
            ),
          ),
          const _WeatherIcon(),
        ],
      ),
    );
  }
}

/// Simple sun-behind-cloud glyph, drawn with stock Material icons
/// stacked so we don't need an external icon asset.
class _WeatherIcon extends StatelessWidget {
  const _WeatherIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            left: 4,
            child: Icon(Icons.wb_sunny_rounded,
                size: 34, color: AppColors.sun),
          ),
          Positioned(
            bottom: 4,
            child: Icon(Icons.cloud_rounded,
                size: 40, color: AppColors.cloud),
          ),
        ],
      ),
    );
  }
}
