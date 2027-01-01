import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/core/widgets/app_button.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';
import 'package:julnow_mobile/features/booking/data/booking.dart';
import 'package:julnow_mobile/features/booking/data/booking_repository.dart';
import 'package:julnow_mobile/features/booking/presentation/book_now_bar.dart';
import 'package:julnow_mobile/features/booking/presentation/booking_screen.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';

import '../../helpers/fake_adapter.dart';
import '../../helpers/fake_token_storage.dart';
import '../../helpers/listings.dart';
import '../../helpers/test_app.dart';

// Answer of the API, the amounts differ from the preview on purpose
final bookingJson = {
  'id': 5,
  'bookingCode': 'KH-230805',
  'listingId': 31,
  'listingTitle': 'Room near the river',
  'category': 'STAY',
  'startDate': '2027-01-20',
  'endDate': '2027-01-23',
  'adults': 1,
  'children': 0,
  'guestName': 'Sok Dara',
  'guestEmail': null,
  'guestPhone': null,
  'unitPrice': 60,
  'priceUnit': 'NIGHT',
  'quantity': 3,
  'subtotal': 180,
  'discountAmount': 0,
  'taxesFees': 9,
  'total': 189,
  'paymentMethod': 'PAY_AT_PROPERTY',
  'paymentStatus': 'UNPAID',
  'status': 'CONFIRMED',
  'createdAt': '2027-01-10T08:30:00Z',
};

class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository(this.answer);

  Future<Booking> Function(BookingRequest request) answer;
  final List<BookingRequest> requests = [];

  @override
  Future<BookingPage> getMine({int page = 0}) => throw UnimplementedError();

  @override
  Future<Booking> getById(int id) => throw UnimplementedError();

  @override
  Future<Booking> create(BookingRequest request) {
    requests.add(request);
    return answer(request);
  }
}

