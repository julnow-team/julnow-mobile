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

// A booking from the API, only the fields the app shows
class Booking {
  const Booking({
    required this.id,
    required this.status,
    required this.guestName,
    this.guestEmail,
    this.guestPhone,
    required this.bookingCode,
    required this.listingTitle,
    required this.startDate,
    required this.endDate,
    required this.adults,
    required this.children,
    required this.price,
  });

  final int id;
  // PENDING, CONFIRMED, CHECKED_IN, COMPLETED or CANCELLED
  final String status;
  final String guestName;
  final String? guestEmail;
  final String? guestPhone;
  final String bookingCode; // without the #
  final String listingTitle;
  final DateTime startDate;
  final DateTime endDate;
  final int adults;
  final int children;
  final BookingPrice price;

  // The server does not set COMPLETED yet, so an old CONFIRMED one is past
  bool isPast(DateTime today) =>
      status == 'CONFIRMED' && endDate.isBefore(today);

  factory Booking.fromJson(Map<String, dynamic> json) {
    DateTime date(String key) => DateTime.parse('${json[key]}T00:00:00Z');
    int cents(String key) => toCents(json[key] as num);

    return Booking(
      id: json['id'] as int,
      status: json['status'] as String,
      guestName: json['guestName'] as String,
      guestEmail: json['guestEmail'] as String?,
      guestPhone: json['guestPhone'] as String?,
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

// One page of GET /api/bookings/me
class BookingPage {
  const BookingPage({
    required this.items,
    required this.page,
    required this.totalPages,
  });

  final List<Booking> items;
  final int page;
  final int totalPages;

  factory BookingPage.fromJson(Map<String, dynamic> json) {
    return BookingPage(
      items: [
        for (final item in json['items'] as List)
          Booking.fromJson(item as Map<String, dynamic>),
      ],
      page: json['page'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
