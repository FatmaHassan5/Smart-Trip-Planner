import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../screens/hotel_list_screen.dart';
import '../theme.dart';

/// A single destination card: full-bleed image, dark gradient at the
/// bottom, city + country text on top. Used both in the horizontal
/// scroller on Home and the grid on the "All Destinations" page.
///
/// Tapping a card navigates to HotelListScreen showing hotels for
/// that destination's city.
class DestinationCard extends StatelessWidget {
  final Destination destination;
  final double width;
  final double height;

  const DestinationCard({
    super.key,
    required this.destination,
    this.width = 200,
    this.height = 270,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HotelListScreen(
              city: destination.city,
              country: destination.country,
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                destination.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.elevated,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported_outlined,
                      color: AppColors.textMuted),
                ),
              ),
              // Bottom gradient for text legibility.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.45, 1.0],
                    colors: [Colors.transparent, Color(0xBF000000)],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      destination.city,
                      style: AppTextStyles.cityName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      destination.country,
                      style: AppTextStyles.countryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}