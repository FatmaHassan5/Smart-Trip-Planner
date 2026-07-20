import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_locale.dart';
import '../data/app_data.dart';
import '../data/favorites_controller.dart';
import '../data/hotel_data.dart';
import '../models/hotels.dart';
import '../models/booking_record.dart';
import '../services/booking_service.dart';
import 'hotel_details_screen.dart';
import 'search_hotels_screen.dart';
import 'trip_planner_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FavoritesController _favorites = FavoritesController.instance;

  List<BookingRecord> _bookings = [];
  bool _loadingBookings = true;

  @override
  void initState() {
    super.initState();
    _favorites.addListener(_onChanged);
    LocaleController.instance.addListener(_onChanged);
    _loadBookings();
  }

  @override
  void dispose() {
    _favorites.removeListener(_onChanged);
    LocaleController.instance.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  Future<void> _loadBookings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loadingBookings = false);
      return;
    }
    final result = await BookingService.fetchBookings(uid);

    // DEBUG — شوف الشهور الفعلية في الـ console
    for (final b in result) {
      debugPrint(
          '>>> ${b.hotelName} | bookedAt: ${b.bookedAt} | ${b.bookedAt.month}/${b.bookedAt.year}');
    }

    if (mounted) {
      setState(() {
        _bookings = result;
        _loadingBookings = false;
      });
    }
  }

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

  double get _averageNightlyPrice {
    final favs = _favoriteHotels;
    if (favs.isEmpty) return 0;
    return favs.fold<double>(0, (s, h) => s + h.pricePerNight) / favs.length;
  }

  String? get _topDestinationCity {
    final favs = _favoriteHotels;
    if (favs.isEmpty) return null;
    final counts = <String, int>{};
    for (final h in favs) counts[h.city] = (counts[h.city] ?? 0) + 1;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favoriteHotels;
    final recentFavs = favorites.reversed.take(4).toList();
    final topCity = _topDestinationCity;
    final avgPrice = _averageNightlyPrice;

    // ── Booking analytics ──
    final totalBookings = BookingService.totalBookings(_bookings);
    final totalSpent = BookingService.totalSpent(_bookings);
    final recentBookings = BookingService.recentBookings(_bookings, limit: 3);
    final topHotel = BookingService.topHotel(_bookings);
    final monthly = BookingService.monthlySpending(_bookings);

    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadBookings,
          color: AppColors.purpleLight,
          backgroundColor: AppColors.cardBg,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [

              // ── Header ──
              Text(
                _t('dashboard'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _t('dashboardGreeting'),
                style: TextStyle(
                    color: Colors.white.withOpacity(0.55), fontSize: 13.5),
              ),
              const SizedBox(height: 28),

              // ══════════════════════════════════
              //  SECTION 1 — Favorites Stats
              // ══════════════════════════════════
              _sectionTitle('❤️  ${_t('favoritesOverview')}'),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.favorite_rounded,
                      label: _t('totalFavorites'),
                      value: '${favorites.length}',
                      iconColor: const Color(0xFFEF4565),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.attach_money_rounded,
                      label: _t('avgNightlyPrice'),
                      value: avgPrice > 0
                          ? '\$${avgPrice.toStringAsFixed(0)}'
                          : '—',
                      iconColor: AppColors.purpleLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _StatCard(
                icon: Icons.location_on_rounded,
                label: _t('topDestination'),
                value: topCity ?? '—',
                iconColor: const Color(0xFFFFC857),
                fullWidth: true,
              ),

              const SizedBox(height: 28),

              // ══════════════════════════════════
              //  SECTION 2 — Booking Analytics
              // ══════════════════════════════════
              _sectionTitle('🏨  ${_t('bookingAnalytics')}'),
              const SizedBox(height: 14),

              if (_loadingBookings)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(
                        color: AppColors.purpleLight),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.confirmation_number_rounded,
                        label: _t('totalBookings'),
                        value: '$totalBookings',
                        iconColor: const Color(0xFF4ECDC4),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.paid_rounded,
                        label: _t('totalSpent'),
                        value: totalSpent > 0
                            ? '\$${totalSpent.toStringAsFixed(0)}'
                            : '—',
                        iconColor: const Color(0xFFFFB347),
                      ),
                    ),
                  ],
                ),
                if (topHotel != null) ...[
                  const SizedBox(height: 14),
                  _StatCard(
                    icon: Icons.star_rounded,
                    label: _t('mostBookedHotel'),
                    value: topHotel,
                    iconColor: const Color(0xFFFFC857),
                    fullWidth: true,
                  ),
                ],

                // ── Monthly spending chart ──
                if (monthly.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _MonthlyChart(data: monthly),
                ],

                // ── Recent bookings list ──
                if (recentBookings.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _sectionTitle('🕐  ${_t('recentBookings')}'),
                  const SizedBox(height: 14),
                  for (final b in recentBookings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BookingTile(record: b),
                    ),
                ],

                if (totalBookings == 0)
                  _emptyState(
                    icon: Icons.hotel_outlined,
                    message: _t('noBookingsYet'),
                  ),
              ],

              const SizedBox(height: 28),

              // ══════════════════════════════════
              //  SECTION 3 — Quick Actions
              // ══════════════════════════════════
              Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.auto_awesome_rounded,
                      label: _t('planNewTrip'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const TripPlannerFormScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.search_rounded,
                      label: _t('searchHotels'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const SearchHotelsScreen()),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ══════════════════════════════════
              //  SECTION 4 — Recent Favorites
              // ══════════════════════════════════
              _sectionTitle('🕐  ${_t('recentActivity')}'),
              const SizedBox(height: 14),

              if (recentFavs.isEmpty)
                _emptyState(
                  icon: Icons.favorite_border_rounded,
                  message: _t('noRecentActivity'),
                )
              else
                for (final hotel in recentFavs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RecentHotelTile(
                      hotel: hotel,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => HotelDetailsScreen(hotel: hotel)),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      );

  Widget _emptyState({required IconData icon, required String message}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white24, size: 32),
            const SizedBox(height: 10),
            Text(
              message,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 13.5),
            ),
          ],
        ),
      );
}

