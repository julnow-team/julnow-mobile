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
import 'package:julnow_mobile/core/widgets/app_bottom_nav.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/login_screen.dart';
import 'package:julnow_mobile/features/auth/presentation/session_provider.dart';
import 'package:julnow_mobile/features/booking/presentation/booking_screen.dart';
import 'package:julnow_mobile/features/booking/presentation/my_booking_card.dart';
import 'package:julnow_mobile/features/booking/presentation/my_bookings_screen.dart';
import 'package:julnow_mobile/features/chat/presentation/messages_screen.dart';
import 'package:julnow_mobile/features/home/presentation/home_screen.dart';
import 'package:julnow_mobile/features/profile/presentation/settings_screen.dart';
import 'package:julnow_mobile/features/wishlist/presentation/saved_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/listings.dart';
import 'booking_screen_test.dart';

Map<String, dynamic> booking(
  int id, [
  Map<String, dynamic> changes = const {},
]) {
  return {
    ...bookingJson,
    'id': id,
    'bookingCode': 'KH-$id',
    'listingTitle': 'Booking $id',
    ...changes,
  };
}

// The bookings of each user by token. A new login gets the token [nextToken].
class FakeApi implements HttpClientAdapter {
  final Map<String, List<Map<String, dynamic>>> bookings = {};
  String nextToken = 'b';
  int status = 200; // of the two GET booking calls
  bool noAnswer = false; // POST times out after the booking is saved
  int pageSize = 10;
  final List<String> calls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final token = '${options.headers['Authorization']}'.split(' ').last;
    final mine = bookings[token] ?? [];
    final path = options.path;
    var code = 200;
    Object body = <dynamic>[];
    if (path == '/api/listings/31') {
      body = detailJson({'priceUnit': 'NIGHT', 'price': 50});
    } else if (path == '/api/listings') {
      body = {'items': <dynamic>[], 'page': 0, 'totalPages': 0};
    } else if (path == '/api/auth/login') {
      body = {'accessToken': nextToken};
    } else if (path == '/api/bookings') {
      bookings[token] = [booking(99), ...mine];
      if (noAnswer) {
        throw DioException.receiveTimeout(
          timeout: Duration.zero,
          requestOptions: options,
        );
      }
      code = 201;
      body = booking(99);
    } else if (path.startsWith('/api/bookings/')) {
      calls.add('$token $path ${options.queryParameters['page'] ?? ''}');
      code = status;
      if (code != 200) {
        body = {'code': 'INTERNAL_ERROR'};
      } else if (path == '/api/bookings/me') {
        final page = options.queryParameters['page'] as int;
        body = {
          'items': mine.skip(page * pageSize).take(pageSize).toList(),
          'page': page,
          'totalPages': (mine.length / pageSize).ceil(),
        };
      } else {
        final id = int.parse(path.split('/').last);
        final found = mine.where((b) => b['id'] == id).firstOrNull;
        code = found == null ? 404 : 200;
        body = found ?? {'code': 'BOOKING_NOT_FOUND'};
      }
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      code,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late ProviderContainer container;

Future<void> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  String? token,
  String language = 'en',
  double height = 2000,
}) async {
  tester.view.physicalSize = Size(440, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'startSeen': true,
    'language': language,
  });
  final prefs = await SharedPreferences.getInstance();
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
}

Future<void> openTab(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> logIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'dara@example.com');
  await tester.enterText(find.byType(TextField).last, 'password1');
  await tap(tester, button('Log in'));
}

