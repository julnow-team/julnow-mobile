import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/widgets/app_bottom_nav.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';
import 'package:julnow_mobile/features/auth/data/token_role.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/session_provider.dart';
import 'package:julnow_mobile/features/owner/presentation/listing_form_screen.dart';
import 'package:julnow_mobile/features/owner/presentation/my_properties_screen.dart';
import 'package:julnow_mobile/features/owner/presentation/my_property_card.dart';
import 'package:julnow_mobile/features/owner/presentation/owner_mode_provider.dart';
import 'package:julnow_mobile/features/profile/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';

String tokenFor(String role) {
  final claims = base64Url.encode(utf8.encode(jsonEncode({'role': role})));
  return 'header.${claims.replaceAll('=', '')}.signature';
}

final tenant = tokenFor('TENANT');
final owner = tokenFor('OWNER');

Map<String, dynamic> mine(
  int id,
  String status, [
  Map<String, dynamic>? moderation,
]) {
  return {
    'id': id,
    'title': 'Property $id',
    'category': 'RENTAL',
    'subcategory': 'ROOM',
    'price': 250,
    'priceUnit': 'MONTH',
    'discountType': 'NONE',
    'discountValue': 0,
    'province': 'Phnom Penh',
    'area': 'BKK1',
    'availability': 'AVAILABLE',
    'coverUrl': null,
    'ratingAvg': null,
    'ratingCount': 0,
    'createdAt': '2026-12-01T08:30:00Z',
    'updatedAt': '2026-12-01T10:00:00Z',
    'status': status,
    'moderation': moderation,
  };
}

Map<String, dynamic> decision(String action, String reason) {
  // 20:00 UTC is already the next day in Phnom Penh
  return {
    'action': action,
    'reason': reason,
    'createdAt': '2026-12-01T20:00:00Z',
  };
}

class FakeApi implements HttpClientAdapter {
  List<Map<String, dynamic>> listings = [];
  int status = 200; // of GET mine
  String? upgradeError;
  int pageSize = 10;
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
    if (path == '/api/listings') {
      body = {'items': <dynamic>[], 'page': 0, 'totalPages': 0};
    } else if (path == '/api/auth/upgrade-to-owner') {
      calls.add('${options.method} $path');
      if (upgradeError != null) {
        code = 409;
        body = {'code': upgradeError};
      } else {
        body = {'accessToken': owner};
      }
    } else if (path == '/api/subscriptions/me') {
      body = {
        'planCode': 'PRO',
        'status': 'ACTIVE',
        'endsAt': '2099-01-01T00:00:00Z',
        'listingLimit': 10,
      };
    } else if (options.queryParameters['size'] == 1) {
      body = {'totalItems': 1};
    } else if (path == '/api/listings/mine') {
      final page = options.queryParameters['page'] as int;
      final filter = options.queryParameters['status'];
      calls.add('mine ${filter ?? 'all'} $page');
      code = status;
      final found = listings
          .where((l) => filter == null || l['status'] == filter)
          .toList();
      body = code != 200
          ? {'code': 'INTERNAL_ERROR'}
          : {
              'items': found.skip(page * pageSize).take(pageSize).toList(),
              'page': page,
              'totalPages': (found.length / pageSize).ceil(),
            };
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
late FakeTokenStorage storage;

Future<void> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  String? token,
  bool ownerMode = false,
  String language = 'en',
  double height = 2000,
}) async {
  tester.view.physicalSize = Size(440, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'startSeen': true,
    'language': language,
    ownerModeKey: ownerMode,
  });
  final prefs = await SharedPreferences.getInstance();
  storage = FakeTokenStorage(token);
  container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      dioProvider.overrideWithValue(Dio()..httpClientAdapter = api),
      tokenStorageProvider.overrideWithValue(storage),
    ],
    retry: (retryCount, error) => null,
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const JulNowApp()),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openMenu(WidgetTester tester) =>
    tap(tester, find.byTooltip('Menu'));

