import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/trip_plan_model.dart';

class OpenRouterService {
  OpenRouterService._();

  static const String _model = 'openrouter/free';
  static const String _endpoint = 'https://openrouter.ai/api/v1/chat/completions';

  // ─── Generate initial trip plan ──────────────────────────────────────────

  static Future<TripPlanSession> generateTripPlan({
    required String apiKey,
    required String city,
    required double budget,
    required int days,
  }) async {
    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': _systemInstruction(city: city)},
      {'role': 'user', 'content': _initialUserPrompt(city: city, budget: budget, days: days)},
    ];

    final json = await _callModel(apiKey: apiKey, messages: messages);
    messages.add({'role': 'assistant', 'content': jsonEncode(json)});

    final plan = TripPlan.fromJson(json, city: city, budget: budget, days: days);
    return TripPlanSession(plan: plan, history: messages);
  }

  // ─── Adjust existing trip plan ───────────────────────────────────────────

  static Future<TripPlanSession> adjustTripPlan({
    required String apiKey,
    required List<Map<String, dynamic>> history,
    required String userMessage,
    required String city,
    required double budget,
    required int days,
  }) async {
    final messages = List<Map<String, dynamic>>.from(history)
      ..add({'role': 'user', 'content': userMessage});

    final json = await _callModel(apiKey: apiKey, messages: messages);
    messages.add({'role': 'assistant', 'content': jsonEncode(json)});

    final plan = TripPlan.fromJson(json, city: city, budget: budget, days: days);
    return TripPlanSession(plan: plan, history: messages);
  }

  // ─── API call ─────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> _callModel({
    required String apiKey,
    required List<Map<String, dynamic>> messages,
  }) async {
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
        'HTTP-Referer': 'https://voyageai.app', // أي URL
        'X-Title': 'VoyageAI Trip Planner',
      },
      body: jsonEncode({
        'model': _model,
        'messages': messages,
        'temperature': 0.9,
        'response_format': {'type': 'json_object'},
      }),
    );

    if (response.statusCode != 200) {
      throw OpenRouterException(
          'OpenRouter request failed (${response.statusCode}): ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final content = decoded['choices'][0]['message']['content'] as String;

    // بعض الـ models بترجع JSON جوه markdown fences — بنشيلهم
    final cleaned = content
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  // ─── Prompts ──────────────────────────────────────────────────────────────

  static String _systemInstruction({required String city}) => '''
You are an expert travel concierge. Invent a single fictional but plausible boutique hotel for $city plus a day-by-day itinerary matching the user's budget.

Respond ONLY with valid JSON, no markdown, no extra text:

{
  "hotel": {
    "name": "hotel name",
    "location": "neighborhood in $city",
    "pricePerNight": 150,
    "rating": 4.7,
    "tags": ["Boutique", "Modern"],
    "facilities": ["WiFi", "Pool", "Spa"],
    "about": "2-3 sentence description"
  },
  "itinerary": [
    {
      "day": 1,
      "title": "Arrival & First Impressions",
      "theme": "Explore the city center",
      "isTopChoice": true,
      "morning": "specific morning activity in $city",
      "evening": "specific evening activity in $city"
    }
  ]
}

When adjusting: change ONLY what was asked, return the full JSON always.
''';

  static String _initialUserPrompt({
    required String city,
    required double budget,
    required int days,
  }) =>
      'Plan a $days-day trip to $city. Total budget: \$${budget.toStringAsFixed(0)}. Make each day unique in theme and pace. Use real landmarks in $city.';
}

class TripPlanSession {
  final TripPlan plan;
  final List<Map<String, dynamic>> history;
  const TripPlanSession({required this.plan, required this.history});
}

class OpenRouterException implements Exception {
  final String message;
  const OpenRouterException(this.message);
  @override
  String toString() => 'OpenRouterException: $message';
}