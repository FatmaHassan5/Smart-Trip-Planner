import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_weather.dart';

/// WeatherService
///
/// مسؤول عن جلب الطقس الحالي لمدينة معينة من OpenWeatherMap،
/// باستخدام lat/lon (بنستخدم إحداثيات أول فندق في المدينة كمرجع،
/// لإن HotelsData أصلاً فيها lat/lng حقيقي لكل فندق).
///
/// بنستخدم endpoint "Current Weather Data" بتاع OpenWeatherMap:
/// https://api.openweathermap.org/data/2.5/weather
class WeatherService {
  WeatherService._();

  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  /// بيجيب الطقس الحالي بالإحداثيات (lat/lon) — أدق من البحث بالاسم
  /// لإن أسماء المدن ممكن تتكرر دوليًا (زي "Alexandria" اللي موجودة
  /// في مصر وفي الولايات المتحدة).
  static Future<CityWeather> fetchByCoordinates({
    required String apiKey,
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'units': 'metric', // درجة حرارة بالسيليزيوس مباشرة
      'appid': apiKey,
    });

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw WeatherException(
        'OpenWeatherMap request failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return CityWeather.fromJson(decoded);
  }

  /// نفس الحاجة بس بالاسم (fallback لو مفيش lat/lon لأي سبب).
  static Future<CityWeather> fetchByCityName({
    required String apiKey,
    required String city,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'q': city,
      'units': 'metric',
      'appid': apiKey,
    });

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw WeatherException(
        'OpenWeatherMap request failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return CityWeather.fromJson(decoded);
  }

  /// رابط أيقونة الطقس الرسمية من OpenWeatherMap (PNG شفاف، 2x للوضوح).
  static String iconUrl(String iconCode) =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';
}

class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);
  @override
  String toString() => 'WeatherException: $message';
}