// ══════════════════════════════════════════
//  Monthly Line Chart
// ══════════════════════════════════════════
class _MonthlyChart extends StatelessWidget {
  final Map<String, double> data;
  const _MonthlyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();

    // لو شهر واحد بس، اعرض card بدل chart
    if (entries.length < 2) {
      return _singleMonthCard(entries.isEmpty ? null : entries.first);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Spending',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: CustomPaint(
              painter: _LineChartPainter(entries: entries),
              size: const Size(double.infinity, 160),
            ),
          ),
          const SizedBox(height: 8),
          // X-axis labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: entries.map((e) {
              const months = [
                '',
                'Jan',
                'Feb',
                'Mar',
                'Apr',
                'May',
                'Jun',
                'Jul',
                'Aug',
                'Sep',
                'Oct',
                'Nov',
                'Dec'
              ];
              final monthNum = int.tryParse(e.key.substring(5)) ?? 0;
              final label = monthNum > 0 && monthNum <= 12
                  ? months[monthNum]
                  : e.key.substring(5);
              return Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 9,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _singleMonthCard(MapEntry<String, double>? entry) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final monthNum =
        entry != null ? (int.tryParse(entry.key.substring(5)) ?? 0) : 0;
    final label =
        (entry != null && monthNum > 0 && monthNum <= 12) ? months[monthNum] : '—';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Spending',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded,
                  color: AppColors.purpleLight, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style:
                    TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
              ),
              const Spacer(),
              Text(
                entry != null ? '\$${entry.value.toStringAsFixed(0)}' : '—',
                style: const TextStyle(
                  color: AppColors.purpleLight,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Book across multiple months to see spending trends',
            style:
                TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Line Chart Painter
// ══════════════════════════════════════════
class _LineChartPainter extends CustomPainter {
  final List<MapEntry<String, double>> entries;
  _LineChartPainter({required this.entries});

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.length < 2) return;

    final maxVal =
        entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final safeMax = maxVal == 0 ? 1.0 : maxVal;

    const leftPad = 44.0;
    const topPad = 20.0;
    const rightPad = 8.0;
    const bottomPad = 0.0;

    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    // ── Grid lines + Y labels ──
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1;

    const steps = 4;
    for (int i = 0; i <= steps; i++) {
      final y = topPad + chartH - (i / steps) * chartH;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      final val = (i / steps) * safeMax;
      final label = val >= 1000
          ? '\$${(val / 1000).toStringAsFixed(0)}k'
          : '\$${val.toStringAsFixed(0)}';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 8),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // ── Compute points ──
    final points = <Offset>[];
    for (int i = 0; i < entries.length; i++) {
      final x = leftPad + (i / (entries.length - 1)) * chartW;
      final y = topPad + chartH - (entries[i].value / safeMax) * chartH * 0.9;
      points.add(Offset(x, y));
    }

    // ── Gradient fill ──
    final fillPath = Path()
      ..moveTo(points.first.dx, topPad + chartH)
      ..lineTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final cx = (prev.dx + curr.dx) / 2;
      fillPath.cubicTo(cx, prev.dy, cx, curr.dy, curr.dx, curr.dy);
    }

    fillPath
      ..lineTo(points.last.dx, topPad + chartH)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.purpleLight.withOpacity(0.3),
            AppColors.purpleLight.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill,
    );

    // ── Smooth line ──
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final cx = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(cx, prev.dy, cx, curr.dy, curr.dx, curr.dy);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.purpleLight
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ── Dots + value labels ──
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 5.5, Paint()..color = AppColors.cardBg);
      canvas.drawCircle(p, 4, Paint()..color = AppColors.purpleLight);

      final label = entries[i].value >= 1000
          ? '\$${(entries[i].value / 1000).toStringAsFixed(1)}k'
          : '\$${entries[i].value.toStringAsFixed(0)}';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: AppColors.purpleLight,
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      double dx = p.dx - tp.width / 2;
      dx = dx.clamp(leftPad, size.width - rightPad - tp.width);
      tp.paint(canvas, Offset(dx, p.dy - 18));
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter old) => old.entries != entries;
}

