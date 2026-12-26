import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/owner/presentation/my_properties_screen.dart';
import 'package:julnow_mobile/features/plan/presentation/plans_screen.dart';
import 'package:julnow_mobile/features/owner/presentation/owner_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/listings.dart';

final owner =
    'h.${base64Url.encode(utf8.encode('{"role":"OWNER"}')).replaceAll('=', '')}.s';

const categories = [
  {
    'code': 'RENTAL',
    'name': 'Rental',
    'imageUrl': null,
    'subcategories': [
      {'code': 'ROOM', 'name': 'Room', 'defaultPriceUnit': 'MONTH'},
      {'code': 'CONDO', 'name': 'Condo', 'defaultPriceUnit': 'MONTH'},
    ],
  },
  {
    'code': 'STAY',
    'name': 'Stay',
    'imageUrl': null,
    'subcategories': [
      {'code': 'HOTEL', 'name': 'Hotel', 'defaultPriceUnit': 'NIGHT'},
    ],
  },
  {
    'code': 'TRAVEL',
    'name': 'Travel',
    'imageUrl': null,
    'subcategories': [
      {'code': 'MOTO', 'name': 'Moto', 'defaultPriceUnit': 'DAY'},
    ],
  },
];

Map<String, dynamic> ownJson([Map<String, dynamic> changes = const {}]) {
  return detailJson({
    'status': 'ACTIVE',
    'availability': 'OCCUPIED',
    'contact': {
      'name': 'Sok Dara',
      'phone': '+855 12 345 678',
      'email': null,
      'telegram': '@sokdara',
    },
    'moderation': null,
    'updatedAt': '2026-12-01T10:00:00Z',
    ...changes,
  });
}

final changesRequested = {
  'status': 'CHANGES_REQUESTED',
  'moderation': {
    'action': 'REQUEST_CHANGES',
    'reason': 'Please add the floor.',
    'createdAt': '2026-12-01T10:00:00Z',
  },
};

class FakeApi implements HttpClientAdapter {
  Map<String, dynamic> own = ownJson();
  int loadStatus = 200; // of GET mine/31
  // Answer of POST and PUT, null = it works
  ({int status, String code})? saveError;
  bool timeout = false;
  Completer<void>? wait;
  List<Map<String, dynamic>> types = categories;

  final List<String> calls = [];
  final List<Map<String, dynamic>> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final call = '${options.method} ${options.path}';
    var code = 200;
    Object body = {'items': <dynamic>[], 'page': 0, 'totalPages': 0};

