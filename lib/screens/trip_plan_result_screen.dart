import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/open_router_config.dart';
import '../services/open_router_service.dart';
import '../services/unsplash_service.dart';
import '../models/generated_hotel.dart';
import '../models/trip_plan_model.dart';

class TripPlanResultScreen extends StatefulWidget {
  final TripPlan initialPlan;
  final List<Map<String, dynamic>> initialHistory;
  final String city;
  final double budget;
  final int days;

  const TripPlanResultScreen({
    super.key,
    required this.initialPlan,
    required this.initialHistory,
    required this.city,
    required this.budget,
    required this.days,
  });

  @override
  State<TripPlanResultScreen> createState() => _TripPlanResultScreenState();
}

class _TripPlanResultScreenState extends State<TripPlanResultScreen> {
  late TripPlan _plan;
  late List<Map<String, dynamic>> _history;

  int? _expandedDay = 1;
  bool _isAdjusting = false;
  String? _adjustError;

  final TextEditingController _chatController = TextEditingController();
  final FocusNode _chatFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _plan = widget.initialPlan;
    _history = List.from(widget.initialHistory);
  }

  @override
  void dispose() {
    _chatController.dispose();
    _chatFocus.dispose();
    super.dispose();
  }

  Future<void> _sendAdjustment(String message) async {
    if (message.trim().isEmpty) return;
    _chatController.clear();
    _chatFocus.unfocus();

    setState(() {
      _isAdjusting = true;
      _adjustError = null;
    });

    try {
      final session = await OpenRouterService.adjustTripPlan(
        apiKey: OpenRouterConfig.apiKey,
        history: _history,
        userMessage: message,
        city: widget.city,
        budget: widget.budget,
        days: widget.days,
      );

    final imageUrl = await UnsplashService.fetchHotelImageUrl(
  hotel: session.plan.hotel,
  city: widget.city,
);

      if (!mounted) return;
      setState(() {
        _plan = session.plan.copyWithHotelImage(imageUrl);
        _history = session.history;
        _expandedDay = 1;
        _isAdjusting = false;
      });
    } catch (e) {
      debugPrint('❌ PLAN ADJUST ERROR: $e');
      if (!mounted) return;
      setState(() {
        _adjustError = 'Could not adjust plan. Please try again.';
        _isAdjusting = false;
      });
    }
  }

  void _onSuggestionTap(String suggestion) => _sendAdjustment(suggestion);

  void _showHotelDetails(BuildContext context, GeneratedHotel hotel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HotelDetailsSheet(hotel: hotel),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _ResultHeader(isAdjusting: _isAdjusting),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SummaryChips(plan: _plan),
                    const SizedBox(height: 24),
                    const _SectionTitle('Recommended Hotel'),
                    const SizedBox(height: 12),
                    _HotelCard(
                      hotel: _plan.hotel,
                      onViewDetails: () => _showHotelDetails(context, _plan.hotel),
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Your Itinerary'),
                    const SizedBox(height: 14),
                    ..._plan.itinerary.map(
                      (day) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _DayCard(
                          day: day,
                          isExpanded: _expandedDay == day.dayNumber,
                          heroImageUrl: _plan.hotel.imageUrl,
                          onTap: () => setState(() {
                            _expandedDay =
                                _expandedDay == day.dayNumber ? null : day.dayNumber;
                          }),
                        ),
                      ),
                    ),
                    if (_adjustError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _adjustError!,
                          style: const TextStyle(
                              color: AppColors.errorColor, fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _ChatBar(
              controller: _chatController,
              focusNode: _chatFocus,
              isLoading: _isAdjusting,
              onSuggestion: _onSuggestionTap,
              onSend: _sendAdjustment,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Hotel Details Bottom Sheet
// ══════════════════════════════════════════
class _HotelDetailsSheet extends StatelessWidget {
  final GeneratedHotel hotel;
  const _HotelDetailsSheet({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF12112A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  // ── صورة الفندق ──
                  if (hotel.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.network(
                        hotel.imageUrl!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 200,
                          color: AppColors.fieldBg,
                          alignment: Alignment.center,
                          child: const Icon(Icons.hotel_rounded,
                              color: Colors.white24, size: 48),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),

                  // ── اسم الفندق + تقييم ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          hotel.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.purpleLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded,
                                color: Colors.white, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              hotel.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // ── Location ──
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          color: Colors.white.withOpacity(0.5), size: 15),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hotel.location,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // ── Price ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '\$${hotel.pricePerNight.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.purpleLight,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ night',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Tags ──
                  if (hotel.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hotel.tags
                          .map((tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.purpleLight.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: AppColors.purpleLight
                                          .withOpacity(0.3)),
                                ),
                                child: Text(
                                  tag,
                                  style: const TextStyle(
                                    color: AppColors.purpleLight,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── About ──
                  const Text(
                    'About',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hotel.about,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Facilities ──
                  const Text(
                    'Facilities',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: hotel.facilities
                        .map((f) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.fieldBg,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: AppColors.fieldBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(_iconFor(f),
                                      color: AppColors.purpleLight, size: 15),
                                  const SizedBox(width: 7),
                                  Text(
                                    f,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 32),

                  // ── Close button ──
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purpleLight,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('wifi')) return Icons.wifi_rounded;
    if (lower.contains('pool')) return Icons.pool_rounded;
    if (lower.contains('gym') || lower.contains('fitness'))
      return Icons.fitness_center_rounded;
    if (lower.contains('spa')) return Icons.spa_rounded;
    if (lower.contains('restaurant') || lower.contains('dining'))
      return Icons.restaurant_rounded;
    if (lower.contains('park')) return Icons.local_parking_rounded;
    return Icons.check_circle_outline_rounded;
  }
}

// ══════════════════════════════════════════
//   Header
// ══════════════════════════════════════════
class _ResultHeader extends StatelessWidget {
  final bool isAdjusting;
  const _ResultHeader({required this.isAdjusting});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            ),
          ),
          const Text(
            'Your Trip Plan',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700),
          ),
          if (isAdjusting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  color: AppColors.purpleLight, strokeWidth: 2),
            )
          else
            const Icon(Icons.auto_awesome_rounded,
                color: AppColors.purpleLight, size: 20),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Summary Chips
// ══════════════════════════════════════════
class _SummaryChips extends StatelessWidget {
  final TripPlan plan;
  const _SummaryChips({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _Chip(icon: Icons.location_on_outlined, label: plan.city),
        _Chip(
            icon: Icons.account_balance_wallet_outlined,
            label: '\$${plan.budget.toStringAsFixed(0)}'),
        _Chip(
            icon: Icons.calendar_today_outlined,
            label: '${plan.days} Days'),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.purpleLight, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
          color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
    );
  }
}

// ══════════════════════════════════════════
//   Hotel Card
// ══════════════════════════════════════════
class _HotelCard extends StatelessWidget {
  final GeneratedHotel hotel;
  final VoidCallback onViewDetails;
  const _HotelCard({required this.hotel, required this.onViewDetails});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _HotelImage(imageUrl: hotel.imageUrl),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.purpleLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.white, size: 13),
                      const SizedBox(width: 3),
                      Text(
                        '${hotel.rating.toStringAsFixed(1)} Excellence',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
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
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '\$${hotel.pricePerNight.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppColors.purpleLight,
                              fontSize: 18,
                              fontWeight: FontWeight.w800),
                        ),
                        Text('/night',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        color: Colors.white.withOpacity(0.5), size: 13),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hotel.location,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (hotel.facilities.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: hotel.facilities
                        .take(3)
                        .map((f) => Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(_iconFor(f),
                                      color: Colors.white70, size: 15),
                                  const SizedBox(width: 5),
                                  Text(f,
                                      style: TextStyle(
                                          color:
                                              Colors.white.withOpacity(0.7),
                                          fontSize: 12.5)),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 14),
                // ── View Details ── شغّال دلوقتي ✅
                GestureDetector(
                  onTap: onViewDetails,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward,
                          color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('wifi')) return Icons.wifi_rounded;
    if (lower.contains('pool')) return Icons.pool_rounded;
    if (lower.contains('gym') || lower.contains('fitness'))
      return Icons.fitness_center_rounded;
    if (lower.contains('spa')) return Icons.spa_rounded;
    if (lower.contains('restaurant') || lower.contains('dining'))
      return Icons.restaurant_rounded;
    if (lower.contains('park')) return Icons.local_parking_rounded;
    return Icons.check_circle_outline_rounded;
  }
}

// ── Hotel image with skeleton ──
class _HotelImage extends StatelessWidget {
  final String? imageUrl;
  const _HotelImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _skeleton();
        },
        errorBuilder: (_, __, ___) => _skeleton(),
      );
    }
    return _skeleton();
  }

  Widget _skeleton() => Container(
        width: double.infinity,
        height: 190,
        color: AppColors.fieldBg,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hotel_rounded, color: Colors.white24, size: 36),
            SizedBox(height: 8),
            Text('Loading hotel photo...',
                style: TextStyle(color: Colors.white24, fontSize: 12)),
          ],
        ),
      );
}