void main() {
  testWidgets('a guest sees the sign in view and logs in from it', (
    tester,
  ) async {
    final api = FakeApi()..bookings['b'] = [booking(1)];
    await pumpApp(tester, api);
    await openTab(tester, 'Bookings');

    expect(find.text('Sign in to see your booking'), findsOneWidget);
    expect(api.calls, isEmpty);
    await tap(tester, button('Log in'));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(AppBottomNav), findsNothing);
    await logIn(tester);

    expect(find.text('Booking 1'), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('list: order, status, past label and empty state', (
    tester,
  ) async {
    final api = FakeApi()
      ..bookings['a'] = [
        booking(2),
        booking(1, {'startDate': '2027-01-05', 'endDate': '2027-01-09'}),
      ];
    await pumpApp(tester, api, token: 'a');
    await openTab(tester, 'Bookings');

    expect(
      tester.getTopLeft(find.text('Booking 2')).dy,
      lessThan(tester.getTopLeft(find.text('Booking 1')).dy),
    );
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(find.text(r'$189'), findsNWidgets(2));
    expect(find.text('20-01-2027 - 23-01-2027'), findsOneWidget);

    api.bookings['a'] = [];
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 800),
      2000,
    );
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet.'), findsOneWidget);
  });

  testWidgets('the next page loads on scroll', (tester) async {
    final api = FakeApi()
      ..bookings['a'] = [for (var id = 25; id > 0; id--) booking(id)];
    await pumpApp(tester, api, token: 'a', height: 800);
    await openTab(tester, 'Bookings');
    expect(api.calls, ['a /api/bookings/me 0']);

    await tester.scrollUntilVisible(
      find.text('Booking 1'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    expect(api.calls, [
      'a /api/bookings/me 0',
      'a /api/bookings/me 1',
      'a /api/bookings/me 2',
    ]);
  });

  testWidgets('an error can be retried', (tester) async {
    final api = FakeApi()
      ..bookings['a'] = [booking(1)]
      ..status = 500;
    await pumpApp(tester, api, token: 'a');
    await openTab(tester, 'Bookings');

    api.status = 200;
    await tap(tester, find.text('Try again'));

    expect(find.byType(MyBookingCard), findsOneWidget);
  });

  testWidgets('detail shows the API amounts, no bottom nav', (tester) async {
    final api = FakeApi()..bookings['a'] = [booking(1)];
    await pumpApp(tester, api, token: 'a');
    await openTab(tester, 'Bookings');
    await tap(tester, find.text('View detail'));

    expect(find.byType(AppBottomNav), findsNothing);
    expect(find.text('#KH-1'), findsOneWidget);
    expect(find.text(r'$60 x 3 nights'), findsOneWidget);
    expect(find.text(r'$180'), findsOneWidget);
    expect(find.text(r'$9'), findsOneWidget);
    expect(find.text(r'$189'), findsOneWidget);
    expect(
      find.text('Pay at property\nYou pay when you arrive.'),
      findsOneWidget,
    );
    expect(find.text('Confirmed'), findsOneWidget);

    await tap(tester, find.byType(BackButton));
    expect(find.byType(MyBookingCard), findsOneWidget);
  });

  const statuses = {
    'PENDING': ('Pending', 'កំពុងរង់ចាំ'),
    'CONFIRMED': ('Confirmed', 'បានបញ្ជាក់'),
    'CHECKED_IN': ('Checked in', 'បានចូល'),
    'COMPLETED': ('Completed', 'បានបញ្ចប់'),
    'CANCELLED': ('Cancelled', 'បានបោះបង់'),
  };
  for (final MapEntry(key: status, value: (en, km)) in statuses.entries) {
    for (final (language, text) in [('en', en), ('km', km)]) {
      testWidgets('status $status in $language', (tester) async {
        final api = FakeApi()
          ..bookings['a'] = [
            booking(1, {'status': status}),
          ];
        await pumpApp(tester, api, token: 'a', language: language);
        container.read(routerProvider).push('/bookings/1');
        await tester.pumpAndSettle();

        expect(find.text(text), findsOneWidget);
      });
    }
  }

  testWidgets('another user never sees the bookings of the first one', (
    tester,
  ) async {
    final api = FakeApi()
      ..bookings['a'] = [booking(1)]
      ..bookings['b'] = [booking(2)];
    await pumpApp(tester, api, token: 'a');
    await openTab(tester, 'Bookings');
    expect(find.text('Booking 1'), findsOneWidget);

    // Log out in Settings while the Bookings tab is kept in the background
    await openTab(tester, 'Settings');
    await tap(tester, find.text('Log out'));
    await tap(tester, find.text('Log in'));
    await logIn(tester);
    await tester.tap(find.byTooltip('Bookings'));
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump();
      expect(find.text('Booking 1'), findsNothing);
    }
    await tester.pumpAndSettle();

    expect(find.text('Booking 2'), findsOneWidget);
    expect(find.text('Booking 1'), findsNothing);
  });

  testWidgets('when the session ends the bookings are gone', (tester) async {
    final api = FakeApi()..bookings['a'] = [booking(1)];
    await pumpApp(tester, api, token: 'a');
    await openTab(tester, 'Bookings');
    api.status = 401;
    container.read(routerProvider).push('/bookings/1');
    await tester.pumpAndSettle();

    expect(container.read(loggedInProvider), isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.byType(BackButton));

    expect(find.text('Sign in to see your booking'), findsOneWidget);
    expect(find.text('Booking 1'), findsNothing);
  });

  testWidgets('Chat is the 3rd tab, the others still open', (tester) async {
    await pumpApp(tester, FakeApi(), token: 'a');

    for (final (tab, shows) in [
      ('Chat', find.byType(MessagesScreen)),
      ('Bookings', find.byType(MyBookingsScreen)),
      ('Saved', find.byType(SavedScreen)),
      ('Settings', find.byType(SettingsScreen)),
      ('Home', find.byType(HomeScreen)),
    ]) {
      await openTab(tester, tab);
      expect(shows, findsOneWidget, reason: tab);
      expect(
        tester.widget<AppBottomNav>(find.byType(AppBottomNav)).selected.index,
        ['Home', 'Saved', 'Chat', 'Bookings', 'Settings'].indexOf(tab),
      );
    }
  });

  testWidgets('each tab keeps its state', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api, token: 'a');
    await tester.enterText(find.byType(TextField), 'room');
    await openTab(tester, 'Bookings');
    await openTab(tester, 'Home');

    expect(find.text('room'), findsOneWidget);
  });

  for (final noAnswer in [false, true]) {
    testWidgets('My bookings shows the new booking, timeout: $noAnswer', (
      tester,
    ) async {
      final api = FakeApi()..noAnswer = noAnswer;
      await pumpApp(tester, api, token: 'a');
      // Load the empty list first, so it has to load again
      await openTab(tester, 'Bookings');
      expect(find.text('No bookings yet.'), findsOneWidget);

      container.read(routerProvider).push('/listings/31/book');
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomNav), findsNothing);
      await fillToConfirm(tester);
      await tap(tester, button('Confirm booking'));
      await tap(tester, find.text('My bookings'));

      expect(find.byType(BookingScreen), findsNothing);
      expect(find.text('Booking 99'), findsOneWidget);
    });
  }
}
