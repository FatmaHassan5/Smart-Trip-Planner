import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/generated_hotel.dart';

class UnsplashService {
  UnsplashService._();

  static Future<String?> fetchHotelImageUrl({
    required GeneratedHotel hotel,
    required String city,
  }) async {
    try {
      final accessKey = dotenv.env['UNSPLASH_ACCESS_KEY'];

      if (accessKey == null || accessKey.isEmpty) {
        return null;
      }

      final style =
          hotel.tags.isNotEmpty ? hotel.tags.first : 'luxury';

      final query = Uri.encodeComponent(
        '$style hotel $city',
      );

      final response = await http.get(
        Uri.parse(
          'https://api.unsplash.com/search/photos?query=$query&per_page=1',
        ),
        headers: {
          'Authorization': 'Client-ID $accessKey',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['results'] != null &&
            data['results'].isNotEmpty) {
          return data['results'][0]['urls']['regular'];
        }
      }

      return null;
    } catch (e) {
      print('Unsplash Error: $e');
      return null;
    }
  }
}