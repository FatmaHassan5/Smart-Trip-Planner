/// CityWeather
///
/// شكل بسيط لبيانات الطقس الحالي لمدينة معينة، مرجوعة من
/// OpenWeatherMap Current Weather API.
class CityWeather {
  final double temperatureC;
  final double feelsLikeC;
  final String condition;   // مثال: "Clear", "Clouds", "Rain"
  final String description; // مثال: "clear sky", "scattered clouds"
  final String iconCode;    // كود الأيقونة بتاع OpenWeatherMap (مثال: "01d")
  final int humidity;
  final double windSpeed;

  const CityWeather({
    required this.temperatureC,
    required this.feelsLikeC,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
  });

  factory CityWeather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weather = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};

    return CityWeather(
      temperatureC: (main['temp'] as num?)?.toDouble() ?? 0,
      feelsLikeC: (main['feels_like'] as num?)?.toDouble() ?? 0,
      condition: weather['main'] as String? ?? '',
      description: weather['description'] as String? ?? '',
      iconCode: weather['icon'] as String? ?? '01d',
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0,
    );
  }
}
