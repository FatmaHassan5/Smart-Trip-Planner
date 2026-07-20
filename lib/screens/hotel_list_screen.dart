import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../data/favorites_controller.dart';
import '../data/hotel_data.dart';
import '../models/hotels.dart';
import '../widgets/city_weather_card.dart';
import 'hotel_details_screen.dart';

// ══════════════════════════════════════════
//   Enums للـ filter state
// ══════════════════════════════════════════
enum PriceSortOrder { none, highToLow, lowToHigh }

class HotelListScreen extends StatefulWidget {
  final String city;
  final String country;

  const HotelListScreen({
    super.key,
    required this.city,
    this.country = '',
  });

  @override
  State<HotelListScreen> createState() => _HotelListScreenState();
}

class _HotelListScreenState extends State<HotelListScreen> {
  PriceSortOrder _priceSort = PriceSortOrder.highToLow;
  double? _minRating; // null = كل الـ ratings

  List<Hotel> get _filteredHotels {
    final all = HotelsData.hotelsForCity(widget.city);

    // فلتر الـ rating
    var result = _minRating == null
        ? List<Hotel>.from(all)
        : all.where((h) => h.rating >= _minRating!).toList();

    // سورت الـ price
    if (_priceSort == PriceSortOrder.highToLow) {
      result.sort((a, b) => b.pricePerNight.compareTo(a.pricePerNight));
    } else if (_priceSort == PriceSortOrder.lowToHigh) {
      result.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
    }

    return result;
  }

  String get _priceSortLabel {
    switch (_priceSort) {
      case PriceSortOrder.highToLow:
        return 'Price: High to Low';
      case PriceSortOrder.lowToHigh:
        return 'Price: Low to High';
      case PriceSortOrder.none:
        return 'Price';
    }
  }

  String get _ratingLabel {
    if (_minRating == null) return 'Rating';
    return 'Rating: ${_minRating!.toStringAsFixed(1)}+';
  }

  bool get _ratingActive => _minRating != null;
  bool get _priceActive => _priceSort != PriceSortOrder.none;

