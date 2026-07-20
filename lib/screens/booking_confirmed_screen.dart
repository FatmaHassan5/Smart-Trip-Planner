import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../app_gradients.dart';
import '../routes/app_routes.dart';

/// Shown right after the guest taps "Confirm Booking" on BookingDetailsScreen.
/// Receives the [booking] built there - no extra fetching needed here.
class BookingConfirmedScreen extends StatefulWidget {
  final BookingData booking;

  const BookingConfirmedScreen({super.key, required this.booking});

  @override
  State<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<BookingConfirmedScreen> {
  int _rating = 0;

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      backgroundColor: AppGradients.background,
      appBar: AppBar(
        backgroundColor: AppGradients.background,
        elevation: 0,
        leading: const BackButton(color: AppGradients.textPrimary),
        title: const Text('Booking Details', style: TextStyle(color: AppGradients.textPrimary)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.primary,
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF8A5CF6).withOpacity(0.45), blurRadius: 30, spreadRadius: 4),
                  ],
                ),
                child: const Icon(Icons.verified_outlined, color: Colors.white, size: 44),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: AppGradients.gradientText(
                const Text('Booking Confirmed!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'Thank you for choosing us for your next adventure',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppGradients.textMuted, fontSize: 13),
              ),
            ),
            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppGradients.panel,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppGradients.panelBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('DESTINATION', style: TextStyle(color: AppGradients.textMuted, fontSize: 11, letterSpacing: 0.5)),
                            const SizedBox(height: 4),
                            Text(booking.hotel.name, style: const TextStyle(color: AppGradients.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(booking.hotel.location, style: const TextStyle(color: AppGradients.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF24202F),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppGradients.panelBorder),
                        ),
                        child: const Text('CONFIRMED', style: TextStyle(color: Color(0xFFC9B6FF), fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('CHECK-IN', style: TextStyle(color: AppGradients.textMuted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(_formatDate(booking.checkIn), style: const TextStyle(color: AppGradients.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('CHECK-OUT', style: TextStyle(color: AppGradients.textMuted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(_formatDate(booking.checkOut), style: const TextStyle(color: AppGradients.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _infoChip(Icons.people_outline, '${booking.guests} Guests'),
                      const SizedBox(width: 10),
                      _infoChip(Icons.meeting_room_outlined, '${booking.rooms} Room${booking.rooms > 1 ? 's' : ''}'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _DottedDivider(),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('BOOKING ID', style: TextStyle(color: AppGradients.textMuted, fontSize: 11)),
                          const SizedBox(height: 4),
                          Text(booking.bookingId, style: const TextStyle(color: AppGradients.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.qr_code_2, color: Colors.black, size: 32),
                          ),
                          const SizedBox(height: 4),
                          const Text('SCAN FOR ENTRY', style: TextStyle(color: AppGradients.textMuted, fontSize: 9)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.favorite, color: Color(0xFFE879A8), size: 14),
                SizedBox(width: 6),
                Text('Wishing you a safe trip back home...', style: TextStyle(color: AppGradients.textMuted, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF24202F),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppGradients.panelBorder),
              ),
              child: Center(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: AppGradients.textPrimary, fontSize: 13),
                    children: const [
                      TextSpan(text: '\u{1F381}  Use code '),
                      TextSpan(text: 'WELCOME10', style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: ' on your next stay'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final filled = i < _rating;
                return IconButton(
                  onPressed: () => setState(() => _rating = i + 1),
                  icon: Icon(
                    filled ? Icons.star : Icons.star_border,
                    color: filled ? AppGradients.accent : AppGradients.textMuted,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),

            // ✅ بيمسح كل الشاشات ويروح للـ Home مباشرة
            GestureDetector(
              onTap: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: AppGradients.buttonDecoration(),
                alignment: Alignment.center,
                child: const Text('Back to Home', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppGradients.panelBorder),
              ),
              child: TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Hook this up to share_plus to share the booking.')),
                  );
                },
                icon: const Icon(Icons.share_outlined, color: AppGradients.textPrimary, size: 18),
                label: const Text('Share Booking', style: TextStyle(color: AppGradients.textPrimary, fontWeight: FontWeight.w600)),
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFF24202F), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppGradients.textMuted, size: 14),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: AppGradients.textPrimary, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Small dashed divider between the stay summary and the booking ID/QR row.
class _DottedDivider extends StatelessWidget {
  const _DottedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          children: List.generate(dashCount, (_) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: dashSpace / 2),
              child: Container(width: dashWidth, height: 1, color: AppGradients.panelBorder),
            );
          }),
        );
      },
    );
  }
}