    if (options.path == '/api/categories') {
      body = types;
    } else if (options.path == '/api/subscriptions/me') {
      body = {
        'planCode': 'PRO',
        'status': 'ACTIVE',
        'endsAt': '2099-01-01T00:00:00Z',
        'listingLimit': 10,
      };
    } else if (options.queryParameters['size'] == 1) {
      body = {'totalItems': 1};
    } else if (call == 'GET /api/listings/mine') {
      calls.add(call);
      body = {
        'items': [
          {...own, 'coverUrl': null},
        ],
        'page': 0,
        'totalPages': 1,
      };
    } else if (call == 'GET /api/listings/mine/31') {
      calls.add(call);
      code = loadStatus;
      body = code == 200 ? own : {'code': 'LISTING_NOT_FOUND'};
    } else if (options.method != 'GET') {
      calls.add(call);
      if (options.data != null) {
        bodies.add(
          jsonDecode(jsonEncode(options.data)) as Map<String, dynamic>,
        );
      }
      await wait?.future;
      if (timeout) {
        throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: options,
        );
      }
      final error = saveError;
      if (error != null) {
        code = error.status;
        body = {'code': error.code};
      } else {
        code = call == 'POST /api/listings' ? 201 : 200;
        body = call.endsWith('resubmit')
            ? {...own, 'status': 'PENDING_REVIEW'}
            : own;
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

Future<void> pumpOwner(
  WidgetTester tester,
  FakeApi api, {
  String language = 'en',
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(440, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'startSeen': true,
    'language': language,
    ownerModeKey: true,
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      dioProvider.overrideWithValue(Dio()..httpClientAdapter = api),
      tokenStorageProvider.overrideWithValue(FakeTokenStorage(owner)),
      ...overrides,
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

Finder field(String label) => find.widgetWithText(TextField, label);

Finder button(String label) => find.widgetWithText(FilledButton, label);

Future<void> type(WidgetTester tester, String label, String text) async {
  await tester.enterText(field(label), text);
  await tester.pump();
}

String textOf(WidgetTester tester, String label) =>
    tester.widget<TextField>(field(label)).controller!.text;

Future<void> openNew(WidgetTester tester, FakeApi api) async {
  await pumpOwner(tester, api);
  await tap(tester, button('Add listing'));
}

Future<void> openEdit(WidgetTester tester, FakeApi api) async {
  await pumpOwner(tester, api);
  await tap(tester, button('Edit'));
}

// On a small screen the button has to be scrolled to first
Future<void> submit(WidgetTester tester, String label) async {
  await tester.ensureVisible(button(label));
  await tester.pumpAndSettle();
  await tap(tester, button(label));
}

bool focused(WidgetTester tester, Finder finder) => tester
    .widget<EditableText>(
      find.descendant(of: finder, matching: find.byType(EditableText)),
    )
    .focusNode
    .hasFocus;

void expectShown(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(800));
}

// The required fields
Future<void> fillBasics(WidgetTester tester) async {
  await type(tester, 'Title', '  My place  ');
  await type(tester, 'Price (USD)', '12.50');
  await type(tester, 'Description', 'Quiet');
  await type(tester, 'Province', 'Phnom Penh');
}

// What every new listing of these tests sends
Map<String, dynamic> newBody(Map<String, dynamic> changes) {
  return {
    'title': 'My place',
    'description': 'Quiet',
    'price': 12.5,
    'discountType': 'NONE',
    'discountValue': 0,
    'feeType': 'NONE',
    'feeValue': 0,
    'maxGuests': null,
    'province': 'Phnom Penh',
    'area': null,
    'address': null,
    'latitude': null,
    'longitude': null,
    'availability': null,
    'contact': {'name': null, 'phone': null, 'email': null, 'telegram': null},
    'property': null,
    'vehicle': null,
    ...changes,
  };
}

void main() {
  testWidgets('a new rental sends its property fields', (tester) async {
    final api = FakeApi();
    await openNew(tester, api);
    await fillBasics(tester);
    await type(tester, 'Bedrooms', '1');
    await type(tester, 'Size (m²)', '28.5');
    await type(tester, 'Discount', '10');
    await tap(tester, button('Submit'));

    expect(
      api.bodies.single,
      newBody({
        'subcategory': 'ROOM',
        'priceUnit': 'MONTH',
        'discountType': 'PERCENT',
        'discountValue': 10,
        'property': {
          'bedrooms': 1,
          'bathrooms': null,
          'sizeM2': 28.5,
          'floor': null,
          'facing': null,
          'furnished': null,
          'buildingAgeYears': null,
          'petFriendly': null,
          'bedType': null,
        },
      }),
    );
    expect(find.byType(MyPropertiesScreen), findsOneWidget);
    expect(find.text('Sent. Waiting for review.'), findsOneWidget);
    expect(api.calls, [
      'GET /api/listings/mine',
      'POST /api/listings',
      'GET /api/listings/mine',
    ]);
  });

  testWidgets('a new stay starts per night', (tester) async {
    final api = FakeApi();
    await openNew(tester, api);
    await tap(tester, find.text('Stay'));
    await fillBasics(tester);
    await tap(tester, find.text('Not set').first);
    await tap(tester, find.text('Fully furnished').last);
    await tap(tester, button('Submit'));

    final body = api.bodies.single;
    expect(body['subcategory'], 'HOTEL');
    expect(body['priceUnit'], 'NIGHT');
    expect(body['property']['furnished'], 'FULL');
    expect(body['vehicle'], isNull);
  });

  testWidgets('a new vehicle sends no property', (tester) async {
    final api = FakeApi();
    await openNew(tester, api);
    // Typed for a rental first, it must not be sent
    await type(tester, 'Bedrooms', '2');
    await tap(tester, find.text('Travel'));
    expect(field('Bedrooms'), findsNothing);
    await fillBasics(tester);
    await type(tester, 'Make', 'Honda');
    await type(tester, 'Year', '2022');
    await type(tester, 'Phone number', '012 345 678');
    await tap(tester, button('Submit'));

    expect(
      api.bodies.single,
      newBody({
        'subcategory': 'MOTO',
        'priceUnit': 'DAY',
        'contact': {
          'name': null,
          'phone': '012 345 678',
          'email': null,
          'telegram': null,
        },
        'vehicle': {'make': 'Honda', 'model': null, 'year': 2022, 'spec': null},
      }),
    );
  });

  testWidgets('wrong fields are not sent', (tester) async {
    final api = FakeApi();
    await openNew(tester, api);
    await tap(tester, button('Submit'));

    expect(find.text('Fill in this field.'), findsNWidgets(4));
    expect(find.text('Check the marked fields.'), findsOneWidget);

    await fillBasics(tester);
    await type(tester, 'Title', 'a' * 151);
    await type(tester, 'Price (USD)', '1.234');
    await type(tester, 'Discount', '101');
    await type(tester, 'Size (m²)', '0');
    await type(tester, 'Max guests', '0');
    await type(tester, 'Email', 'sok');
    await tap(tester, button('Submit'));

    expect(find.text('At most 150 characters.'), findsOneWidget);
    expect(find.text('Enter a number like 12 or 12.50.'), findsOneWidget);
    expect(find.text('At most 100%.'), findsOneWidget);
    expect(find.text('Must be more than 0.'), findsOneWidget);
    expect(find.text('Enter a number from 1 to 32767.'), findsOneWidget);
    expect(find.text('Enter a valid email.'), findsOneWidget);
    expect(api.bodies, isEmpty);
  });

  testWidgets('submit goes to the first wrong field', (tester) async {
    await openNew(tester, FakeApi());
    // A phone, so Submit is far below the first field
    tester.view.physicalSize = const Size(440, 800);
    await tester.pumpAndSettle();
    await type(tester, 'Province', 'Phnom Penh');
    await submit(tester, 'Submit');

    expectShown(tester, field('Title'));
    expect(focused(tester, field('Title')), isTrue);
    expect(textOf(tester, 'Province'), 'Phnom Penh');
  });

  testWidgets('save goes to the wrong field of an edit', (tester) async {
    await openEdit(tester, FakeApi());
    tester.view.physicalSize = const Size(440, 800);
    await tester.pumpAndSettle();
    await type(tester, 'Price (USD)', '');
    await type(tester, 'Email', 'sok');
    await submit(tester, 'Save');

    expectShown(tester, field('Price (USD)'));
    expect(focused(tester, field('Price (USD)')), isTrue);
    expect(textOf(tester, 'Email'), 'sok');
  });

  testWidgets('submit goes to a missing price unit', (tester) async {
    final api = FakeApi()
      ..types = [
        {
          ...categories.first,
          'subcategories': [
            {'code': 'ROOM', 'name': 'Room', 'defaultPriceUnit': 'HOUR'},
          ],
        },
      ];
    await openNew(tester, api);
    tester.view.physicalSize = const Size(440, 800);
    await tester.pumpAndSettle();
    await fillBasics(tester);
    await submit(tester, 'Submit');

    final unit = find.byType(DropdownButton<String?>).at(1);
    expectShown(tester, unit);
    expect(
      tester.widget<DropdownButton<String?>>(unit).focusNode!.hasFocus,
      isTrue,
    );
    expect(api.bodies, isEmpty);
  });

  testWidgets('submit goes to a missing type', (tester) async {
    final api = FakeApi()
      ..types = [
        {...categories.first, 'subcategories': <Map<String, dynamic>>[]},
      ];
    await openNew(tester, api);
    tester.view.physicalSize = const Size(440, 800);
    await tester.pumpAndSettle();
    await submit(tester, 'Submit');

    expectShown(tester, find.text('Choose one.').first);
    expect(focused(tester, field('Title')), isFalse);
  });

  testWidgets('an edit sends back what the form does not show', (tester) async {
    final api = FakeApi();
    await openEdit(tester, api);

    // The category is fixed, only its own subcategories are offered
    expect(find.text('Stay'), findsNothing);
    expect(find.text('Condo'), findsOneWidget);
    await tap(tester, find.text('Condo'));
    await type(tester, 'Title', 'New title');
    await tap(tester, button('Save'));

    expect(api.bodies.single, {
      'subcategory': 'CONDO',
      'title': 'New title',
      'description': 'Quiet room, 5 minutes to AEON Mall',
      'price': 250,
      'priceUnit': 'MONTH',
      'discountType': 'NONE',
      'discountValue': 0,
      'feeType': 'PERCENT',
      'feeValue': 5,
      'maxGuests': 2,
      'province': 'Phnom Penh',
      'area': 'BKK1',
      'address': 'Street 57',
      'latitude': 11.5499,
      'longitude': 104.9282,
      'availability': 'OCCUPIED',
      'contact': {
        'name': 'Sok Dara',
        'phone': '+855 12 345 678',
        'email': null,
        'telegram': '@sokdara',
      },
      'property': {
        'bedrooms': 1,
        'bathrooms': 2,
        'sizeM2': 28,
        'floor': '3rd',
        'facing': 'East',
        'furnished': 'FULL',
        'buildingAgeYears': 5,
        'petFriendly': false,
        'bedType': '1 Queen Bed',
      },
      'vehicle': null,
    });
    expect(find.byType(MyPropertiesScreen), findsOneWidget);
    expect(find.text('Saved.'), findsOneWidget);
  });

  testWidgets('an hourly listing keeps its unit', (tester) async {
    final api = FakeApi()..own = ownJson({'priceUnit': 'HOUR'});
    await openEdit(tester, api);
    await tap(tester, button('Save'));

    expect(api.bodies.single['priceUnit'], 'HOUR');
  });

  testWidgets('hour is not offered for other listings', (tester) async {
    await openNew(tester, FakeApi());
    await tap(tester, find.text('/month'));

    expect(find.text('/day'), findsWidgets);
    expect(find.text('/hour'), findsNothing);
  });

  testWidgets('a listing in review has no edit button', (tester) async {
    final api = FakeApi()..own = ownJson({'status': 'PENDING_REVIEW'});
    await pumpOwner(tester, api);

    expect(button('Edit'), findsNothing);
  });

  testWidgets('a refused save keeps the text', (tester) async {
    final api = FakeApi()..saveError = (status: 400, code: 'VALIDATION_FAILED');
    await openEdit(tester, api);
    await type(tester, 'Title', 'Typed');
    await tap(tester, button('Save'));

    expect(
      find.text(
        'The server did not accept the details. Check them and try again.',
      ),
      findsOneWidget,
    );
    expect(textOf(tester, 'Title'), 'Typed');

    api.saveError = (status: 409, code: 'STATUS_INVALID');
    await tap(tester, button('Save'));
    expect(find.text("This listing can't be changed now."), findsOneWidget);

    api.saveError = (status: 404, code: 'LISTING_NOT_FOUND');
    await tap(tester, button('Save'));
    expect(find.text('This listing was not found.'), findsOneWidget);
    expect(textOf(tester, 'Title'), 'Typed');
  });

  testWidgets('no plan and a full plan show a way to the plans', (
    tester,
  ) async {
    final api = FakeApi()..saveError = (status: 403, code: 'PLAN_REQUIRED');
    await openNew(tester, api);
    await fillBasics(tester);
    await tap(tester, button('Submit'));

    expect(
      find.text('You need a running plan to publish. Choose a plan.'),
      findsOneWidget,
    );
    api.saveError = (status: 409, code: 'LISTING_LIMIT');
    await tap(tester, button('Submit'));
    expect(find.text("Your plan's listing limit is reached."), findsOneWidget);

    await tap(tester, find.text('See plans'));
    expect(find.byType(PlansScreen), findsOneWidget);
  });

  testWidgets('the plan can not be checked: try later', (tester) async {
    final api = FakeApi()
      ..own = ownJson(changesRequested)
      ..saveError = (status: 503, code: 'AUTH_SERVICE_UNAVAILABLE');
    await openEdit(tester, api);
    await tap(tester, find.text('Send for review'));

    expect(
      find.text("We can't check your plan now. Try again later."),
      findsOneWidget,
    );
    expect(find.text('See plans'), findsNothing);
  });

  testWidgets('a double tap sends once', (tester) async {
    final api = FakeApi()..wait = Completer<void>();
    await openNew(tester, api);
    await fillBasics(tester);
    await tester.tap(button('Submit'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last, warnIfMissed: false);
    await tester.pump();
    api.wait!.complete();
    await tester.pumpAndSettle();

    expect(api.bodies, hasLength(1));
  });

  testWidgets('no answer: asks before sending again', (tester) async {
    final api = FakeApi()..timeout = true;
    await openNew(tester, api);
    await fillBasics(tester);
    await tap(tester, button('Submit'));

    expect(find.textContaining('No answer from the server.'), findsOneWidget);
    expect(textOf(tester, 'Province'), 'Phnom Penh');

    await tap(tester, button('Submit'));
    await tap(tester, find.text('Cancel'));
    expect(api.bodies, hasLength(1));

    api.timeout = false;
    await tap(tester, button('Submit'));
    await tap(tester, find.text('Send again'));
    expect(api.bodies, hasLength(2));
    expect(find.byType(MyPropertiesScreen), findsOneWidget);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    await openNew(tester, FakeApi());
    await type(tester, 'Title', 'Draft');
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Cancel'));
    expect(textOf(tester, 'Title'), 'Draft');

    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Discard'));
    expect(find.byType(MyPropertiesScreen), findsOneWidget);
  });

  testWidgets('leaving without changes does not ask', (tester) async {
    await openEdit(tester, FakeApi());
    await tap(tester, find.byType(BackButton));

    expect(find.byType(MyPropertiesScreen), findsOneWidget);
  });

  testWidgets('changes requested: save, then send for review', (tester) async {
    final api = FakeApi()..own = ownJson(changesRequested);
    await openEdit(tester, api);
    expect(find.text('Please add the floor.'), findsOneWidget);

    final resubmit = find.widgetWithText(OutlinedButton, 'Send for review');
    await type(tester, 'Floor', '4th');
    expect(tester.widget<OutlinedButton>(resubmit).onPressed, isNull);
    expect(find.text('Save your changes first.'), findsOneWidget);

    await tap(tester, button('Save'));
    expect(api.bodies.single['property']['floor'], '4th');
    await tap(tester, resubmit);

    expect(api.calls, contains('POST /api/listings/31/resubmit'));
    expect(find.byType(MyPropertiesScreen), findsOneWidget);
    expect(find.text('Sent. Waiting for review.'), findsOneWidget);
  });

  testWidgets('a failed resubmit stays on the form', (tester) async {
    final api = FakeApi()..own = ownJson(changesRequested);
    await openEdit(tester, api);
    api.saveError = (status: 409, code: 'STATUS_INVALID');
    await tap(tester, find.text('Send for review'));

    expect(find.text("This listing can't be changed now."), findsOneWidget);
    expect(textOf(tester, 'Floor'), '3rd');
  });

  testWidgets('an expired session keeps the form', (tester) async {
    final api = FakeApi()..saveError = (status: 401, code: 'UNAUTHORIZED');
    await openEdit(tester, api);
    await type(tester, 'Title', 'Typed');
    await tap(tester, button('Save'));

    // The login screen is on top, back returns to the form
    await tap(tester, find.byType(BackButton));
    expect(textOf(tester, 'Title'), 'Typed');
    expect(find.text('Please log in again.'), findsOneWidget);
  });

  testWidgets('a listing that is gone', (tester) async {
    final api = FakeApi()..loadStatus = 404;
    await openEdit(tester, api);

    expect(find.text('This listing was not found.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Khmer texts', (tester) async {
    await pumpOwner(tester, FakeApi(), language: 'km');
    await tap(tester, button('បន្ថែមការបង្ហោះ'));

    expect(find.text('ការបង្ហោះថ្មី'), findsOneWidget);
    expect(field('ចំណងជើង'), findsOneWidget);
  });
}