  // ── Price bottom sheet ──
  void _showPriceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _SheetTitle(label: 'Sort by Price'),
                _SheetOption(
                  label: 'High to Low',
                  icon: Icons.arrow_downward_rounded,
                  selected: _priceSort == PriceSortOrder.highToLow,
                  onTap: () {
                    setState(() => _priceSort = PriceSortOrder.highToLow);
                    Navigator.pop(context);
                  },
                ),
                _SheetOption(
                  label: 'Low to High',
                  icon: Icons.arrow_upward_rounded,
                  selected: _priceSort == PriceSortOrder.lowToHigh,
                  onTap: () {
                    setState(() => _priceSort = PriceSortOrder.lowToHigh);
                    Navigator.pop(context);
                  },
                ),
                if (_priceActive)
                  _SheetOption(
                    label: 'Clear Sort',
                    icon: Icons.close_rounded,
                    selected: false,
                    isDestructive: true,
                    onTap: () {
                      setState(() => _priceSort = PriceSortOrder.none);
                      Navigator.pop(context);
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Rating bottom sheet ──
  void _showRatingSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _SheetTitle(label: 'Filter by Rating'),
                for (final rating in [4.9, 4.8, 4.7, 4.5])
                  _SheetOption(
                    label: '${rating.toStringAsFixed(1)}+ Stars',
                    icon: Icons.star_rounded,
                    selected: _minRating == rating,
                    onTap: () {
                      setState(() => _minRating = rating);
                      Navigator.pop(context);
                    },
                  ),
                if (_ratingActive)
                  _SheetOption(
                    label: 'Clear Filter',
                    icon: Icons.close_rounded,
                    selected: false,
                    isDestructive: true,
                    onTap: () {
                      setState(() => _minRating = null);
                      Navigator.pop(context);
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotels = _filteredHotels;
    final allHotels = HotelsData.hotelsForCity(widget.city);
    final subtitle =
        widget.country.isNotEmpty ? '${widget.city}, ${widget.country}' : widget.city;

    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _Header(subtitle: subtitle),
            const SizedBox(height: 16),

            if (allHotels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CityWeatherCard(
                  cityLabel: subtitle,
                  latitude: allHotels.first.latitude,
                  longitude: allHotels.first.longitude,
                ),
              ),

            const SizedBox(height: 18),

            // ── Filter Row (دلوقتي شغال!) ──
            _FilterRow(
              priceSortLabel: _priceSortLabel,
              ratingLabel: _ratingLabel,
              priceActive: _priceActive,
              ratingActive: _ratingActive,
              onPriceTap: _showPriceSheet,
              onRatingTap: _showRatingSheet,
              onFiltersTap: () {
                // ممكن تفتح full filters sheet هنا في المستقبل
              },
            ),

            const SizedBox(height: 16),

            Expanded(
              child: hotels.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: hotels.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final hotel = hotels[index];
                        return _HotelCard(
                          hotel: hotel,
                          onTap: () {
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

// ══════════════════════════════════════════
//   Header
// ══════════════════════════════════════════
class _Header extends StatelessWidget {
  final String subtitle;
  const _Header({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AVAILABLE STAYS',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.search, color: Colors.white, size: 22),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Filter Row — StatelessWidget بيستقبل callbacks
// ══════════════════════════════════════════
class _FilterRow extends StatelessWidget {
  final String priceSortLabel;
  final String ratingLabel;
  final bool priceActive;
  final bool ratingActive;
  final VoidCallback onPriceTap;
  final VoidCallback onRatingTap;
  final VoidCallback onFiltersTap;

  const _FilterRow({
    required this.priceSortLabel,
    required this.ratingLabel,
    required this.priceActive,
    required this.ratingActive,
    required this.onPriceTap,
    required this.onRatingTap,
    required this.onFiltersTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _FilterChip(
            icon: Icons.tune_rounded,
            label: 'Filters',
            onTap: onFiltersTap,
          ),
          const SizedBox(width: 10),
          _FilterChip(
            label: priceSortLabel,
            trailingIcon: Icons.keyboard_arrow_down_rounded,
            active: priceActive,
            onTap: onPriceTap,
          ),
          const SizedBox(width: 10),
          _FilterChip(
            label: ratingLabel,
            icon: ratingActive ? Icons.star_rounded : null,
            active: ratingActive,
            onTap: onRatingTap,
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Filter Chip — دلوقتي فيه onTap حقيقي!
// ══════════════════════════════════════════
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.onTap,
    this.icon,
    this.trailingIcon,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = AppColors.purpleDark.withOpacity(0.35);
    final activeBorder = AppColors.purpleLight;
    final inactiveBg = AppColors.fieldBg;
    final inactiveBorder = AppColors.fieldBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: AppColors.purpleLight.withOpacity(0.15),
        highlightColor: AppColors.purpleLight.withOpacity(0.08),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: active ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? activeBorder : inactiveBorder,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: active
                      ? AppColors.purpleLight
                      : Colors.white.withOpacity(0.7),
                  size: 16,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: active ? AppColors.purpleLight : Colors.white,
                  fontSize: 13,
                  fontWeight:
                      active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 4),
                Icon(
                  trailingIcon,
                  color: active
                      ? AppColors.purpleLight
                      : Colors.white.withOpacity(0.7),
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Sheet helpers
// ══════════════════════════════════════════
class _SheetTitle extends StatelessWidget {
  final String label;
  const _SheetTitle({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDestructive;
  final VoidCallback onTap;

  const _SheetOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Colors.redAccent
        : selected
            ? AppColors.purpleLight
            : Colors.white;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, color: AppColors.purpleLight, size: 20),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Hotel Card
// ══════════════════════════════════════════
class _HotelCard extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback onTap;

  const _HotelCard({required this.hotel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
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
              aspectRatio: 16 / 11,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    hotel.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.fieldBg,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white24,
                        size: 32,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.55),
                          ],
                          stops: const [0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _RatingBadge(rating: hotel.rating),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _FavoriteIcon(hotelId: hotel.id),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: hotel.tags
                          .take(2)
                          .map((t) => _Tag(label: t))
                          .toList(),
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
                  Text(
                    hotel.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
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
                  const SizedBox(height: 2),
                  Text(
                    '${_formatCount(hotel.reviewCount)} reviews',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '\$${hotel.pricePerNight.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.purpleLight,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ night',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatCount(int count) {
    if (count >= 1000) {
      final k = count / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return count.toString();
  }
}

// ══════════════════════════════════════════
//   Favorite Icon
// ══════════════════════════════════════════
class _FavoriteIcon extends StatefulWidget {
  final String hotelId;
  const _FavoriteIcon({required this.hotelId});

  @override
  State<_FavoriteIcon> createState() => _FavoriteIconState();
}

class _FavoriteIconState extends State<_FavoriteIcon> {
  final FavoritesController _fav = FavoritesController.instance;

  @override
  void initState() {
    super.initState();
    _fav.addListener(_rebuild);
  }

  @override
  void dispose() {
    _fav.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final isFav = _fav.isFavorite(widget.hotelId);
    return GestureDetector(
      onTap: () => _fav.toggle(widget.hotelId),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFav ? Colors.redAccent : Colors.white,
          size: 16,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Rating Badge
// ══════════════════════════════════════════
class _RatingBadge extends StatelessWidget {
  final double rating;
  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFC857), size: 14),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Tag
// ══════════════════════════════════════════
class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Empty State
// ══════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hotel_outlined,
              color: Colors.white.withOpacity(0.3), size: 36),
          const SizedBox(height: 12),
          Text(
            'No hotels match your filters',
            style:
                TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing the price or rating filter',
            style:
                TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
          ),
        ],
      ),
    );
  }
}