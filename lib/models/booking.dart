import 'package:flutter/foundation.dart';

/// Minimal info about the hotel the guest is booking.
/// Create one of these wherever your hotel list/details screen lives,
/// and pass it into BookingDetailsScreen when "Book Now" is tapped.
@immutable
class HotelInfo {
  final String name;
  final String location;
  final double pricePerNight;

  const HotelInfo({
    required this.name,
    required this.location,
    required this.pricePerNight,
  });
}

enum PaymentMethod { creditCard, cashOnArrival }

/// Everything collected on the Booking Details form.
/// Built inside BookingDetailsScreen once the guest taps "Confirm Booking",
/// then handed to BookingConfirmedScreen to render the summary.
@immutable
class BookingData {
  final HotelInfo hotel;
  final String guestName;
  final String email;
  final String phone;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final String specialRequests;
  final PaymentMethod paymentMethod;
  final double totalPrice;
  final String bookingId;

  const BookingData({
    required this.hotel,
    required this.guestName,
    required this.email,
    required this.phone,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.rooms,
    required this.specialRequests,
    required this.paymentMethod,
    required this.totalPrice,
    required this.bookingId,
  });

  int get nights => checkOut.difference(checkIn).inDays;
}