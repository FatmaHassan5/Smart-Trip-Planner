import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/weather_config.dart';
import '../models/city_weather.dart';
import '../services/weather_service.dart';

/// CityWeatherCard
///
/// كارت طقس حي بيجيب بياناته لوحده من OpenWeatherMap عند ما يتعرض
/// على الشاشة (مش محتاج حد يمرر له بيانات جاهزة). تستخدمه
/// HotelListScreen عشان تعرض طقس المدينة فوق قايمة الفنادق.
///
/// بيتعامل مع 3 حالات: تحميل (شimmer-ish skeleton)، نجاح (بيانات
/// حقيقية + أيقونة من OpenWeatherMap)، وفشل (رسالة بسيطة + زرار إعادة
/// المحاولة) — من غير ما يكسر باقي الشاشة لو الـ API فشل.
class CityWeatherCard extends StatefulWidget {
  final String cityLabel; // الاسم المعروض، مثال: "Cairo, Egypt"
  final double latitude;
  final double longitude;

  const CityWeatherCard({
    super.key,
    required this.cityLabel,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<CityWeatherCard> createState() => _CityWeatherCardState();
}

class _CityWeatherCardState extends State<CityWeatherCard> {
  late Future<CityWeather> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<CityWeather> _fetch() {
    return WeatherService.fetchByCoordinates(
      apiKey: WeatherConfig.apiKey,
      latitude: widget.latitude,
      longitude: widget.longitude,
    );
  }

  void _retry() {
    setState(() {
      _future = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CityWeather>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _WeatherCardShell(child: _LoadingContent());
        }
        if (snapshot.hasError) {
          return _WeatherCardShell(
            child: _ErrorContent(onRetry: _retry),
          );
        }
        final weather = snapshot.data!;
        return _WeatherCardShell(
          child: _LoadedContent(cityLabel: widget.cityLabel, weather: weather),
        );
      },
    );
  }
}

// ══════════════════════════════════════════
//   Shared card shell (same visual language as the rest of the app)
// ══════════════════════════════════════════
class _WeatherCardShell extends StatelessWidget {
  final Widget child;
  const _WeatherCardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF241A3D), Color(0xFF1A1530)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: child,
    );
  }
}

// ══════════════════════════════════════════
//   Loading state
// ══════════════════════════════════════════
class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            color: AppColors.purpleLight,
            strokeWidth: 2.2,
          ),
        ),
        const SizedBox(width: 14),
        Text(
          'Fetching current weather...',
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13.5),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//   Error state
// ══════════════════════════════════════════
class _ErrorContent extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorContent({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.cloud_off_rounded, color: Colors.white.withOpacity(0.4), size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Weather unavailable right now',
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13.5),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.purpleLight,
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//   Loaded state — actual weather data
// ══════════════════════════════════════════
class _LoadedContent extends StatelessWidget {
  final String cityLabel;
  final CityWeather weather;

  const _LoadedContent({required this.cityLabel, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.white70),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      cityLabel,
                      style: const TextStyle(fontSize: 13, color: Colors.white70),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weather.temperatureC.round()}°',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 4, left: 2),
                    child: Text(
                      'C',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _capitalize(weather.description),
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _MiniStat(
                    icon: Icons.thermostat_rounded,
                    label: 'Feels ${weather.feelsLikeC.round()}°',
                  ),
                  const SizedBox(width: 14),
                  _MiniStat(
                    icon: Icons.water_drop_outlined,
                    label: '${weather.humidity}%',
                  ),
                  const SizedBox(width: 14),
                  _MiniStat(
                    icon: Icons.air_rounded,
                    label: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Image.network(
          WeatherService.iconUrl(weather.iconCode),
          width: 64,
          height: 64,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.cloud_rounded, color: Colors.white54, size: 48),
        ),
      ],
    );
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.purpleLight),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
      ],
    );
  }
}
