/// Represents a travel destination shown in "Popular Destinations" and
/// the "All Destinations" page.
class Destination {
  final String city;
  final String country;
  final String image;

  const Destination({
    required this.city,
    required this.country,
    required this.image,
  });
}
