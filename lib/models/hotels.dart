/// Hotel
///
/// شكل بيانات الفندق الواحد. كل مدينة فيها 3 فنادق (غالبًا) من
/// النوع ده. الفندق له صورة واحدة بس (image) بتتعرض في كارت
/// القائمة وفي أعلى شاشة التفاصيل بنفس الصورة بالظبط.
///
/// latitude و longitude بيتم استخدامهم لرسم خريطة الموقع الحقيقية
/// في شاشة تفاصيل الفندق (HotelDetailsScreen).
class Hotel {
  final String id;
  final String name;
  final String city;          // لازم يطابق اسم المدينة في HotelsData
  final String location;      // مكان الفندق (مثال: "Zamalek, Cairo")
  final double rating;
  final int reviewCount;
  final double pricePerNight;
  final String image;         // الصورة الوحيدة للفندق — تستخدم في الكارت وفي التفاصيل
  final List<String> tags;    // tags صغيرة تظهر على الكارت
  final List<HotelFacility> facilities; // facilities في شاشة التفاصيل
  final String about;
  final List<HotelReview> reviews;
  final double latitude;      // إحداثي خط العرض — لرسم الخريطة في شاشة التفاصيل
  final double longitude;     // إحداثي خط الطول — لرسم الخريطة في شاشة التفاصيل

  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.pricePerNight,
    required this.image,
    required this.tags,
    required this.facilities,
    required this.about,
    required this.reviews,
    required this.latitude,
    required this.longitude,
  });
}

/// عنصر facility واحد (أيقونة + اسم)، زي "Free WiFi" أو "Gym"
class HotelFacility {
  final String label;
  final String iconName; // اسم منطقي للأيقونة، بيتربط بـ IconData في الـ UI

  const HotelFacility({required this.label, required this.iconName});
}

/// تقييم/ريفيو واحد من مستخدم
class HotelReview {
  final String userName;
  final double rating;
  final String comment;

  const HotelReview({
    required this.userName,
    required this.rating,
    required this.comment,
  });
}