// ══════════════════════════════════════════
//   Day Card
// ══════════════════════════════════════════
class _DayCard extends StatelessWidget {
  final TripDay day;
  final bool isExpanded;
  final String? heroImageUrl;
  final VoidCallback onTap;

  const _DayCard({
    required this.day,
    required this.isExpanded,
    required this.heroImageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded
              ? AppColors.purpleLight.withOpacity(0.5)
              : AppColors.cardBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (day.isTopChoice)
                    _TopChoiceBadge(dayNumber: day.dayNumber)
                  else
                    _DayNumberBox(dayNumber: day.dayNumber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (day.isTopChoice)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 4),
                            child: Text(
                              'TOP CHOICE',
                              style: TextStyle(
                                  color: AppColors.purpleLight,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8),
                            ),
                          ),
                        Text(
                          day.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700),
                        ),
                        Text(
                          day.theme,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (heroImageUrl != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        heroImageUrl!,
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: _ActivityCol(
                              icon: Icons.wb_sunny_outlined,
                              label: 'Morning',
                              text: day.morningActivity)),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _ActivityCol(
                              icon: Icons.nightlight_outlined,
                              label: 'Evening',
                              text: day.eveningActivity)),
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

class _DayNumberBox extends StatelessWidget {
  final int dayNumber;
  const _DayNumberBox({required this.dayNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.purpleLight.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        dayNumber.toString().padLeft(2, '0'),
        style: const TextStyle(
            color: AppColors.purpleLight,
            fontSize: 16,
            fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _TopChoiceBadge extends StatelessWidget {
  final int dayNumber;
  const _TopChoiceBadge({required this.dayNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.purpleLight.withOpacity(0.20),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        dayNumber.toString().padLeft(2, '0'),
        style: const TextStyle(
            color: AppColors.purpleLight,
            fontSize: 16,
            fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _ActivityCol extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  const _ActivityCol(
      {required this.icon, required this.label, required this.text});

  static const _yellow = Color(0xFFFFC857);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: _yellow, size: 15),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    color: _yellow,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12.5,
              height: 1.4),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//   Chat Bar
// ══════════════════════════════════════════
class _ChatBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLoading;
  final void Function(String) onSuggestion;
  final void Function(String) onSend;

  const _ChatBar({
    required this.controller,
    required this.focusNode,
    required this.isLoading,
    required this.onSuggestion,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border:
            Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _SuggChip(
                      label: 'Cheaper hotel?',
                      onTap: isLoading
                          ? null
                          : () => onSuggestion(
                              'Suggest a cheaper hotel option within my budget')),
                  const SizedBox(width: 8),
                  _SuggChip(
                      label: 'Best cafes?',
                      onTap: isLoading
                          ? null
                          : () => onSuggestion(
                              'Add the best local cafes to my daily itinerary')),
                  const SizedBox(width: 8),
                  _SuggChip(
                      label: 'More activities?',
                      onTap: isLoading
                          ? null
                          : () => onSuggestion(
                              'Add more interesting activities to each day')),
                  const SizedBox(width: 8),
                  _SuggChip(
                      label: 'Luxury upgrade?',
                      onTap: isLoading
                          ? null
                          : () => onSuggestion(
                              'Upgrade to a more luxurious hotel option')),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.fieldBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.fieldBorder),
                    ),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      enabled: !isLoading,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13.5),
                      cursorColor: AppColors.purpleLight,
                      decoration: InputDecoration(
                        hintText: isLoading
                            ? 'Adjusting your plan...'
                            : 'Ask AI to adjust your plan...',
                        hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 13.5),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: isLoading ? null : onSend,
                      textInputAction: TextInputAction.send,
                      maxLines: null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: isLoading ? null : () => onSend(controller.text),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isLoading
                          ? AppColors.purpleLight.withOpacity(0.4)
                          : AppColors.purpleLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.auto_awesome_rounded,
                            color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _SuggChip({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: onTap != null
              ? AppColors.fieldBg
              : AppColors.fieldBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
              color: onTap != null ? Colors.white : Colors.white38,
              fontSize: 12),
        ),
      ),
    );
  }
}