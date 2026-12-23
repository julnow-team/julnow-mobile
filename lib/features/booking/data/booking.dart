import 'booking_dates.dart';
import 'booking_price.dart';

// Body of POST /api/bookings. No price: the server takes it from the listing.
class BookingRequest {
  const BookingRequest({
    required this.listingId,
    required this.startDate,
    required this.endDate,
    required this.adults,
    required this.children,
    required this.guestName,
    this.guestEmail,
    this.guestPhone,
  });

  final int listingId;
  final DateTime startDate;
  final DateTime endDate;
  final int adults;
  final int children;
  final String guestName;
  final String? guestEmail;
  final String? guestPhone;

  Map<String, dynamic> toJson() {
    return {
      'listingId': listingId,
      'startDate': apiDate(startDate),
      'endDate': apiDate(endDate),
      'adults': adults,
      'children': children,
      'guestName': guestName,
      'guestEmail': ?guestEmail,
      'guestPhone': ?guestPhone,
      'paymentMethod': 'PAY_AT_PROPERTY',
    };
  }
}

// Answer of POST /api/bookings, only the fields the app shows
class Booking {
  const Booking({
    required this.bookingCode,
    required this.listingTitle,
    required this.startDate,
    required this.endDate,
    required this.adults,
    required this.children,
    required this.price,
  });

  final String bookingCode; // without the #
  final String listingTitle;
  final DateTime startDate;
  final DateTime endDate;
  final int adults;
  final int children;
  final BookingPrice price;

  factory Booking.fromJson(Map<String, dynamic> json) {
    DateTime date(String key) => DateTime.parse('${json[key]}T00:00:00Z');
    int cents(String key) => toCents(json[key] as num);

    return Booking(
      bookingCode: json['bookingCode'] as String,
      listingTitle: json['listingTitle'] as String,
      startDate: date('startDate'),
      endDate: date('endDate'),
      adults: json['adults'] as int,
      children: json['children'] as int,
      price: BookingPrice(
        unitPrice: cents('unitPrice'),
        priceUnit: json['priceUnit'] as String,
        quantity: json['quantity'] as int,
        subtotal: cents('subtotal'),
        discount: cents('discountAmount'),
        fees: cents('taxesFees'),
        total: cents('total'),
      ),
    );
  }
}
