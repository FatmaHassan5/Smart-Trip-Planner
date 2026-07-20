import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../app_gradients.dart';
import '../widgets/section_card.dart';
import 'booking_confirmed_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking_record.dart';
import '../services/booking_service.dart';

/// "Complete your reservation" form.
class BookingDetailsScreen extends StatefulWidget {
  final HotelInfo hotel;

  const BookingDetailsScreen({super.key, required this.hotel});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _requestsController = TextEditingController();

  DateTime? _checkIn;
  DateTime? _checkOut;
  int _guests = 2;
  int _rooms = 1;
  PaymentMethod _paymentMethod = PaymentMethod.creditCard;

  static const List<String> _quickTags = [
    'Non-smoking room',
    'High floor',
    'Extra bed',
  ];

  double get _totalPrice {
    final nights =
        (_checkIn != null && _checkOut != null) ? _checkOut!.difference(_checkIn!).inDays : 0;
    final safeNights = nights > 0 ? nights : 1;
    return widget.hotel.pricePerNight * safeNights * _rooms;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _requestsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final initial = isCheckIn
        ? (_checkIn ?? DateTime.now())
        : (_checkOut ?? (_checkIn ?? DateTime.now()).add(const Duration(days: 1)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked == null) return;

    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
        if (_checkOut != null && !_checkOut!.isAfter(picked)) {
          _checkOut = picked.add(const Duration(days: 1));
        }
      } else {
        _checkOut = picked;
      }
    });
  }

  Future<void> _confirmBooking() async {
    if (_nameController.text.trim().isEmpty || _checkIn == null || _checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in your name and stay dates.')),
      );
      return;
    }

    final booking = BookingData(
      hotel: widget.hotel,
      guestName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      checkIn: _checkIn!,
      checkOut: _checkOut!,
      guests: _guests,
      rooms: _rooms,
      specialRequests: _requestsController.text.trim(),
      paymentMethod: _paymentMethod,
      totalPrice: _totalPrice,
      bookingId: '#TRP-${1000 + DateTime.now().millisecond}',
    );

    // حفظ في Firestore
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await BookingService.saveBooking(
        uid: uid,
        record: BookingRecord.fromBookingData(booking),
      );
    }

    // ✅ push بدل pushReplacement عشان "Back to Home" يشتغل صح
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookingConfirmedScreen(booking: booking)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppGradients.background,
      appBar: AppBar(
        backgroundColor: AppGradients.background,
        elevation: 0,
        leading: const BackButton(color: AppGradients.textPrimary),
        title: const Text('Booking Details', style: TextStyle(color: AppGradients.textPrimary)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                children: [
                  AppGradients.gradientText(
                    const Text(
                      'Complete your\nreservation',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Review and finalize your travel details for a seamless experience.',
                    style: TextStyle(color: AppGradients.textMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  SectionCard(
                    icon: Icons.person_outline,
                    title: 'Guest Information',
                    child: Column(
                      children: [
                        _field('FULL NAME', _nameController, 'Enter your full name'),
                        const SizedBox(height: 14),
                        _field(
                          'EMAIL',
                          _emailController,
                          'email@example.com',
                          keyboard: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        _field(
                          'PHONE NUMBER',
                          _phoneController,
                          '+1 (555) 000-0000',
                          keyboard: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),

                  SectionCard(
                    icon: Icons.calendar_today_outlined,
                    title: 'Stay Details',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _dateField('CHECK-IN', _checkIn, () => _pickDate(isCheckIn: true)),
                            const SizedBox(width: 12),
                            _dateField('CHECK-OUT', _checkOut, () => _pickDate(isCheckIn: false)),
                          ],
                        ),
                        _counterRow(
                          'NUMBER OF GUESTS',
                          _guests,
                          () => setState(() => _guests = _guests > 1 ? _guests - 1 : 1),
                          () => setState(() => _guests++),
                        ),
                        _counterRow(
                          'NUMBER OF ROOMS',
                          _rooms,
                          () => setState(() => _rooms = _rooms > 1 ? _rooms - 1 : 1),
                          () => setState(() => _rooms++),
                        ),
                      ],
                    ),
                  ),

                  SectionCard(
                    icon: Icons.short_text,
                    title: 'Special Requests',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _requestsController,
                          maxLines: 3,
                          style: const TextStyle(color: AppGradients.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Tell us about any specific requirements...',
                            hintStyle: const TextStyle(color: Color(0xFF5C5870)),
                            filled: true,
                            fillColor: const Color(0xFF0F0C18),
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppGradients.panelBorder),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _quickTags.map((tag) {
                            return GestureDetector(
                              onTap: () {
                                final current = _requestsController.text;
                                setState(() {
                                  _requestsController.text =
                                      current.isEmpty ? tag : '$current, $tag';
                                });
                              },
                              child: _tagChip(tag),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  SectionCard(
                    icon: Icons.payment_outlined,
                    title: 'Payment Method',
                    child: Column(
                      children: [
                        _paymentTile('Credit Card', Icons.credit_card, PaymentMethod.creditCard),
                        _paymentTile(
                          'Cash on Arrival',
                          Icons.payments_outlined,
                          PaymentMethod.cashOnArrival,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              decoration: const BoxDecoration(
                color: AppGradients.background,
                border: Border(top: BorderSide(color: AppGradients.panelBorder)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('TOTAL PRICE', style: TextStyle(color: AppGradients.textMuted, fontSize: 11)),
                            Text('Includes taxes and fees', style: TextStyle(color: AppGradients.textMuted, fontSize: 11)),
                          ],
                        ),
                        Text(
                          '\$${_totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppGradients.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: _confirmBooking,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: AppGradients.buttonDecoration(),
                        alignment: Alignment.center,
                        child: const Text(
                          'Confirm Booking',
                          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, String hint, {TextInputType? keyboard}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppGradients.textMuted, fontSize: 11, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          style: const TextStyle(color: AppGradients.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF5C5870)),
            filled: true,
            fillColor: const Color(0xFF0F0C18),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppGradients.panelBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppGradients.accent),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dateField(String label, DateTime? value, VoidCallback onTap) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppGradients.textMuted, fontSize: 11, letterSpacing: 0.5)),
          const SizedBox(height: 6),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F0C18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppGradients.panelBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    value != null ? _formatDate(value) : 'mm/dd/yyyy',
                    style: TextStyle(
                      color: value != null ? AppGradients.textPrimary : const Color(0xFF5C5870),
                      fontSize: 13,
                    ),
                  ),
                  const Icon(Icons.calendar_today_outlined, color: AppGradients.textMuted, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _counterRow(String label, int value, VoidCallback onDecrement, VoidCallback onIncrement) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppGradients.textMuted, fontSize: 11, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              _counterButton(Icons.remove, onDecrement),
              Expanded(
                child: Center(
                  child: Text(
                    '$value',
                    style: const TextStyle(color: AppGradients.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              _counterButton(Icons.add, onIncrement, filled: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onTap, {bool filled = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          gradient: filled ? AppGradients.primary : null,
          color: filled ? null : const Color(0xFF24202F),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF24202F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppGradients.accent.withOpacity(0.4)),
      ),
      child: Text(label, style: const TextStyle(color: Color(0xFFC9B6FF), fontSize: 12)),
    );
  }

  Widget _paymentTile(String label, IconData icon, PaymentMethod method) {
    final selected = _paymentMethod == method;
    return InkWell(
      onTap: () => setState(() => _paymentMethod = method),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF0F0C18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppGradients.accent : AppGradients.panelBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppGradients.textPrimary, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(color: AppGradients.textPrimary, fontSize: 14))),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppGradients.accent : AppGradients.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}