void main() {
  test('the role comes from the token', () {
    expect(tokenRole(owner), 'OWNER');
    expect(tokenRole(tenant), 'TENANT');
    expect(tokenRole(null), isNull);
    expect(tokenRole('abc'), isNull);
    expect(tokenRole('a.!!.c'), isNull);
  });

  testWidgets('a guest has no menu', (tester) async {
    await pumpApp(tester, FakeApi());

    expect(find.byTooltip('Menu'), findsNothing);
  });

  testWidgets('an owner switches mode both ways', (tester) async {
    final api = FakeApi()..listings = [mine(1, 'ACTIVE')];
    await pumpApp(tester, api, token: owner);
    await openMenu(tester);
    await tap(tester, find.text('Owner'));

    expect(find.byType(MyPropertiesScreen), findsOneWidget);
    expect(find.text('Property 1'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(container.read(ownerModeProvider), isTrue);
    expect(api.calls, ['mine all 0']);

    await tap(tester, find.byTooltip('Open navigation menu'));
    await tap(tester, find.text('Tenant'));

    expect(find.byType(MyPropertiesScreen), findsNothing);
    expect(container.read(ownerModeProvider), isFalse);
  });

  testWidgets('the bottom bar does not cover the last property', (
    tester,
  ) async {
    final api = FakeApi()
      ..listings = [for (var id = 1; id <= 5; id++) mine(id, 'ACTIVE')];
    await pumpApp(tester, api, token: owner, ownerMode: true, height: 700);

    await tester.fling(
      find.byType(MyPropertyCard).first,
      const Offset(0, -3000),
      3000,
    );
    await tester.pumpAndSettle();

    final bar = find.descendant(
      of: find.byType(OwnerBottomNav),
      matching: find.byType(Material),
    );
    expect(find.text('Property 5'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byType(MyPropertyCard).last).dy,
      lessThanOrEqualTo(tester.getTopLeft(bar.first).dy),
    );
  });

  testWidgets('owner mode is kept for the next start', (tester) async {
    final api = FakeApi()..listings = [mine(1, 'ACTIVE')];
    await pumpApp(tester, api, token: owner, ownerMode: true);

    expect(find.text('Property 1'), findsOneWidget);
  });

  testWidgets('a tenant in saved owner mode gets no listings', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api, token: tenant, ownerMode: true);

    expect(find.text('Log in as an owner to see this.'), findsOneWidget);
    expect(api.calls, isEmpty);
    await tap(tester, find.text('Back to Home'));
    expect(find.byType(MyPropertiesScreen), findsNothing);
  });

  testWidgets('a tenant confirms before becoming an owner', (tester) async {
    final api = FakeApi();
    await pumpApp(tester, api, token: tenant);
    await openMenu(tester);
    await tap(tester, find.text('Owner'));
    await tap(tester, find.text('Cancel'));
    expect(api.calls, isEmpty);
    expect(storage.token, tenant);

    await tap(tester, find.text('Owner'));
    await tap(tester, find.text('Become an owner'));

    expect(api.calls, ['POST /api/auth/upgrade-to-owner', 'mine all 0']);
    expect(storage.token, owner);
    expect(container.read(isOwnerProvider), isTrue);
    expect(find.byType(MyPropertiesScreen), findsOneWidget);
    expect(find.text('No listings yet.'), findsOneWidget);
  });

  testWidgets('a failed upgrade stays a tenant', (tester) async {
    final api = FakeApi()..upgradeError = 'ALREADY_OWNER';
    await pumpApp(tester, api, token: tenant);
    await openMenu(tester);
    await tap(tester, find.text('Owner'));
    await tap(tester, find.text('Become an owner'));

    expect(
      find.text('You are already an owner or had a trial. Log in again.'),
      findsOneWidget,
    );
    expect(storage.token, tenant);
    expect(container.read(ownerModeProvider), isFalse);
  });

  testWidgets('statuses and the reason that fits the status', (tester) async {
    final api = FakeApi()
      ..listings = [
        mine(5, 'CHANGES_REQUESTED', decision('REQUEST_CHANGES', 'Add photos')),
        mine(4, 'REJECTED', decision('REJECT', 'Not real')),
        mine(3, 'PAUSED', decision('APPROVE', 'Old note')),
        mine(2, 'PENDING_REVIEW', decision('REQUEST_CHANGES', 'Old reason')),
        mine(1, 'ACTIVE'),
      ];
    await pumpApp(tester, api, token: owner, ownerMode: true);

    expect(find.text('Changes needed'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('In review'), findsOneWidget);
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Not real'), findsOneWidget);
    expect(find.text('Reason (02-12-2026)'), findsNWidgets(2));
    expect(find.text('Paused. Check your plan.'), findsOneWidget);
    expect(find.text('Old note'), findsNothing);
    expect(find.text('Old reason'), findsNothing);
  });

  testWidgets('the filter asks the API for one status', (tester) async {
    final api = FakeApi()..listings = [mine(1, 'ACTIVE')];
    await pumpApp(tester, api, token: owner, ownerMode: true);
    await tap(tester, find.text('All'));
    await tap(tester, find.text('Rejected').last);

    expect(api.calls.last, 'mine REJECTED 0');
    expect(find.text('Nothing found.'), findsOneWidget);
  });

  testWidgets('next page on scroll and pull to refresh', (tester) async {
    final api = FakeApi()
      ..listings = [for (var id = 15; id > 0; id--) mine(id, 'ACTIVE')];
    await pumpApp(tester, api, token: owner, ownerMode: true, height: 800);
    expect(api.calls, ['mine all 0']);

    await tester.scrollUntilVisible(
      find.text('Property 1'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(api.calls, ['mine all 0', 'mine all 1']);

    api.listings = [mine(20, 'PENDING_REVIEW')];
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 20000),
      5000,
    );
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 600),
      2000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Property 20'), findsOneWidget);
  });

  testWidgets('an error can be retried', (tester) async {
    final api = FakeApi()
      ..listings = [mine(1, 'ACTIVE')]
      ..status = 500;
    await pumpApp(tester, api, token: owner, ownerMode: true);

    api.status = 200;
    await tap(tester, find.text('Try again'));

    expect(find.byType(MyPropertyCard), findsOneWidget);
  });

  testWidgets('log out from owner mode goes to Home', (tester) async {
    await pumpApp(tester, FakeApi(), token: owner, ownerMode: true);
    await tap(tester, find.byTooltip('Open navigation menu'));
    await tap(tester, find.text('Log out'));

    expect(find.byType(MyPropertiesScreen), findsNothing);
    expect(container.read(loggedInProvider), isFalse);
    expect(container.read(ownerModeProvider), isFalse);
  });

  testWidgets('the owner bar: markers, Add and Settings', (tester) async {
    await pumpApp(tester, FakeApi(), token: owner, ownerMode: true);

    for (final name in ['Dashboard', 'Tenant Roster']) {
      await tap(tester, find.byTooltip(name));
      expect(find.byType(ComingSoonView), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
    await tap(tester, find.byTooltip('My Properties'));
    expect(find.byType(MyPropertiesScreen), findsOneWidget);

    await tap(tester, find.byTooltip('Add listing'));
    expect(find.byType(ListingFormScreen), findsOneWidget);
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.byTooltip('Settings'));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('a tenant in owner mode has no owner bar', (tester) async {
    await pumpApp(tester, FakeApi(), token: tenant, ownerMode: true);

    expect(find.byType(OwnerBottomNav), findsNothing);
  });

  testWidgets('Khmer texts', (tester) async {
    final api = FakeApi()..listings = [mine(1, 'PENDING_REVIEW')];
    await pumpApp(tester, api, token: owner, ownerMode: true, language: 'km');

    expect(find.text('ការបង្ហោះរបស់ខ្ញុំ'), findsOneWidget);
    expect(find.text('កំពុងពិនិត្យ'), findsOneWidget);
  });
}
