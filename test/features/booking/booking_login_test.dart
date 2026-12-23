import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/router/app_router.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/login_screen.dart';
import 'package:julnow_mobile/features/auth/presentation/session_provider.dart';
import 'package:julnow_mobile/features/booking/presentation/booking_screen.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/listings.dart';
import 'booking_screen_test.dart';

// The API by path. bookingStatus 401 means the token has expired.
class FakeApi implements HttpClientAdapter {
  int bookingStatus = 201;
  int bookingPosts = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    var status = 200;
    Object body = <dynamic>[];
    switch (options.path) {
      case '/api/listings/31':
        body = detailJson({'priceUnit': 'NIGHT', 'price': 50});
      case '/api/listings':
        body = {'items': <dynamic>[], 'page': 0, 'totalPages': 0};
      case '/api/auth/login':
        body = {'accessToken': 'new'};
      case '/api/bookings':
        bookingPosts++;
        status = bookingStatus;
        body = status == 201 ? bookingJson : {'code': 'UNAUTHORIZED'};
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late FakeApi api;
late ProviderContainer container;

Future<void> pumpApp(
  WidgetTester tester, {
  String? token,
  String path = '/listings/31',
}) async {
  tester.view.physicalSize = const Size(440, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'startSeen': true, 'language': 'en'});
  final prefs = await SharedPreferences.getInstance();
  api = FakeApi();
  container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      dioProvider.overrideWithValue(Dio()..httpClientAdapter = api),
      tokenStorageProvider.overrideWithValue(FakeTokenStorage(token)),
      todayProvider.overrideWithValue(DateTime.utc(2027, 1, 10)),
    ],
    retry: (retryCount, error) => null,
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const JulNowApp()),
  );
  await tester.pumpAndSettle();
  container.read(routerProvider).push(path);
  await tester.pumpAndSettle();
}

Future<void> logIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'dara@example.com');
  await tester.enterText(find.byType(TextField).last, 'password1');
  await tap(tester, button('Log in'));
}

void main() {
  testWidgets('a guest logs in and goes on to the booking', (tester) async {
    await pumpApp(tester);

    await tap(tester, button('Book now'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await logIn(tester);

    expect(find.byType(BookingScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('a logged in user books at once', (tester) async {
    await pumpApp(tester, token: 'old');

    await tap(tester, button('Book now'));

    expect(find.byType(BookingScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('back from Login stays on the listing', (tester) async {
    await pumpApp(tester);

    await tap(tester, button('Book now'));
    await tap(tester, find.byType(BackButton));

    expect(find.byType(ListingDetailScreen), findsOneWidget);
    expect(find.byType(BookingScreen), findsNothing);
  });

  testWidgets('a guest on the booking route stays on step 1', (tester) async {
    await pumpApp(tester, path: '/listings/31/book');
    await tap(tester, find.text('20'));
    await tap(tester, find.text('23'));

    await tap(tester, button('Next'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await tap(tester, find.byType(BackButton));

    expect(find.text('Guest information'), findsNothing);
    expect(find.text('20-01-2027'), findsOneWidget);
  });

  testWidgets('401 on confirm: login, the form stays, nothing is resent', (
    tester,
  ) async {
    await pumpApp(tester, token: 'old', path: '/listings/31/book');
    api.bookingStatus = 401;
    await fillToConfirm(tester);

    await tap(tester, button('Confirm booking'));

    expect(container.read(loggedInProvider), isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);

    api.bookingStatus = 201;
    await logIn(tester);

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Sok Dara'), findsOneWidget);
    expect(find.text('Please log in again.'), findsNothing);
    expect(api.bookingPosts, 1);

    await tap(tester, button('Confirm booking'));
    expect(api.bookingPosts, 2);
    expect(find.text('Booking confirmed!'), findsOneWidget);
  });

  testWidgets('after a 401, leaving Login does not send either', (
    tester,
  ) async {
    await pumpApp(tester, token: 'old', path: '/listings/31/book');
    api.bookingStatus = 401;
    await fillToConfirm(tester);
    await tap(tester, button('Confirm booking'));
    await tap(tester, find.byType(BackButton));

    await tap(tester, button('Confirm booking'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(api.bookingPosts, 1);
  });
}
