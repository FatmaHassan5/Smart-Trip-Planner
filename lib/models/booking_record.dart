import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking.dart'; // HotelInfo, PaymentMethod

/// سجل حجز واحد — بيتحفظ في Firestore تحت:
///   users/{uid}/bookings/{bookingId}
class BookingRecord {
  final String bookingId;
  final String hotelName;
  final String hotelLocation;
  final double pricePerNight;
  final int nights;
  final int guests;
  final int rooms;
  final double totalPrice;
  final PaymentMethod paymentMethod;
  final DateTime checkIn;
  final DateTime checkOut;
  final DateTime bookedAt;

  const BookingRecord({
    required this.bookingId,
    required this.hotelName,
    required this.hotelLocation,
    required this.pricePerNight,
    required this.nights,
    required this.guests,
    required this.rooms,
    required this.totalPrice,
    required this.paymentMethod,
    required this.checkIn,
    required this.checkOut,
    required this.bookedAt,
  });

  // ─── من BookingData (اللي بيجي من BookingDetailsScreen) ───
  factory BookingRecord.fromBookingData(BookingData data) {
    return BookingRecord(
      bookingId: data.bookingId,
      hotelName: data.hotel.name,
      hotelLocation: data.hotel.location,
      pricePerNight: data.hotel.pricePerNight,
      nights: data.nights,
      guests: data.guests,
      rooms: data.rooms,
      totalPrice: data.totalPrice,
      paymentMethod: data.paymentMethod,
      checkIn: data.checkIn,
      checkOut: data.checkOut,
      bookedAt: DateTime.now(),
    );
  }

  // ─── للحفظ في Firestore ───
  Map<String, dynamic> toFirestore() {
    return {
      'bookingId': bookingId,
      'hotelName': hotelName,
      'hotelLocation': hotelLocation,
      'pricePerNight': pricePerNight,
      'nights': nights,
      'guests': guests,
      'rooms': rooms,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod.name, // 'creditCard' أو 'cashOnArrival'
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'bookedAt': Timestamp.fromDate(bookedAt),
    };
  }

  // ─── من Firestore ───
  factory BookingRecord.fromFirestore(Map<String, dynamic> data) {
    return BookingRecord(
      bookingId: data['bookingId'] as String? ?? '',
      hotelName: data['hotelName'] as String? ?? '',
      hotelLocation: data['hotelLocation'] as String? ?? '',
      pricePerNight: (data['pricePerNight'] as num?)?.toDouble() ?? 0,
      nights: data['nights'] as int? ?? 1,
      guests: data['guests'] as int? ?? 1,
      rooms: data['rooms'] as int? ?? 1,
      totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0,
      paymentMethod: data['paymentMethod'] == 'cashOnArrival'
          ? PaymentMethod.cashOnArrival
          : PaymentMethod.creditCard,
      checkIn: (data['checkIn'] as Timestamp).toDate(),
      checkOut: (data['checkOut'] as Timestamp).toDate(),
      bookedAt: (data['bookedAt'] as Timestamp).toDate(),
    );
  }
}