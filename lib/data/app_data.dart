import '../models/destination.dart';
import '../models/hotels.dart';
import 'hotel_data.dart';

/// All app data lives here for now (no backend yet).
/// To use your own photos: drop the image file into assets/images/
/// and update the `image` path below, then run `flutter pub get`.
class AppData {
  AppData._();

  static const String imagesPath = 'assets/images';

  static final List<Destination> destinations = [
    const Destination(city: 'Paris', country: 'France', image: 'assets/images/paris.png'),
    const Destination(city: 'Bali', country: 'Indonesia', image: 'assets/images/Bali.png'),
    const Destination(city: 'Tokyo', country: 'Japan', image: 'assets/images/tokyo.png'),
    const Destination(city: 'Dubai', country: 'UAE', image: 'assets/images/Dubai.png'),
    const Destination(city: 'Rome', country: 'Italy', image: 'assets/images/roma.png'),
    const Destination(city: 'Santorini', country: 'Greece', image: 'assets/images/greece.png'),
    const Destination(city: 'New York', country: 'USA', image: 'assets/images/USA.png'),
    const Destination(city: 'Maldives', country: 'Maldives', image: 'assets/images/maldives.png'),
    const Destination(city: 'London', country: 'United Kingdom', image: 'assets/images/london.png'),
    const Destination(city: 'Barcelona', country: 'Spain', image: 'assets/images/Barcelona.png'),
    const Destination(city: 'Cairo', country: 'Egypt', image: 'assets/images/cairo.png'),
    const Destination(city: 'Alexandria', country: 'Egypt', image: 'assets/images/alex.png'),
  ];

  /// أيدي الفنادق اللي عايزين نعرضها في قسم "Recommended" بالهوم،
  /// مأخوذين من HotelsData.allHotels (نفس الفنادق المستخدمة في
  /// HotelListScreen و HotelDetailsScreen، فمفيش داتا مكررة).
  /// غيّري الأيدي دول لو عايزة فنادق تانية — كل الأيديز موجودة
  /// في data/hotel_data.dart (مثال: 'cairo_1', 'dubai_2', 'tokyo_1'...).
  static const List<String> _recommendedHotelIds = [
    'cairo_1', // The St. Regis Cairo
    'dubai_3', // Atlantis The Palm
    'paris_3', // Hôtel Lutetia
    'bali_2', // The Mulia Bali
  ];

  /// بيرجع نفس الفنادق دول من HotelsData.allHotels بالترتيب المحدد
  /// في _recommendedHotelIds. لو حد الأيديز مش موجود (مثلاً بعد تعديل
  /// hotel_data.dart) بنتجاهله بدل ما نكسر الشاشة.
  static List<Hotel> recommendedHotels() {
    final allHotels = HotelsData.allHotels;
    final byId = {for (final hotel in allHotels) hotel.id: hotel};

    return _recommendedHotelIds
        .map((id) => byId[id])
        .whereType<Hotel>()
        .toList();
  }

  static const String avatarImage = '$imagesPath/avatar.jpg';
}