import 'package:flutter/material.dart';
import '../models/hotels.dart';
import '../theme.dart';

/// A single recommended-stay row: thumbnail, name, rating, price,
/// and a tappable heart to favorite/unfavorite.
class HotelCard extends StatelessWidget {
  final Hotel hotel;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const HotelCard({
    super.key,
    required this.hotel,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.asset(
              hotel.image,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 72,
                height: 72,
                color: AppColors.elevated,
                alignment: Alignment.center,
                child: const Icon(Icons.hotel_outlined,
                    color: AppColors.textMuted, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hotel.name,
                  style: AppTextStyles.hotelName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.star, size: 16),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${hotel.rating} (${hotel.reviewCount} reviews)',
                        style: AppTextStyles.ratingText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('\$${hotel.pricePerNight.toStringAsFixed(0)}',
                        style: AppTextStyles.price),
                    Text('/night', style: AppTextStyles.priceUnit),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onFavoriteToggle,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppColors.heart : AppColors.textSecondary,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }
}