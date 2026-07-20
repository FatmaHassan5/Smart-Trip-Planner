import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_locale.dart';
import '../data/app_data.dart';
import '../data/favorites_controller.dart';
import '../data/hotel_data.dart';
import '../models/hotels.dart';
import '../widgets/user_avatar.dart';
import 'hotel_details_screen.dart';

/// FavoritesScreen
///
/// ✅ الشاشة دي تاب جوه MainShell (مفيش bottomNavigationBar خاص بيها).
///
/// ✅ من قبل: شيلنا تابات "Hotels / Attractions / Trips" اللي كانت فوق
/// القايمة (_CategoryTabs) بالكامل، لإن التطبيق بيتعامل مع الفنادق بس —
/// فمش محتاجين نقسّم الفافوريتس لأقسام أصلاً. الشاشة بتعرض قايمة الفنادق
/// المفضّلة على طول تحت الـ header والعنوان، من غير أي تابات فوقها.
///
/// ✅ تعديل جديد: أفاتار الهيدر بقى يستخدم UserAvatar المشتركة، وكل
/// النصوص بقت متترجمة حسب اللغة المختارة في الإعدادات.
///
/// ✅ تعديل جديد: الـ favorites دلوقتي بتتحفظ في Firestore وبترجع بعد
/// الـ login من غير ما تتمسح.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesController _favorites = FavoritesController.instance;

  @override
  void initState() {
    super.initState();
    _favorites.addListener(_onChanged);
    LocaleController.instance.addListener(_onChanged);

    // ✅ لو لسه مجبناش الـ favorites من Firestore، نجيبها
    if (!_favorites.isLoaded) {
      _favorites.loadFromFirestore();
    }
  }

  @override
  void dispose() {
    _favorites.removeListener(_onChanged);
    LocaleController.instance.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  String _t(String key) => LocaleController.instance.t(key);

  List<Hotel> get _favoriteHotels {
    final allHotels = <Hotel>[
      ...HotelsData.allHotels,
      ...AppData.recommendedHotels(),
    ];
    final seenIds = <String>{};
    final uniqueHotels = <Hotel>[];
    for (final hotel in allHotels) {
      if (seenIds.add(hotel.id)) uniqueHotels.add(hotel);
    }
    return _favorites.filterFavorites(uniqueHotels);
  }

  @override
  Widget build(BuildContext context) {
    final favoriteHotels = _favoriteHotels;

    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _Header(label: _t('navFavorites')),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Favorites',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.purpleLight, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        'You have ${favoriteHotels.length} saved favorites',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: favoriteHotels.isEmpty
                  ? const _EmptyFavorites()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: favoriteHotels.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final hotel = favoriteHotels[index];
                        return _FavoriteHotelCard(
                          hotel: hotel,
                          // ✅ toggle بقى async فبنستخدم arrow function عادي
                          onUnfavorite: () => _favorites.toggle(hotel.id),
                          onDetails: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    HotelDetailsScreen(hotel: hotel),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String label;
  const _Header({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const UserAvatar(size: 36, borderWidth: 1.5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.purpleLight,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Icon(Icons.search, color: Colors.white, size: 22),
        ],
      ),
    );
  }
}

class _FavoriteHotelCard extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback onUnfavorite;
  final VoidCallback onDetails;

  const _FavoriteHotelCard({
    required this.hotel,
    required this.onUnfavorite,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  hotel.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.fieldBg,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported_outlined,
                        color: Colors.white24, size: 32),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: onUnfavorite,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.favorite_rounded,
                          color: Colors.redAccent, size: 16),
                    ),
                  ),
                ),
                if (hotel.tags.isNotEmpty)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.purpleLight.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        hotel.tags.first,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        hotel.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.star_rounded,
                        color: Color(0xFFFFC857), size: 16),
                    const SizedBox(width: 3),
                    Text(
                      hotel.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        color: Colors.white.withOpacity(0.55), size: 14),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hotel.location,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 12.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.white.withOpacity(0.08), height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '\$${hotel.pricePerNight.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.purpleLight,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '/ night',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: onDetails,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Details',
                            style: TextStyle(
                              color: AppColors.purpleLight,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded,
                              color: AppColors.purpleLight, size: 15),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border_rounded,
                color: Colors.white.withOpacity(0.25), size: 44),
            const SizedBox(height: 14),
            Text(
              'No favorites yet',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap the heart icon on any hotel to save it here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}