// ══════════════════════════════════════════
//  Booking Tile
// ══════════════════════════════════════════
class _BookingTile extends StatelessWidget {
  final BookingRecord record;
  const _BookingTile({required this.record});

  String _fmt(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${m[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.purpleLight.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.hotel_rounded,
                color: AppColors.purpleLight, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.hotelName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${_fmt(record.checkIn)} → ${_fmt(record.checkOut)}  •  ${record.nights} nights',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.45), fontSize: 11.5),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${record.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: AppColors.purpleLight,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2F1A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'CONFIRMED',
                  style: TextStyle(
                      color: Color(0xFF4ADE80),
                      fontSize: 9,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Stat Card
// ══════════════════════════════════════════
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final bool fullWidth;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.5), fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Quick Action Button
// ══════════════════════════════════════════
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.purpleDark, AppColors.purpleLight],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Recent Hotel Tile (Favorites)
// ══════════════════════════════════════════
class _RecentHotelTile extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback onTap;

  const _RecentHotelTile({required this.hotel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                hotel.image,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 56,
                  height: 56,
                  color: AppColors.fieldBg,
                  alignment: Alignment.center,
                  child: const Icon(Icons.hotel_outlined,
                      color: Colors.white24, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hotel.location,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.5), fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              '\$${hotel.pricePerNight.toStringAsFixed(0)}',
              style: const TextStyle(
                color: AppColors.purpleLight,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}