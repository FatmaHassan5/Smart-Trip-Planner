
import 'package:flutter_dotenv/flutter_dotenv.dart';

class OpenRouterConfig {
  OpenRouterConfig._();

  static String get apiKey {
    final key = dotenv.env['OPENROUTER_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('OPENROUTER_API_KEY not found in .env');
    }
    return key;
  }
}