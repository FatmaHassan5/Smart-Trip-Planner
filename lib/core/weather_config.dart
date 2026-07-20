/// WeatherConfig
///
/// ⚠️ ملف إعدادات مفتاح OpenWeatherMap API.
/// نفس فكرة GeminiConfig و PexelsConfig بالظبط — المفتاح بييجي من .env
/// مش مكتوب هنا في الكود.
///
/// 1. ضيفي في ملف .env (نفس الملف اللي فيه GEMINI_API_KEY و PEXELS_API_KEY):
///
///    OPENWEATHER_API_KEY=ضعي_المفتاح_هنا
///
/// المفتاح بتجيبيه من https://home.openweathermap.org/api_keys
/// (لو لسه عملتي أكونت جديد، المفتاح بياخد لحد ساعتين لغاية ما يتفعّل).
///
/// 2. .env أصلاً متضاف في pubspec.yaml وفي main.dart من إعداد Gemini،
///    فمش محتاجة تعملي حاجة زيادة هناك.
library;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class WeatherConfig {
  WeatherConfig._();

  static String get apiKey {
    final key = dotenv.env['OPENWEATHER_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception(
        'OPENWEATHER_API_KEY not found. Make sure .env file exists with '
        'OPENWEATHER_API_KEY=your_key and that dotenv.load() was called in main().',
      );
    }
    return key;
  }
}
