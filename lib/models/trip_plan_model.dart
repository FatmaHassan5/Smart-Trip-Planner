import 'generated_hotel.dart';

class TripPlan {
  final String city;
  final double budget;
  final int days;
  final GeneratedHotel hotel;
  final List<TripDay> itinerary;

  const TripPlan({
    required this.city,
    required this.budget,
    required this.days,
    required this.hotel,
    required this.itinerary,
  });

  factory TripPlan.fromJson(
    Map<String, dynamic> json, {
    required String city,
    required double budget,
    required int days,
  }) {
    final hotelJson = json['hotel'] as Map<String, dynamic>? ?? {};
    final itineraryJson = json['itinerary'] as List<dynamic>? ?? [];
    return TripPlan(
      city: city,
      budget: budget,
      days: days,
      hotel: GeneratedHotel.fromJson(hotelJson),
      itinerary: itineraryJson.map((d) => TripDay.fromJson(d as Map<String, dynamic>)).toList(),
    );
  }

  TripPlan copyWithHotelImage(String? imageUrl) {
    return TripPlan(
      city: city,
      budget: budget,
      days: days,
      hotel: hotel.copyWith(imageUrl: imageUrl),
      itinerary: itinerary,
    );
  }
}

class TripDay {
  final int dayNumber;
  final String title;
  final String theme;
  final bool isTopChoice;
  final String morningActivity;
  final String eveningActivity;

  const TripDay({
    required this.dayNumber,
    required this.title,
    required this.theme,
    required this.isTopChoice,
    required this.morningActivity,
    required this.eveningActivity,
  });

  factory TripDay.fromJson(Map<String, dynamic> json) {
    return TripDay(
      dayNumber: json['day'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      theme: json['theme'] as String? ?? '',
      isTopChoice: json['isTopChoice'] as bool? ?? false,
      morningActivity: json['morning'] as String? ?? '',
      eveningActivity: json['evening'] as String? ?? '',
    );
  }
}