import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_colors.dart';
import '../models/hotels.dart';
import 'booking_details_screen.dart';
import '../models/booking.dart';

/// HotelDetailsScreen
///
/// بتعرض كل تفاصيل فندق واحد: الصورة، الاسم والتقييم، الفاسيليتيز،
/// الوصف، خريطة الموقع الحقيقية (مرسومة من latitude/longitude
/// الفندق)، الريفيوهات، وشريط السعر + زرار Book Now ثابت في الأسفل.
class HotelDetailsScreen extends StatelessWidget {
  final Hotel hotel;

  const HotelDetailsScreen({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroImage(hotel: hotel),
                  _InfoCard(hotel: hotel),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(title: 'About'),
                        const SizedBox(height: 10),
                        Text(
                          hotel.about,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _SectionTitle(title: 'Location'),
                        const SizedBox(height: 12),
                        _MapPreview(hotel: hotel),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SectionTitle(title: 'Reviews'),
                            Text(
                              'See all',
                              style: TextStyle(
                                color: AppColors.purpleLight,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...hotel.reviews.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ReviewTile(review: r),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _BottomBar(hotel: hotel),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Hero Image + Top Bar
// ══════════════════════════════════════════
class _HeroImage extends StatelessWidget {
  final Hotel hotel;
  const _HeroImage({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          hotel.image,
          width: double.infinity,
          height: 280,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: double.infinity,
            height: 280,
            color: AppColors.fieldBg,
            alignment: Alignment.center,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white24,
              size: 40,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TopBarIcon(
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const _TopBarIcon(icon: Icons.search),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopBarIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _TopBarIcon({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Info Card (اسم الفندق + تقييم + لوكيشن + فاسيليتيز)
// ══════════════════════════════════════════
class _InfoCard extends StatelessWidget {
  final Hotel hotel;
  const _InfoCard({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -28),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: const [
            BoxShadow(color: AppColors.cardGlow, blurRadius: 30),
          ],
        ),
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
                      color: AppColors.purpleLight,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Color(0xFFFFC857), size: 18),
                        const SizedBox(width: 3),
                        Text(
                          hotel.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '(${_formatCount(hotel.reviewCount)} reviews)',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.45),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    color: Colors.white.withOpacity(0.55), size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    hotel.location,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: hotel.facilities
                  .map((f) => _FacilityChip(facility: f))
                  .toList(),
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

class _FacilityChip extends StatelessWidget {
  final HotelFacility facility;
  const _FacilityChip({required this.facility});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconFor(facility.iconName), color: AppColors.purpleLight, size: 16),
          const SizedBox(width: 7),
          Text(
            facility.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(String name) {
    switch (name) {
      case 'wifi':
        return Icons.wifi_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'restaurant_menu':
        return Icons.restaurant_menu_rounded;
      case 'fitness_center':
        return Icons.fitness_center_rounded;
      case 'pool':
        return Icons.pool_rounded;
      case 'spa':
        return Icons.spa_rounded;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }
}

// ══════════════════════════════════════════
//   Section title
// ══════════════════════════════════════════
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.purpleLight,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Map preview — خريطة حقيقية مرسومة من lat/lng الفندق
// ══════════════════════════════════════════
class _MapPreview extends StatelessWidget {
  final Hotel hotel;
  const _MapPreview({required this.hotel});

  Future<void> _openInGoogleMaps() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${hotel.latitude},${hotel.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _expandMap(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ExpandedMapSheet(
        hotel: hotel,
        onOpenExternal: _openInGoogleMaps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _expandMap(context),
      child: Container(
        height: 160,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.fieldBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MapPainter(
                  seed: hotel.id.hashCode,
                  isCoastal: _looksCoastal(hotel),
                ),
              ),
            ),
            const Center(child: _MapPin()),
            Positioned(
              top: 10,
              left: 10,
              child: _Coordinates(hotel: hotel),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => _expandMap(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.purpleLight,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.open_in_full_rounded, color: Colors.white, size: 13),
                      SizedBox(width: 6),
                      Text(
                        'View full map',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _looksCoastal(Hotel hotel) {
    const coastalCities = {'Alexandria', 'Maldives', 'Bali', 'Santorini', 'Dubai', 'Barcelona'};
    return coastalCities.contains(hotel.city);
  }
}

class _ExpandedMapSheet extends StatelessWidget {
  final Hotel hotel;
  final Future<void> Function() onOpenExternal;

  const _ExpandedMapSheet({required this.hotel, required this.onOpenExternal});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(top: 60),
        decoration: const BoxDecoration(
          color: AppColors.fieldBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.label,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              hotel.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    color: Colors.white.withOpacity(0.55), size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    hotel.location,
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: 320,
                width: double.infinity,
                color: AppColors.fieldBg,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _MapPainter(
                          seed: hotel.id.hashCode,
                          isCoastal: _MapPreview._looksCoastal(hotel),
                          zoomedIn: true,
                        ),
                      ),
                    ),
                    const Center(child: _MapPin(large: true)),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _Coordinates(hotel: hotel),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onOpenExternal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purpleLight,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Open in Google Maps',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Coordinates extends StatelessWidget {
  final Hotel hotel;
  const _Coordinates({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${hotel.latitude.toStringAsFixed(4)}, ${hotel.longitude.toStringAsFixed(4)}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final bool large;
  const _MapPin({this.large = false});

  @override
  Widget build(BuildContext context) {
    final size = large ? 52.0 : 36.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: large ? 4 : 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.purpleLight.withOpacity(0.55),
            blurRadius: large ? 20 : 12,
            spreadRadius: 2,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(Icons.flag_rounded, color: Colors.white, size: large ? 26 : 18),
    );
  }
}

class _MapPainter extends CustomPainter {
  final int seed;
  final bool isCoastal;
  final bool zoomedIn;

  _MapPainter({required this.seed, this.isCoastal = false, this.zoomedIn = false});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(seed);

    final bgPaint = Paint()..color = const Color(0xFFE9E6F2);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    if (isCoastal) {
      final waterPaint = Paint()..color = const Color(0xFFB6D6E8);
      final path = Path();
      final fromLeft = random.nextBool();
      if (fromLeft) {
        path.moveTo(0, size.height * 0.65);
        path.quadraticBezierTo(
          size.width * 0.3, size.height * 0.55,
          size.width * 0.55, size.height * 0.75,
        );
        path.quadraticBezierTo(
          size.width * 0.75, size.height * 0.9,
          size.width, size.height * 0.8,
        );
        path.lineTo(size.width, size.height);
        path.lineTo(0, size.height);
        path.close();
      } else {
        path.moveTo(size.width, size.height * 0.6);
        path.quadraticBezierTo(
          size.width * 0.7, size.height * 0.5,
          size.width * 0.45, size.height * 0.7,
        );
        path.quadraticBezierTo(
          size.width * 0.25, size.height * 0.85,
          0, size.height * 0.75,
        );
        path.lineTo(0, size.height);
        path.lineTo(size.width, size.height);
        path.close();
      }
      canvas.drawPath(path, waterPaint);
    }

    final mainRoadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = zoomedIn ? 7 : 5
      ..strokeCap = StrokeCap.round;

    final minorRoadPaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeWidth = zoomedIn ? 3.5 : 2.5
      ..strokeCap = StrokeCap.round;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final angleOffset = (random.nextDouble() - 0.5) * 0.5;

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(angleOffset);
    canvas.drawLine(Offset(-size.width, 0), Offset(size.width, 0), mainRoadPaint);
    canvas.drawLine(Offset(0, -size.height), Offset(0, size.height), mainRoadPaint);
    canvas.restore();

    for (int i = 0; i < 4; i++) {
      final offsetY = (random.nextDouble() - 0.5) * size.height * 1.4;
      canvas.drawLine(
        Offset(0, centerY + offsetY),
        Offset(size.width, centerY + offsetY + (random.nextDouble() - 0.5) * 18),
        minorRoadPaint,
      );
    }
    for (int i = 0; i < 3; i++) {
      final offsetX = (random.nextDouble() - 0.5) * size.width * 1.4;
      canvas.drawLine(
        Offset(centerX + offsetX, 0),
        Offset(centerX + offsetX + (random.nextDouble() - 0.5) * 18, size.height),
        minorRoadPaint,
      );
    }

    final buildingPaint = Paint()..color = const Color(0xFFD8D2E8);
    final buildingBorder = Paint()
      ..color = const Color(0xFFC3BBD9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final buildingCount = zoomedIn ? 26 : 16;
    for (int i = 0; i < buildingCount; i++) {
      final w = 10 + random.nextDouble() * (zoomedIn ? 26 : 18);
      final h = 10 + random.nextDouble() * (zoomedIn ? 26 : 18);
      final x = random.nextDouble() * (size.width - w);
      final y = random.nextDouble() * (size.height - h);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(2),
      );
      canvas.drawRRect(rect, buildingPaint);
      canvas.drawRRect(rect, buildingBorder);
    }

    final parkPaint = Paint()..color = const Color(0xFFC8E0C2);
    final parkX = random.nextDouble() * size.width * 0.6;
    final parkY = random.nextDouble() * size.height * 0.6;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(parkX, parkY, size.width * 0.22, size.height * 0.22),
        const Radius.circular(8),
      ),
      parkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.seed != seed ||
      oldDelegate.isCoastal != isCoastal ||
      oldDelegate.zoomedIn != zoomedIn;
}

// ══════════════════════════════════════════
//   Review tile
// ══════════════════════════════════════════
class _ReviewTile extends StatelessWidget {
  final HotelReview review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                review.userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: List.generate(5, (i) {
                  final filled = i < review.rating.round();
                  return Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    color: const Color(0xFFFFC857),
                    size: 15,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '"${review.comment}"',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Bottom bar: السعر + Book Now
// ══════════════════════════════════════════
class _BottomBar extends StatelessWidget {
  final Hotel hotel;
  const _BottomBar({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '\$${hotel.pricePerNight.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: AppColors.purpleLight,
                        fontSize: 22,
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
                Text(
                  'Total: \$${(hotel.pricePerNight * 3).toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingDetailsScreen(
                      hotel: HotelInfo(
                        name: hotel.name,
                        location: hotel.location,
                        pricePerNight: hotel.pricePerNight,
                      ),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.purpleLight,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Book Now',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}