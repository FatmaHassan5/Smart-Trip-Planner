import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/app_locale.dart';
import '../core/weather_config.dart';
import '../data/app_data.dart';
import '../data/favorites_controller.dart';
import '../models/city_weather.dart';
import '../models/hotels.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/weather_service.dart';
import '../theme.dart';
import '../widgets/destination_card.dart';
import '../widgets/hotel_card.dart';
import '../widgets/hotel_filter_sheet.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/section_header.dart';
import '../widgets/user_avatar.dart';
import '../widgets/weather_card.dart';
import 'all_destinations_screen.dart';
import 'search_hotels_screen.dart';
import 'trip_planner_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── Hotels & Filters ──
  late List<Hotel> _hotels;
  HotelFilters _filters = const HotelFilters();
  int _quickActionIndex = -1;
  final FavoritesController _favorites = FavoritesController.instance;

  // ── User & Weather (من Firestore + API) ──
  UserModel? _user;
  CityWeather? _weather;
  bool _loadingUserData = true;

  @override
  void initState() {
    super.initState();
    _hotels = AppData.recommendedHotels();
    _favorites.addListener(_onFavChanged);
    LocaleController.instance.addListener(_onLocaleChanged);
    _loadUserAndWeather();
  }

  @override
  void dispose() {
    _favorites.removeListener(_onFavChanged);
    LocaleController.instance.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onFavChanged() => setState(() {});
  void _onLocaleChanged() => setState(() {});

  String _t(String key) => LocaleController.instance.t(key);

  // ── اسم اليوزر: Firestore → Firebase Auth → fallback ──
  String get _displayName {
    // أولوية 1: الاسم من Firestore
    if (_user?.name.isNotEmpty == true) {
      return _user!.name.split(RegExp(r'\s+')).first;
    }
    // أولوية 2: displayName من Firebase Auth (من وقت Sign Up)
    final authName = AuthService.instance.currentUser?.displayName?.trim();
    if (authName != null && authName.isNotEmpty) {
      return authName.split(RegExp(r'\s+')).first;
    }
    // أولوية 3: fallback مترجم
    return _t('traveler');
  }

  // ── جلب بيانات المستخدم من Firestore ثم الطقس ──
  Future<void> _loadUserAndWeather() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      // 1. جلب UserModel من Firestore
      final user = await UserService.getUser(uid);
      if (!mounted) return;
      setState(() => _user = user);

      // 2. جلب الطقس بناءً على مدينة المستخدم
      if (user != null && user.city.isNotEmpty) {
        final weather = await WeatherService.fetchByCityName(
          apiKey: WeatherConfig.apiKey,
          city: user.city,
        );
        if (!mounted) return;
        setState(() => _weather = weather);
      }
    } catch (e) {
      debugPrint('❌ Weather/User error: $e');
    } finally {
      if (mounted) setState(() => _loadingUserData = false);
    }
  }

  // ── Hotels Logic ──
  List<Hotel> get _visibleHotels {
    var list = _hotels.where((h) {
      final withinPrice = h.pricePerNight >= _filters.priceRange.start &&
          h.pricePerNight <= _filters.priceRange.end;
      final withinRating = h.rating >= _filters.minRating;
      return withinPrice && withinRating;
    }).toList();

    switch (_filters.sort) {
      case HotelSort.priceLowHigh:
        list.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
        break;
      case HotelSort.priceHighLow:
        list.sort((a, b) => b.pricePerNight.compareTo(a.pricePerNight));
        break;
      case HotelSort.ratingHighLow:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case HotelSort.recommended:
        break;
    }
    return list;
  }

  Future<void> _openFilters() async {
    final result = await showHotelFilterSheet(context, _filters);
    if (result != null) setState(() => _filters = result);
  }

  void _toggleFavorite(Hotel hotel) => _favorites.toggle(hotel.id);

  // ── Hotels → AllDestinationsScreen ──
  void _onHotelsTap() {
    setState(() => _quickActionIndex = 0);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AllDestinationsScreen()),
    );
  }

  // ── Sights / Dining → Coming Soon bottom sheet ──
  void _onComingSoonTap(int index, String label, IconData icon) {
    setState(() => _quickActionIndex = index);
    _showComingSoonSheet(label: label, icon: icon);
  }

  void _showComingSoonSheet({required String label, required IconData icon}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF12101F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accent.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: Icon(icon, color: AppColors.accent, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We\'re working on this feature.\nStay tuned for updates!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.accent.withOpacity(0.15),
                    foregroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: AppColors.accent.withOpacity(0.3),
                      ),
                    ),
                  ),
                  child: const Text(
                    'Got it',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      if (mounted) setState(() => _quickActionIndex = -1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleHotels = _visibleHotels;

    // بيانات الطقس: من API أو placeholder لو لسه بيحمّل
    final weatherLocation = _user?.city.isNotEmpty == true
        ? '${_user!.city}, ${_user!.country}'
        : null;
    final weatherTemp = _weather?.temperatureC.round();
    final weatherCondition = _weather?.description ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // ── Top Bar ──
            _TopBar(
              displayName: _displayName,
              greetingLabel: _t('welcomeBack'),
              onSearchTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchHotelsScreen()),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SearchBar(
                hint: _t('whereToNext'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchHotelsScreen()),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ── Weather Card: skeleton لو بيحمّل، وإلا بيانات حقيقية ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _loadingUserData
                  ? const _WeatherLoadingCard()
                  : WeatherCard(
                      location: weatherLocation ?? 'Your city',
                      temperatureC: weatherTemp ?? 0,
                      condition: weatherCondition.isNotEmpty
                          ? weatherCondition
                          : 'Loading...',
                    ),
            ),

            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: QuickActionsRow(items: [
                QuickActionItem(
                  icon: Icons.bed_rounded,
                  label: 'Hotels',
                  active: _quickActionIndex == 0,
                  onTap: _onHotelsTap,
                ),
                QuickActionItem(
                  icon: Icons.travel_explore_rounded,
                  label: 'Sights',
                  active: _quickActionIndex == 1,
                  onTap: () => _onComingSoonTap(
                    1,
                    'Sights & Attractions',
                    Icons.travel_explore_rounded,
                  ),
                ),
                QuickActionItem(
                  icon: Icons.restaurant_rounded,
                  label: 'Dining',
                  active: _quickActionIndex == 2,
                  onTap: () => _onComingSoonTap(
                    2,
                    'Dining & Restaurants',
                    Icons.restaurant_rounded,
                  ),
                ),
                QuickActionItem(
                  icon: Icons.auto_awesome_rounded,
                  label: 'AI Planner',
                  active: _quickActionIndex == 3,
                  onTap: () {
                    setState(() => _quickActionIndex = 3);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TripPlannerFormScreen(),
                      ),
                    );
                  },
                ),
              ]),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: _t('popularDestinations'),
                actionLabel: _t('seeAll'),
                onActionTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AllDestinationsScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 270,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: AppData.destinations.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) =>
                    DestinationCard(destination: AppData.destinations[index]),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: _t('recommended'),
                actionLabel:
                    _filters.isActive ? '${_t('filter')} •' : _t('filter'),
                onActionTap: _openFilters,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: visibleHotels.isEmpty
                  ? _EmptyHotelsState(label: _t('noStaysMatch'))
                  : Column(
                      children: [
                        for (int i = 0; i < visibleHotels.length; i++) ...[
                          if (i > 0) const SizedBox(height: 14),
                          HotelCard(
                            hotel: visibleHotels[i],
                            isFavorite:
                                _favorites.isFavorite(visibleHotels[i].id),
                            onFavoriteToggle: () =>
                                _toggleFavorite(visibleHotels[i]),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Weather Loading Skeleton
// ══════════════════════════════════════════
class _WeatherLoadingCard extends StatelessWidget {
  const _WeatherLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: AppColors.elevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFA855F7),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Empty Hotels State
// ══════════════════════════════════════════
class _EmptyHotelsState extends StatelessWidget {
  final String label;
  const _EmptyHotelsState({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              color: AppColors.textMuted, size: 30),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Top Bar
// ══════════════════════════════════════════
class _TopBar extends StatelessWidget {
  final String displayName;
  final String greetingLabel;
  final VoidCallback onSearchTap;

  const _TopBar({
    required this.displayName,
    required this.greetingLabel,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // ✅ UserAvatar بيعرض صورة البروفايل الحقيقية ويتحدث فورًا
              const UserAvatar(size: 46, borderWidth: 2),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greetingLabel, style: AppTextStyles.greeting),
                  // ✅ اسم من Firestore → Firebase Auth → fallback مترجم
                  Text(displayName, style: AppTextStyles.username),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: onSearchTap,
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Search Bar
// ══════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;
  const _SearchBar({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.elevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textMuted, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hint,
                style:
                    const TextStyle(color: AppColors.textMuted, fontSize: 15),
              ),
            ),
            const Icon(Icons.tune_rounded,
                color: Color.fromARGB(255, 229, 233, 248), size: 20),
          ],
        ),
      ),
    );
  }
}