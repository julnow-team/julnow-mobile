import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/theme/app_colors.dart';
import 'package:julnow_mobile/core/widgets/app_bottom_nav.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/login_screen.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/listings.dart';

Map<String, dynamic> item(int id, {String category = 'RENTAL'}) {
  return {
    ...detailJson(),
    'id': id,
    'title': 'Listing $id',
    'category': category,
    'coverUrl': null,
  };
}

// The saved listings in memory, last saved first
class FakeApi implements HttpClientAdapter {
  List<Map<String, dynamic>> saved = [];
  int? putStatus; // PUT fails with it
  bool listFails = false;
  bool newest = false; // also at the top of Home
  final List<String> calls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    var code = 200;
    Object body = <dynamic>[];
    if (path == '/api/categories') {
      body = [
        for (final (code, name) in [('RENTAL', 'Rental'), ('STAY', 'Stay')])
          {
            'code': code,
            'name': name,
            'imageUrl': null,
            'subcategories': <dynamic>[],
          },
      ];
    } else if (path == '/api/listings') {
      final category = options.queryParameters['category'];
      final wanted = category == 'RENTAL' || (newest && category == null);
      body = {
        'items': [if (wanted) item(31)],
        'page': 0,
        'totalPages': wanted ? 1 : 0,
      };
    } else if (path == '/api/listings/31') {
      body = detailJson();
    } else if (path == '/api/listings/wishlist/ids') {
      body = {
        'listingIds': [for (final s in saved) s['id']],
      };
    } else if (path == '/api/listings/wishlist') {
      final page = options.queryParameters['page'] as int;
      final category = options.queryParameters['category'];
      calls.add('list $page ${category ?? ''}'.trim());
      final found = [
        for (final s in saved)
          if (category == null || s['category'] == category) s,
      ];
      code = listFails ? 500 : 200;
      body = {
        'items': found.skip(page * 10).take(10).toList(),
        'page': page,
        'totalPages': (found.length / 10).ceil(),
      };
    } else if (path.endsWith('/wishlist')) {
      final id = int.parse(path.split('/')[3]);
      calls.add('${options.method} $id');
      code = 204;
      if (options.method == 'DELETE') {
        saved.removeWhere((s) => s['id'] == id);
      } else if (putStatus != null) {
        code = putStatus!;
        body = {'code': 'LISTING_NOT_FOUND'};
      } else {
        saved.insert(0, item(id));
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

Future<void> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  String? token = 'a',
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(440, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'startSeen': true,
    'language': language,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        dioProvider.overrideWithValue(Dio()..httpClientAdapter = api),
        tokenStorageProvider.overrideWithValue(FakeTokenStorage(token)),
      ],
      retry: (retryCount, error) => null,
      child: const JulNowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openSaved(WidgetTester tester, [String tooltip = 'Saved']) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the bottom bar does not cover the last card', (tester) async {
    final api = FakeApi()..saved = [for (var id = 1; id <= 4; id++) item(id)];
    await pumpApp(tester, api);
    tester.view.physicalSize = const Size(440, 700);
    await openSaved(tester);

    await tester.fling(
      find.byType(ListingCard).first,
      const Offset(0, -2000),
      3000,
    );
    await tester.pumpAndSettle();

    final bar = find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.byType(Material),
    );
    expect(find.text('Listing 4'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byType(ListingCard).last).dy,
      lessThanOrEqualTo(tester.getTopLeft(bar.first).dy),
    );
  });

  testWidgets('card heart saves and removes', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api);

    await tapAndSettle(tester, find.byTooltip('Save to Favorite'));
    final heart = tester.widget<Icon>(find.byIcon(CupertinoIcons.heart_fill));
    expect(heart.color, AppColors.heart);

    await tapAndSettle(tester, find.byTooltip('Remove from Favorite'));
    expect(find.byTooltip('Save to Favorite'), findsOneWidget);
    expect(api.calls, ['PUT 31', 'DELETE 31']);
  });

  testWidgets('a listing shown three times on Home has one heart state', (
    tester,
  ) async {
    final api = FakeApi()..newest = true;
    await pumpApp(tester, api);

    await tapAndSettle(tester, find.byTooltip('Save to Favorite').first);

    // Carousel, Near You and Rental
    expect(find.byTooltip('Remove from Favorite'), findsNWidgets(3));
    expect(api.calls, ['PUT 31']);
  });

  testWidgets('a guest sees an empty heart, a tap opens Login', (tester) async {
    final api = FakeApi()..saved = [item(31)];
    await pumpApp(tester, api, token: null);

    await tapAndSettle(tester, find.byTooltip('Save to Favorite'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(api.calls, isEmpty);
  });

  testWidgets('a 404 on save empties the heart and says why', (tester) async {
    await pumpApp(tester, FakeApi()..putStatus = 404);

    await tapAndSettle(tester, find.byTooltip('Save to Favorite'));

    expect(find.text('This listing is no longer available.'), findsOneWidget);
    expect(find.byTooltip('Save to Favorite'), findsOneWidget);
  });

  testWidgets('detail heart', (tester) async {
    final api = FakeApi()..saved = [item(31)];
    await pumpApp(tester, api);
    await tapAndSettle(tester, find.byType(ListingCard));

    await tapAndSettle(tester, find.byTooltip('Remove from Favorite'));

    expect(api.calls, ['DELETE 31']);
    expect(find.byTooltip('Save to Favorite'), findsOneWidget);
  });

  testWidgets('guest Favorite tab', (tester) async {
    await pumpApp(tester, FakeApi(), token: null);
    await openSaved(tester);

    expect(find.text('Sign in to see your wishlist'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Log in'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('list, category tabs, a removed card goes at once', (
    tester,
  ) async {
    final api = FakeApi()..saved = [item(31), item(12, category: 'STAY')];
    await pumpApp(tester, api);
    await openSaved(tester);

    expect(find.text('Listing 12'), findsOneWidget);
    await tapAndSettle(tester, find.text('Stay'));
    expect(find.text('Listing 31'), findsNothing);

    await tapAndSettle(tester, find.byTooltip('Remove from Favorite'));

    expect(find.text('Listing 12'), findsNothing);
    expect(find.text('Nothing saved yet.'), findsOneWidget);
    expect(api.calls, ['list 0', 'list 0 STAY', 'DELETE 12']);
  });

  testWidgets('a save on Home shows up in the open list', (tester) async {
    await pumpApp(tester, FakeApi());
    await openSaved(tester);
    expect(find.text('Nothing saved yet.'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Home'));
    await tapAndSettle(tester, find.byTooltip('Save to Favorite'));
    await openSaved(tester);

    expect(find.byType(ListingCard), findsOneWidget);
  });

  testWidgets('paging after a removal skips nothing', (tester) async {
    final api = FakeApi()..saved = [for (var id = 1; id <= 15; id++) item(id)];
    await pumpApp(tester, api);
    // Short screen, so the next page waits for the scroll
    tester.view.physicalSize = const Size(440, 700);
    await openSaved(tester);

    await tapAndSettle(tester, find.byTooltip('Remove from Favorite').first);
    final list = find.byType(Scrollable).last;
    for (var id = 2; id <= 15; id++) {
      await tester.scrollUntilVisible(
        find.text('Listing $id'),
        200,
        scrollable: list,
      );
    }

    expect(api.calls, ['list 0', 'DELETE 1', 'list 0', 'list 1']);
  });

  testWidgets('a failed list can be tried again', (tester) async {
    final api = FakeApi()
      ..saved = [item(31)]
      ..listFails = true;
    await pumpApp(tester, api);
    await openSaved(tester);

    api.listFails = false;
    await tapAndSettle(tester, find.text('Try again'));

    expect(find.text('Listing 31'), findsOneWidget);
  });

  testWidgets('Khmer texts', (tester) async {
    await pumpApp(tester, FakeApi(), language: 'km');
    await openSaved(tester, 'បានរក្សាទុក');

    expect(find.text('ចូលចិត្ត'), findsOneWidget);
    expect(find.text('ទាំងអស់'), findsOneWidget);
    expect(find.text('មិនទាន់មានអ្វីរក្សាទុកទេ។'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Khmer guest, narrow screen', (tester) async {
    await pumpApp(tester, FakeApi(), token: null, language: 'km');
    tester.view.physicalSize = const Size(320, 640);
    await openSaved(tester, 'បានរក្សាទុក');

    expect(find.text('ចូលគណនីដើម្បីមើល Wishlist'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
