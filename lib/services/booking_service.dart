import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_record.dart';

/// كل التعامل مع Firestore خاص بالحجوزات
///
/// Structure في Firestore:
///   users/
///     {uid}/
///       bookings/
///         {bookingId}  ← كل حجز doc مستقل
class BookingService {
  BookingService._();

  static final _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('bookings');

  // ─────────────────────────────────────────
  //  حفظ حجز جديد
  // ─────────────────────────────────────────
  static Future<void> saveBooking({
    required String uid,
    required BookingRecord record,
  }) async {
    await _col(uid).doc(record.bookingId).set(record.toFirestore());
  }

  // ─────────────────────────────────────────
  //  جلب كل حجوزات اليوزر (مرتبة من الأحدث)
  // ─────────────────────────────────────────
  static Future<List<BookingRecord>> fetchBookings(String uid) async {
    final snap = await _col(uid)
        .orderBy('bookedAt', descending: true)
        .get();

    return snap.docs
        .map((doc) => BookingRecord.fromFirestore(doc.data()))
        .toList();
  }

  // ─────────────────────────────────────────
  //  Analytics
  // ─────────────────────────────────────────

  /// إجمالي عدد الحجوزات
  static int totalBookings(List<BookingRecord> bookings) => bookings.length;

  /// إجمالي المبلغ المنفق
  static double totalSpent(List<BookingRecord> bookings) =>
      bookings.fold(0, (sum, b) => sum + b.totalPrice);

  /// متوسط عدد الليالي لكل حجز
  static double avgNights(List<BookingRecord> bookings) {
    if (bookings.isEmpty) return 0;
    final total = bookings.fold(0, (sum, b) => sum + b.nights);
    return total / bookings.length;
  }

  /// أكثر فندق تم حجزه
  static String? topHotel(List<BookingRecord> bookings) {
    if (bookings.isEmpty) return null;
    final counts = <String, int>{};
    for (final b in bookings) {
      counts[b.hotelName] = (counts[b.hotelName] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  /// إنفاق شهري — للـ chart في الداشبورد
  /// Returns: { '2025-01': 450.0, '2025-03': 820.0, ... }
 static Map<String, double> monthlySpending(List<BookingRecord> bookings) {
  final map = <String, double>{};
  for (final b in bookings) {
    // ✅ checkIn بدل bookedAt
    final key =
        '${b.checkIn.year}-${b.checkIn.month.toString().padLeft(2, '0')}';
    map[key] = (map[key] ?? 0) + b.totalPrice;
  }
  final sorted = map.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  return Map.fromEntries(sorted);
}
  /// آخر N حجوزات للـ "Recent Activity"
  static List<BookingRecord> recentBookings(
    List<BookingRecord> bookings, {
    int limit = 5,
  }) =>
      bookings.take(limit).toList();
}