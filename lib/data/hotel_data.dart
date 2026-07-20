import '../models/hotels.dart';

/// HotelsData
///
/// بيانات ثابتة (static) لكل الفنادق، متجمّعة حسب اسم المدينة.
/// كل فندق له صورة واحدة فقط (image) — حطي مسار صورتك الحقيقية
/// مكان الـ placeholder بنفس الاسم وهتشتغل على طول.
///
/// كل فندق دلوقتي ليه latitude/longitude حقيقيين، تستخدمهم
/// HotelDetailsScreen لرسم خريطة الموقع الفعلية.
///
/// مسارات الصور منظمة بالشكل: assets/images/hotels/<city>_<n>.jpg
class HotelsData {
  HotelsData._();

  static const Map<String, List<Hotel>> byCity = {
    'Cairo': _cairoHotels,
    'Alexandria': _alexandriaHotels,
    'London': _londonHotels,
    'Paris': _parisHotels,
    'Rome': _romeHotels,
    'Dubai': _dubaiHotels,
    'New York': _newYorkHotels,
    'Barcelona': _barcelonaHotels,
    'Maldives': _maldivesHotels,
    'Santorini': _santoriniHotels,
    'Tokyo': _tokyoHotels,
    'Bali': _baliHotels,
  };

  /// بيرجع كل فنادق مدينة معينة، أو list فاضية لو المدينة مش موجودة
  static List<Hotel> hotelsForCity(String city) {
    return byCity[city] ?? const [];
  }

    static List<Hotel> get allHotels =>
      byCity.values.expand((list) => list).toList();

}

