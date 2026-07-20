class GeneratedHotel {
  final String name;
  final String location;
  final double pricePerNight;
  final double rating;
  final List<String> tags;
  final List<String> facilities;
  final String about;
  final String? imageUrl;

  const GeneratedHotel({
    required this.name,
    required this.location,
    required this.pricePerNight,
    required this.rating,
    required this.tags,
    required this.facilities,
    required this.about,
    this.imageUrl,
  });

  factory GeneratedHotel.fromJson(Map<String, dynamic> json) {
    return GeneratedHotel(
      name: json['name'] as String? ?? '',
      location: json['location'] as String? ?? '',
      pricePerNight: (json['pricePerNight'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      tags: (json['tags'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      facilities: (json['facilities'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      about: json['about'] as String? ?? '',
    );
  }

  GeneratedHotel copyWith({String? imageUrl}) {
    return GeneratedHotel(
      name: name,
      location: location,
      pricePerNight: pricePerNight,
      rating: rating,
      tags: tags,
      facilities: facilities,
      about: about,
      imageUrl: imageUrl,
    );
  }
}