Future<FakeBookingRepository> pumpBooking(
  WidgetTester tester, {
  Future<Booking> Function(BookingRequest request)? answer,
  Map<String, dynamic> listing = const {
    'price': 50,
    'priceUnit': 'NIGHT',
    'maxGuests': 2,
  },
}) async {
  tester.view.physicalSize = const Size(440, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bookings = FakeBookingRepository(
    answer ?? (request) async => Booking.fromJson(bookingJson),
  );
  final listings = FakeListingRepository(
    (call) async => pageOf([]),
    detail: (id) async => sampleDetail(listing),
  );
  await pumpTestApp(
    tester,
    const BookingScreen(listingId: 31),
    overrides: [
      listingRepositoryProvider.overrideWithValue(listings),
      bookingRepositoryProvider.overrideWithValue(bookings),
      todayProvider.overrideWithValue(DateTime.utc(2027, 1, 10)),
      tokenStorageProvider.overrideWithValue(FakeTokenStorage('token')),
    ],
  );
  await tester.pumpAndSettle();
  return bookings;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder button(String label) => find.widgetWithText(FilledButton, label);

bool enabled(WidgetTester tester, String label) =>
    tester.widget<AppButton>(find.widgetWithText(AppButton, label)).onPressed !=
    null;

// Dates 20 to 23 Jan, then the guest name, to the confirm step
Future<void> fillToConfirm(WidgetTester tester) async {
  await tap(tester, find.text('20'));
  await tap(tester, find.text('23'));
  await tap(tester, button('Next'));
  await tester.enterText(find.byType(TextField).first, ' Sok Dara ');
  await tap(tester, button('Next'));
}

void main() {
  testWidgets('the start day looks selected while picking the end', (
    tester,
  ) async {
    await pumpBooking(tester);
    // The filled circle behind a day number
    Color? fill(String day) {
      final ink = tester.widget<Ink>(
        find.ancestor(of: find.text(day), matching: find.byType(Ink)).first,
      );
      return (ink.decoration as ShapeDecoration).color;
    }

    await tap(tester, find.text('20'));
    final primary = Theme.of(
      tester.element(find.text('20')),
    ).colorScheme.primary;
    expect(fill('20'), primary);

    await tap(tester, find.text('23'));
    expect(fill('20'), primary);
    expect(fill('23'), primary);
    expect(fill('22'), isNot(primary));
  });

  test('repository posts the request and reads the answer', () async {
    final adapter = FakeAdapter(statusCode: 201, body: jsonEncode(bookingJson));
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter;

    final booking = await BookingRepository(dio).create(
      BookingRequest(
        listingId: 31,
        startDate: DateTime.utc(2027, 1, 20),
        endDate: DateTime.utc(2027, 1, 23),
        adults: 1,
        children: 0,
        guestName: 'Sok Dara',
      ),
    );

    expect(adapter.requests.single.path, '/api/bookings');
    expect(adapter.requests.single.data, {
      'listingId': 31,
      'startDate': '2027-01-20',
      'endDate': '2027-01-23',
      'adults': 1,
      'children': 0,
      'guestName': 'Sok Dara',
      'paymentMethod': 'PAY_AT_PROPERTY',
    });
    expect(booking.bookingCode, 'KH-230805');
    expect(booking.price.total, 18900);
  });

  test('repository tells a timeout from no network', () async {
    Future<String> codeFor(DioExceptionType type) async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) => handler.reject(
              DioException(requestOptions: options, type: type),
            ),
          ),
        );
      try {
        await BookingRepository(dio).create(
          BookingRequest(
            listingId: 1,
            startDate: DateTime.utc(2027, 1, 1),
            endDate: DateTime.utc(2027, 1, 2),
            adults: 1,
            children: 0,
            guestName: 'A',
          ),
        );
      } on ApiException catch (e) {
        return e.code;
      }
      return '';
    }

    expect(
      await codeFor(DioExceptionType.receiveTimeout),
      BookingRepository.noAnswer,
    );
    expect(
      await codeFor(DioExceptionType.connectionError),
      ApiException.networkError,
    );
  });

  testWidgets('four steps, then the amounts of the API', (tester) async {
    final bookings = await pumpBooking(tester);
    expect(enabled(tester, 'Next'), isFalse);

    await fillToConfirm(tester);
    // Preview: 3 x 50 and 5% fee
    expect(find.text(r'$157.50'), findsOneWidget);
    expect(find.text('Pay at property'), findsOneWidget);

    await tap(tester, button('Confirm booking'));

    final sent = bookings.requests.single;
    expect(sent.guestName, 'Sok Dara');
    expect(sent.guestEmail, isNull);
    expect(sent.endDate, DateTime.utc(2027, 1, 23));
    expect(find.text('Booking confirmed!'), findsOneWidget);
    expect(find.text('#KH-230805'), findsOneWidget);
    expect(find.text(r'$189'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });

  testWidgets('other payment rows do not change the booking', (tester) async {
    final bookings = await pumpBooking(tester);
    await fillToConfirm(tester);

    for (final method in ['Credit/Debit card', 'ABA Pay', 'KHQR']) {
      await tap(tester, find.text(method));
      expect(find.byType(ComingSoonView), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
    expect(bookings.requests, isEmpty);
    await tap(tester, button('Confirm booking'));

    expect(
      bookings.requests.single.toJson()['paymentMethod'],
      'PAY_AT_PROPERTY',
    );
    await tap(tester, find.text('Download receipt'));
    expect(find.byType(ComingSoonView), findsOneWidget);
  });

  testWidgets('a double tap sends one booking', (tester) async {
    final answer = Completer<Booking>();
    final bookings = await pumpBooking(
      tester,
      answer: (request) => answer.future,
    );
    await fillToConfirm(tester);

    await tester.ensureVisible(button('Confirm booking'));
    await tester.tap(button('Confirm booking'));
    await tester.tap(button('Confirm booking'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(bookings.requests, hasLength(1));
    answer.complete(Booking.fromJson(bookingJson));
    await tester.pumpAndSettle();
  });

  testWidgets('taken dates go back to step 1, the form is kept', (
    tester,
  ) async {
    await pumpBooking(
      tester,
      answer: (request) async =>
          throw const ApiException(code: 'DATES_NOT_AVAILABLE'),
    );
    await fillToConfirm(tester);

    await tap(tester, button('Confirm booking'));

    expect(
      find.text('These dates are taken. Pick other dates.'),
      findsOneWidget,
    );
    expect(find.text('20-01-2027'), findsOneWidget);
    await tap(tester, button('Next'));
    expect(find.text(' Sok Dara '), findsOneWidget);
  });

  testWidgets('the user can try again when the listing was not checked', (
    tester,
  ) async {
    final bookings = await pumpBooking(
      tester,
      answer: (request) async =>
          throw const ApiException(code: 'LISTING_SERVICE_UNAVAILABLE'),
    );
    await fillToConfirm(tester);

    await tap(tester, button('Confirm booking'));
    await tap(tester, button('Confirm booking'));

    expect(bookings.requests, hasLength(2));
  });

  testWidgets('after a timeout the button is off', (tester) async {
    final bookings = await pumpBooking(
      tester,
      answer: (request) async =>
          throw const ApiException(code: BookingRepository.noAnswer),
    );
    await fillToConfirm(tester);

    await tap(tester, button('Confirm booking'));

    expect(bookings.requests, hasLength(1));
    expect(find.textContaining('You may already be booked'), findsOneWidget);
    expect(enabled(tester, 'Confirm booking'), isFalse);
  });

  testWidgets('a monthly listing picks a start and months', (tester) async {
    await pumpBooking(
      tester,
      listing: const {'price': 250, 'priceUnit': 'MONTH'},
    );

    await tap(tester, find.text('31'));
    expect(find.text('28-02-2027'), findsOneWidget);
    await tap(tester, find.byTooltip('More: Months'));
    expect(find.text('31-03-2027'), findsOneWidget);
  });

  testWidgets('guests stop at the limit of the listing', (tester) async {
    await pumpBooking(tester);

    await tap(tester, find.byTooltip('More: Adults'));
    await tap(tester, find.byTooltip('More: Children'));

    expect(find.text('2'), findsWidgets);
    final children = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, CupertinoIcons.plus).last,
    );
    expect(children.onPressed, isNull);
  });

  testWidgets('name is needed and a wrong email is refused', (tester) async {
    await pumpBooking(tester);
    await tap(tester, find.text('20'));
    await tap(tester, find.text('23'));
    await tap(tester, button('Next'));
    await tester.enterText(find.byType(TextField).at(1), 'dara@');

    await tap(tester, button('Next'));

    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Enter a valid email.'), findsOneWidget);
  });

  for (final (listing, reason) in [
    ({'availability': 'OCCUPIED'}, 'This listing is occupied now.'),
    ({'priceUnit': 'HOUR'}, "Hourly listings can't be booked yet."),
  ]) {
    testWidgets('Book now is off: $reason', (tester) async {
      await pumpTestApp(
        tester,
        BookNowBar(listing: sampleDetail(listing)),
        overrides: [tokenStorageProvider.overrideWithValue(FakeTokenStorage())],
      );

      expect(find.text(reason), findsOneWidget);
      expect(enabled(tester, 'Book now'), isFalse);
    });
  }
}