// ══════════════════════════════════════════
//   🇪🇬 CAIRO
// ══════════════════════════════════════════
const _cairoHotels = <Hotel>[
  Hotel(
    id: 'cairo_1',
    name: 'The St. Regis Cairo',
    city: 'Cairo',
    location: 'Corniche El Nile, Cairo',
    rating: 4.9,
    reviewCount: 3120,
    pricePerNight: 780,
    image: 'assets/images/regiscairo.jpg',
    latitude: 30.061486844169472,
    longitude: 31.227884368753042,
    tags: ['Nile View', 'Luxury Stay', 'Free WiFi'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        "One of Cairo's most luxurious modern hotels, The St. Regis Cairo "
        'sits directly on the Nile Corniche and offers spacious rooms with '
        'sweeping river views. Guests enjoy elegant interiors, exceptional '
        'dining, and convenient access to both downtown Cairo and Zamalek.',
    reviews: [
      HotelReview(userName: 'Ahmed', rating: 5, comment: 'The Nile view from the room was incredible and the service was flawless.'),
      HotelReview(userName: 'Nadine', rating: 5, comment: 'Beautiful design, excellent breakfast, and a perfect location on the Corniche.'),
    ],
  ),
  Hotel(
    id: 'cairo_2',
    name: 'Four Seasons Hotel Cairo at Nile Plaza',
    city: 'Cairo',
    location: 'Garden City, Cairo',
    rating: 4.9,
    reviewCount: 3860,
    pricePerNight: 820,
    image: 'assets/images/fourcairo.jpg',
    latitude: 30.036211868626246,
    longitude: 31.229717630682376,
    tags: ['Nile View', 'Fine Dining', 'Spa'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        "Four Seasons Hotel Cairo at Nile Plaza is one of the city's "
        'best-known luxury addresses, offering panoramic Nile views from its '
        'prime Garden City location. The hotel combines refined rooms, '
        'multiple restaurants, and extensive wellness facilities for a '
        'polished city stay.',
    reviews: [
      HotelReview(userName: 'Karim', rating: 5, comment: 'Fantastic Nile views and some of the best dining options in Cairo.'),
      HotelReview(userName: 'Salma', rating: 5, comment: 'Elegant rooms, great spa, and consistently excellent service.'),
    ],
  ),
  Hotel(
    id: 'cairo_3',
    name: 'The Nile Ritz-Carlton, Cairo',
    city: 'Cairo',
    location: 'Tahrir Square, Cairo',
    rating: 4.8,
    reviewCount: 2970,
    pricePerNight: 760,
    image: 'assets/images/ritzcairo.jpg',
    latitude: 30.045953909993607,
    longitude: 31.232099473011775,
    tags: ['Nile View', 'Downtown', 'Pool'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        'Overlooking the Nile beside Tahrir Square, The Nile Ritz-Carlton, '
        'Cairo offers a prime downtown location close to museums, business '
        'districts, and cultural landmarks. The hotel blends contemporary '
        'luxury with classic hospitality and sweeping river views.',
    reviews: [
      HotelReview(userName: 'Youssef', rating: 5, comment: 'Perfect location next to Tahrir Square and the Nile.'),
      HotelReview(userName: 'Mariam', rating: 4, comment: 'Spacious rooms, great pool area, and easy access to downtown attractions.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇪🇬 ALEXANDRIA
// ══════════════════════════════════════════
const _alexandriaHotels = <Hotel>[
  Hotel(
    id: 'alexandria_1',
    name: 'Steigenberger Cecil Hotel Alexandria',
    city: 'Alexandria',
    location: 'Saad Zaghloul Square, Alexandria',
    rating: 4.7,
    reviewCount: 2340,
    pricePerNight: 220,
    image: 'assets/images/cecilalex.jpg',
    latitude: 31.200891946792254,
    longitude: 29.89843671534118,
    tags: ['Historic Hotel', 'City Center', 'Sea View'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Restaurant', iconName: 'restaurant_menu'),
    ],
    about:
        "Steigenberger Cecil Hotel is one of Alexandria's most iconic "
        'historic landmarks, welcoming guests since the early 20th century. '
        'Located in the heart of the city overlooking the Mediterranean, it '
        "offers classic elegance, rich heritage, and easy access to "
        "Alexandria's cultural attractions.",
    reviews: [
      HotelReview(userName: 'Omar', rating: 5, comment: 'Beautiful historic atmosphere and a perfect central location.'),
      HotelReview(userName: 'Nour', rating: 4, comment: 'The architecture and sea views were unforgettable.'),
    ],
  ),
  Hotel(
    id: 'alexandria_2',
    name: 'Four Seasons Hotel Alexandria at San Stefano',
    city: 'Alexandria',
    location: 'San Stefano, Alexandria',
    rating: 4.9,
    reviewCount: 3480,
    pricePerNight: 690,
    image: 'assets/images/fouralex.jpg',
    latitude: 31.24559899055362,
    longitude: 29.967174615341182,
    tags: ['Mediterranean View', 'Luxury Stay', 'Beach Access'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        "Located directly on Alexandria's Mediterranean coastline, Four "
        'Seasons Hotel Alexandria at San Stefano offers spacious '
        'accommodations, elegant interiors, and stunning sea views. Guests '
        "enjoy direct beach access, exceptional dining, and one of the "
        "city's most prestigious locations.",
    reviews: [
      HotelReview(userName: 'Mariam', rating: 5, comment: 'Amazing sea views and world-class service.'),
      HotelReview(userName: 'Karim', rating: 5, comment: 'The perfect place for a luxury stay in Alexandria.'),
    ],
  ),
  Hotel(
    id: 'alexandria_3',
    name: 'Helnan Palestine Hotel',
    city: 'Alexandria',
    location: 'Montaza Royal Gardens, Alexandria',
    rating: 4.8,
    reviewCount: 2120,
    pricePerNight: 320,
    image: 'assets/images/helnanalex.jpg',
    latitude: 31.2885401640029,
    longitude: 30.018222830682376,
    tags: ['Royal Gardens', 'Beachfront', 'Historic Setting'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        'Nestled within the historic Montaza Royal Gardens, Helnan Palestine '
        'Hotel combines beautiful Mediterranean views with a peaceful '
        'natural setting. The hotel is known for its unique location, '
        "private beach access, and proximity to Alexandria's famous Montaza "
        'landmarks.',
    reviews: [
      HotelReview(userName: 'Ahmed', rating: 5, comment: 'One of the most beautiful locations in Alexandria.'),
      HotelReview(userName: 'Salma', rating: 4, comment: 'Peaceful atmosphere with fantastic sea views.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇬🇧 LONDON
// ══════════════════════════════════════════
const _londonHotels = <Hotel>[
  Hotel(
    id: 'london_1',
    name: 'The Ritz London',
    city: 'London',
    location: 'Piccadilly, London',
    rating: 4.9,
    reviewCount: 2850,
    pricePerNight: 850,
    image: 'assets/images/ritzlondon.jpg',
    latitude: 51.50713830034053,
    longitude: -0.1416702153411849,
    tags: ['Luxury Stay', 'Fine Dining', 'City Center'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        'The Ritz London is one of the most iconic hotels in the city, '
        'known for its elegant architecture and timeless British style. '
        'Located in Piccadilly, it offers easy access to major attractions, '
        'shopping districts, and cultural landmarks while providing '
        'exceptional comfort and service.',
    reviews: [
      HotelReview(userName: 'James', rating: 5, comment: 'Outstanding service and a truly memorable experience in the heart of London.'),
      HotelReview(userName: 'Sophia', rating: 5, comment: 'Beautiful interiors, excellent dining, and a perfect location.'),
    ],
  ),
  Hotel(
    id: 'london_2',
    name: 'The Savoy',
    city: 'London',
    location: 'Strand, London',
    rating: 4.8,
    reviewCount: 2430,
    pricePerNight: 780,
    image: 'assets/images/luxurylondon.jpg',
    latitude: 51.51020281892781,
    longitude: -0.12052049999999995,
    tags: ['Historic Hotel', 'River Nearby', 'Fine Dining'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Gym', iconName: 'fitness_center'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        "The Savoy is one of London's most celebrated historic hotels, "
        'combining classic elegance with modern comfort. Situated near the '
        'River Thames and Covent Garden, it provides convenient access to '
        'theaters, restaurants, and popular city attractions.',
    reviews: [
      HotelReview(userName: 'Oliver', rating: 5, comment: 'Historic charm combined with outstanding hospitality.'),
      HotelReview(userName: 'Emily', rating: 4, comment: 'Excellent location and beautifully maintained rooms.'),
    ],
  ),
  Hotel(
    id: 'london_3',
    name: 'The Lanesborough',
    city: 'London',
    location: 'Hyde Park Corner, London',
    rating: 4.9,
    reviewCount: 1920,
    pricePerNight: 920,
    image: 'assets/images/hotellondon.jpg',
    latitude: 51.50282185474561,
    longitude: -0.1527196030263191,
    tags: ['Luxury Stay', 'Park View', 'Butler Service'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        'Overlooking Hyde Park, The Lanesborough offers refined '
        'accommodations with elegant interiors and personalized service. Its '
        "prime location provides easy access to London's luxury shopping "
        'areas, museums, and historic landmarks.',
    reviews: [
      HotelReview(userName: 'Charlotte', rating: 5, comment: 'Exceptional attention to detail and outstanding comfort.'),
      HotelReview(userName: 'William', rating: 5, comment: 'A perfect luxury stay with excellent service and a beautiful location.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇫🇷 PARIS
// ══════════════════════════════════════════
const _parisHotels = <Hotel>[
  Hotel(
    id: 'paris_1',
    name: 'Le Meurice',
    city: 'Paris',
    location: 'Rue de Rivoli, Paris',
    rating: 4.9,
    reviewCount: 2740,
    pricePerNight: 1050,
    image: 'assets/images/meuriceparis.jpg',
    latitude: 48.865280522414,
    longitude: 2.328061639141461,
    tags: ['Palace Hotel', 'Fine Dining', 'City View'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        "Le Meurice is one of Paris's most prestigious palace hotels, "
        'blending historic elegance with contemporary comfort. Located on '
        'Rue de Rivoli near the Tuileries Garden and the Louvre, it offers '
        'an exceptional stay in the heart of the city.',
    reviews: [
      HotelReview(userName: 'Sophie', rating: 5, comment: 'Elegant atmosphere and impeccable service throughout our stay.'),
      HotelReview(userName: 'Antoine', rating: 5, comment: 'Perfect location for exploring central Paris.'),
    ],
  ),
  Hotel(
    id: 'paris_2',
    name: 'Hôtel Plaza Athénée',
    city: 'Paris',
    location: 'Avenue Montaigne, Paris',
    rating: 4.9,
    reviewCount: 3150,
    pricePerNight: 1200,
    image: 'assets/images/paris2.jpg',
    latitude: 48.86636946620561,
    longitude: 2.3044380698239237,
    tags: ['Fashion District', 'Luxury Stay', 'Fine Dining'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        'Located on the famous Avenue Montaigne, Hôtel Plaza Athénée is '
        'closely associated with Parisian fashion and luxury. Guests enjoy '
        'elegant accommodations, world-class dining, and easy access to '
        'luxury boutiques and iconic landmarks.',
    reviews: [
      HotelReview(userName: 'Camille', rating: 5, comment: 'Beautiful rooms and an unforgettable Parisian experience.'),
      HotelReview(userName: 'Louis', rating: 5, comment: "Excellent service in one of the city's best locations."),
    ],
  ),
  Hotel(
    id: 'paris_3',
    name: 'Hôtel Lutetia',
    city: 'Paris',
    location: 'Saint-Germain-des-Prés, Paris',
    rating: 4.8,
    reviewCount: 1980,
    pricePerNight: 890,
    image: 'assets/images/zenturmparis.jpg',
    latitude: 48.85124884934467,
    longitude: 2.327192281470015,
    tags: ['Historic Hotel', 'Art Deco', 'City Center'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        "Hôtel Lutetia is the most famous historic hotel on Paris's Left "
        'Bank, known for its Art Deco architecture and cultural heritage. '
        'Located in Saint-Germain-des-Prés, it provides convenient access to '
        "galleries, cafés, and some of the city's most charming streets.",
    reviews: [
      HotelReview(userName: 'Marie', rating: 5, comment: 'Historic charm combined with modern comfort.'),
      HotelReview(userName: 'Pierre', rating: 4, comment: 'Wonderful neighborhood and exceptional hospitality.'),
    ],
  ),
];
// ══════════════════════════════════════════
//   🇮🇹 ROME
// ══════════════════════════════════════════
const _romeHotels = <Hotel>[
  Hotel(
    id: 'rome_1',
    name: 'Hotel de Russie',
    city: 'Rome',
    location: 'Via del Babuino, Rome',
    rating: 4.9,
    reviewCount: 2450,
    pricePerNight: 950,
    image: 'assets/images/rfhroma.jpg',
    latitude: 41.90994347123836,
    longitude: 12.477415181076049,
    tags: ['Historic Hotel', 'Luxury Stay', 'City Center'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Hotel de Russie is one of Rome's most prestigious luxury hotels, "
        'located between Piazza del Popolo and the Spanish Steps. Known for '
        'its elegant design and beautiful secret garden, it has long been a '
        'favorite destination for celebrities and international travelers.',
    reviews: [
      HotelReview(userName: 'Marco', rating: 5, comment: 'The secret garden is magical, and the staff treated us like royalty.'),
      HotelReview(userName: 'Giulia', rating: 5, comment: 'Perfectly located steps from the Spanish Steps, truly elegant.'),
    ],
  ),
  Hotel(
    id: 'rome_2',
    name: 'Hotel Eden',
    city: 'Rome',
    location: 'Via Ludovisi, Rome',
    rating: 4.8,
    reviewCount: 1980,
    pricePerNight: 890,
    image: 'assets/images/edenroma.jpg',
    latitude: 41.90399650373828,
    longitude: 12.482451703585806,
    tags: ['Rooftop Dining', 'City View', 'Luxury Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Perched on one of Rome's highest points, Hotel Eden is celebrated "
        'for its panoramic city views and refined Italian hospitality. '
        "Guests enjoy elegant rooms and easy access to Rome's historic "
        'landmarks.',
    reviews: [
      HotelReview(userName: 'Francesca', rating: 5, comment: 'The rooftop view over Rome at sunset was unforgettable.'),
      HotelReview(userName: 'Matteo', rating: 4, comment: 'Refined service and a wonderful dining experience.'),
    ],
  ),
  Hotel(
    id: 'rome_3',
    name: 'Hassler Roma',
    city: 'Rome',
    location: 'Spanish Steps, Rome',
    rating: 4.9,
    reviewCount: 2120,
    pricePerNight: 1020,
    image: 'assets/images/hasslerroma.jpg',
    latitude: 41.90616552857182,
    longitude: 12.483724894569862,
    tags: ['Historic Landmark', 'City View', 'Fine Dining'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Overlooking the famous Spanish Steps, Hassler Roma is one of the "
        "city's most iconic luxury hotels. It combines classic elegance with "
        'exceptional service in the heart of Rome.',
    reviews: [
      HotelReview(userName: 'Alessandro', rating: 5, comment: 'You cannot beat waking up right above the Spanish Steps.'),
      HotelReview(userName: 'Valentina', rating: 5, comment: 'Impeccable service and a truly classic Roman experience.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇦🇪 DUBAI
// ══════════════════════════════════════════
const _dubaiHotels = <Hotel>[
  Hotel(
    id: 'dubai_1',
    name: 'Burj Al Arab',
    city: 'Dubai',
    location: 'Jumeirah Beach, Dubai',
    rating: 4.9,
    reviewCount: 5200,
    pricePerNight: 1650,
    image: 'assets/images/dubai1.jpg',
    latitude: 25.141278040847663,
    longitude: 55.185214333250975,
    tags: ['Landmark Hotel', 'Beachfront', 'Luxury Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Recognized worldwide for its sail-shaped architecture, Burj Al "
        "Arab is a symbol of Dubai's luxury and innovation. The hotel offers "
        'stunning views of the Arabian Gulf and exceptional hospitality.',
    reviews: [
      HotelReview(userName: 'Faisal', rating: 5, comment: 'A once-in-a-lifetime stay, the service was beyond anything we expected.'),
      HotelReview(userName: 'Hannah', rating: 5, comment: 'Iconic, breathtaking, and worth every moment.'),
    ],
  ),
  Hotel(
    id: 'dubai_2',
    name: 'Atlantis The Royal',
    city: 'Dubai',
    location: 'Palm Jumeirah, Dubai',
    rating: 4.9,
    reviewCount: 3100,
    pricePerNight: 1450,
    image: 'assets/images/royaldubai.jpg',
    latitude: 25.138681078767316,
    longitude: 55.12766283616289,
    tags: ['Skyline View', 'Fine Dining', 'Luxury Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Atlantis The Royal is one of Dubai's newest luxury destinations, "
        'featuring striking architecture, world-class restaurants, and '
        'spectacular views of the city and sea.',
    reviews: [
      HotelReview(userName: 'Rashid', rating: 5, comment: 'The architecture alone makes this place unforgettable.'),
      HotelReview(userName: 'Olivia', rating: 5, comment: 'World-class dining and the skyline views are stunning at night.'),
    ],
  ),
  Hotel(
    id: 'dubai_3',
    name: 'Atlantis The Palm',
    city: 'Dubai',
    location: 'Palm Jumeirah, Dubai',
    rating: 4.8,
    reviewCount: 7400,
    pricePerNight: 980,
    image: 'assets/images/atlantisdubai.jpg',
    latitude: 25.130535110513915,
    longitude: 55.11709143616268,
    tags: ['Ocean View', 'Family Friendly', 'Landmark'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Located on the iconic Palm Jumeirah, Atlantis The Palm is one of "
        "Dubai's most famous resorts, known for its impressive architecture "
        'and waterfront setting.',
    reviews: [
      HotelReview(userName: 'Noor', rating: 5, comment: 'Perfect for families, the kids loved the waterpark access.'),
      HotelReview(userName: 'Daniel', rating: 4, comment: 'Huge property with incredible views of the Palm.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇺🇸 NEW YORK
// ══════════════════════════════════════════
const _newYorkHotels = <Hotel>[
  Hotel(
    id: 'newyork_1',
    name: 'The Plaza Hotel',
    city: 'New York',
    location: 'Fifth Avenue, New York',
    rating: 4.9,
    reviewCount: 4200,
    pricePerNight: 1100,
    image: 'assets/images/plazanew.jpg',
    latitude: 40.775457939236226,
    longitude: -73.96341013247795,
    tags: ['Historic Hotel', 'Central Park', 'Luxury Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "The Plaza Hotel is one of New York City's most legendary "
        'landmarks. Situated beside Central Park, it combines historic '
        'elegance with modern luxury.',
    reviews: [
      HotelReview(userName: 'Michael', rating: 5, comment: 'Stepping into the lobby feels like stepping into history.'),
      HotelReview(userName: 'Charlotte', rating: 5, comment: 'Steps from Central Park, the location cannot be beaten.'),
    ],
  ),
  Hotel(
    id: 'newyork_2',
    name: 'The Mark Hotel',
    city: 'New York',
    location: 'Upper East Side, New York',
    rating: 4.9,
    reviewCount: 1780,
    pricePerNight: 1350,
    image: 'assets/images/marknew.jpg',
    latitude: 40.761495388079105,
    longitude: -73.9746557189845,
    tags: ['Boutique Luxury', 'City View', 'Fine Dining'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        'The Mark Hotel is renowned for contemporary luxury and '
        'personalized service. Its Upper East Side location places guests '
        'close to museums, shopping, and Central Park.',
    reviews: [
      HotelReview(userName: 'Jessica', rating: 5, comment: 'Effortlessly chic, the design alone is worth the stay.'),
      HotelReview(userName: 'Ethan', rating: 5, comment: 'Personalized service that genuinely felt special.'),
    ],
  ),
  Hotel(
    id: 'newyork_3',
    name: 'The St. Regis New York',
    city: 'New York',
    location: 'Midtown Manhattan',
    rating: 4.8,
    reviewCount: 2240,
    pricePerNight: 1250,
    image: 'assets/images/stnew.jpg',
    latitude: 40.76156039912813,
    longitude: -73.97460207480802,
    tags: ['Historic Hotel', 'Luxury Stay', 'City Center'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        'A timeless New York landmark, The St. Regis New York is known for '
        'elegant accommodations, classic design, and exceptional service.',
    reviews: [
      HotelReview(userName: 'Ava', rating: 5, comment: 'Classic New York elegance with flawless attention to detail.'),
      HotelReview(userName: 'Benjamin', rating: 4, comment: 'Central location and exceptional service throughout our stay.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇪🇸 BARCELONA
// ══════════════════════════════════════════
const _barcelonaHotels = <Hotel>[
  Hotel(
    id: 'barcelona_1',
    name: 'Hotel Arts Barcelona',
    city: 'Barcelona',
    location: 'Barceloneta',
    rating: 4.8,
    reviewCount: 3250,
    pricePerNight: 720,
    image: 'assets/images/artbar.jpg',
    latitude: 41.38712911604973,
    longitude: 2.1963563233776835,
    tags: ['Sea View', 'Beachfront', 'Luxury Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Hotel Arts Barcelona is one of the city's most recognizable "
        'waterfront hotels, offering spectacular Mediterranean views and '
        'modern luxury.',
    reviews: [
      HotelReview(userName: 'Carlos', rating: 5, comment: 'Stunning sea views and the beach is literally steps away.'),
      HotelReview(userName: 'Laura', rating: 4, comment: 'Modern, sleek, and a fantastic beachfront location.'),
    ],
  ),
  Hotel(
    id: 'barcelona_2',
    name: 'Grand Hotel Central',
    city: 'Barcelona',
    location: 'Gothic Quarter',
    rating: 4.8,
    reviewCount: 2180,
    pricePerNight: 590,
    image: 'assets/images/grandbar.jpg',
    latitude: 41.38513156468884,
    longitude: 2.177808311730513,
    tags: ['Infinity Pool', 'Rooftop View', 'City Center'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        "Located in Barcelona's historic center, Grand Hotel Central is "
        'famous for its rooftop infinity pool and panoramic city views.',
    reviews: [
      HotelReview(userName: 'Marta', rating: 5, comment: 'That rooftop pool with views over the Gothic Quarter is unbeatable.'),
      HotelReview(userName: 'Javier', rating: 5, comment: 'Central, stylish, and perfect for exploring the old town on foot.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇲🇻 MALDIVES
// ══════════════════════════════════════════
const _maldivesHotels = <Hotel>[
  Hotel(
    id: 'maldives_1',
    name: 'Soneva Jani',
    city: 'Maldives',
    location: 'Noonu Atoll',
    rating: 5.0,
    reviewCount: 1650,
    pricePerNight: 2400,
    image: 'assets/images/sanevamal.jpg',
    latitude: 5.7207222301823455,
    longitude: 73.4149029492466,
    tags: ['Overwater Villa', 'Ocean View', 'Luxury Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        "Soneva Jani is one of the Maldives' most celebrated luxury "
        'resorts, famous for its overwater villas, crystal-clear lagoon, and '
        'exceptional privacy.',
    reviews: [
      HotelReview(userName: 'Isabella', rating: 5, comment: 'Waking up over crystal clear water every morning was surreal.'),
      HotelReview(userName: 'Lucas', rating: 5, comment: 'The most private and peaceful resort we have ever stayed at.'),
    ],
  ),
  Hotel(
    id: 'maldives_2',
    name: 'One&Only Reethi Rah',
    city: 'Maldives',
    location: 'North Malé Atoll',
    rating: 4.9,
    reviewCount: 2340,
    pricePerNight: 2150,
    image: 'assets/images/onemal.jpg',
    latitude: 4.520701513716154,
    longitude: 73.36689007992044,
    tags: ['Private Beach', 'Luxury Stay', 'Ocean View'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        "One&Only Reethi Rah is recognized as one of the world's premier "
        'honeymoon destinations, offering spacious villas and stunning ocean '
        'scenery.',
    reviews: [
      HotelReview(userName: 'Sophia', rating: 5, comment: 'The perfect honeymoon, the private beach was beyond beautiful.'),
      HotelReview(userName: 'Adam', rating: 5, comment: 'Spacious villas and the most attentive staff we have encountered.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇬🇷 SANTORINI
// ══════════════════════════════════════════
const _santoriniHotels = <Hotel>[
  Hotel(
    id: 'santorini_1',
    name: 'Canaves Oia Suites',
    city: 'Santorini',
    location: 'Oia, Santorini',
    rating: 4.9,
    reviewCount: 2110,
    pricePerNight: 1050,
    image: 'assets/images/cansant.jpg',
    latitude: 36.461908503738805,
    longitude: 25.383190240319017,
    tags: ['Caldera View', 'Sunset View', 'Infinity Pool'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        "Canaves Oia Suites is one of Santorini's most iconic hotels, "
        'offering breathtaking views of the caldera and world-famous '
        'sunsets.',
    reviews: [
      HotelReview(userName: 'Nikos', rating: 5, comment: 'The caldera view from our suite was simply unforgettable.'),
      HotelReview(userName: 'Helena', rating: 5, comment: 'Best sunset we have ever watched, from our own private terrace.'),
    ],
  ),
  Hotel(
    id: 'santorini_2',
    name: 'Esperas Hotel',
    city: 'Santorini',
    location: 'Oia, Santorini',
    rating: 4.8,
    reviewCount: 1560,
    pricePerNight: 820,
    image: 'assets/images/essant.jpg',
    latitude: 36.46130326277785,
    longitude: 25.372204096142553,
    tags: ['Sunset View', 'Sea View', 'Romantic Stay'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
    ],
    about:
        'Esperas Hotel is renowned for its spectacular sunset views and '
        'charming Cycladic architecture overlooking the Aegean Sea.',
    reviews: [
      HotelReview(userName: 'Maria', rating: 5, comment: 'The Cycladic architecture and sea views made this trip so romantic.'),
      HotelReview(userName: 'Dimitri', rating: 4, comment: 'Charming, intimate, and perfectly located for sunset watching.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇯🇵 TOKYO
// ══════════════════════════════════════════
const _tokyoHotels = <Hotel>[
  Hotel(
    id: 'tokyo_1',
    name: 'Aman Tokyo',
    city: 'Tokyo',
    location: 'Otemachi, Tokyo',
    rating: 4.9,
    reviewCount: 2040,
    pricePerNight: 1450,
    image: 'assets/images/amantokyo.jpg',
    latitude: 35.685575815500556,
    longitude: 139.76555522494138,
    tags: ['Skyline View', 'Luxury Stay', 'Spa'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        'Aman Tokyo combines minimalist Japanese design with modern '
        'luxury, offering panoramic views of the Tokyo skyline from the '
        'heart of the city.',
    reviews: [
      HotelReview(userName: 'Kenji', rating: 5, comment: 'The minimalist design and skyline views create such a calm atmosphere.'),
      HotelReview(userName: 'Hannah', rating: 5, comment: 'A true sanctuary in the middle of a busy city.'),
    ],
  ),
  Hotel(
    id: 'tokyo_2',
    name: 'Park Hyatt Tokyo',
    city: 'Tokyo',
    location: 'Shinjuku, Tokyo',
    rating: 4.8,
    reviewCount: 2780,
    pricePerNight: 980,
    image: 'assets/images/parktokyo.jpg',
    latitude: 35.68643964190861,
    longitude: 139.69045060960025,
    tags: ['Skyline View', 'Historic Hotel', 'Fine Dining'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        'Known worldwide from the film Lost in Translation, Park Hyatt '
        'Tokyo offers spacious rooms, exceptional dining, and iconic city '
        'views.',
    reviews: [
      HotelReview(userName: 'Yuki', rating: 5, comment: 'The view from the New York Bar at night is unforgettable.'),
      HotelReview(userName: 'Daniel', rating: 4, comment: 'Spacious rooms and impeccable service, exactly as expected.'),
    ],
  ),
];

// ══════════════════════════════════════════
//   🇮🇩 BALI
// ══════════════════════════════════════════
const _baliHotels = <Hotel>[
  Hotel(
    id: 'bali_1',
    name: 'Four Seasons Resort Bali at Sayan',
    city: 'Bali',
    location: 'Ubud, Bali',
    rating: 4.9,
    reviewCount: 2620,
    pricePerNight: 920,
    image: 'assets/images/fourbali.jpg',
    latitude: -8.500128993853941,
    longitude: 115.24151368180354,
    tags: ['Jungle View', 'Spa', 'Nature Retreat'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Spa', iconName: 'spa'),
    ],
    about:
        "Nestled among lush tropical landscapes, Four Seasons Resort Bali "
        "at Sayan is one of the world's most celebrated jungle retreats.",
    reviews: [
      HotelReview(userName: 'Made', rating: 5, comment: 'Falling asleep to the sound of the river below was magical.'),
      HotelReview(userName: 'Emma', rating: 5, comment: 'The most peaceful jungle escape we have ever experienced.'),
    ],
  ),
  Hotel(
    id: 'bali_2',
    name: 'The Mulia Bali',
    city: 'Bali',
    location: 'Nusa Dua, Bali',
    rating: 4.8,
    reviewCount: 3480,
    pricePerNight: 780,
    image: 'assets/images/muliabali.avif',
    latitude: -8.81697772135655,
    longitude: 115.22383565183253,
    tags: ['Beachfront', 'Luxury Stay', 'Ocean View'],
    facilities: [
      HotelFacility(label: 'Free WiFi', iconName: 'wifi'),
      HotelFacility(label: 'Breakfast Included', iconName: 'restaurant'),
      HotelFacility(label: 'Pool', iconName: 'pool'),
      HotelFacility(label: 'Fitness Center', iconName: 'fitness_center'),
    ],
    about:
        'The Mulia Bali is known for its beachfront location, elegant '
        "design, and world-class hospitality, making it one of Bali's "
        'premier luxury destinations.',
    reviews: [
      HotelReview(userName: 'Wayan', rating: 5, comment: 'Direct beach access and stunning sunsets every evening.'),
      HotelReview(userName: 'Olivia', rating: 4, comment: 'Elegant design and the staff went above and beyond.'),
    ],
  ),
];