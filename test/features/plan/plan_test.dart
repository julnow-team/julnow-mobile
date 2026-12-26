import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/router/app_router.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/booking/data/booking_dates.dart';
import 'package:julnow_mobile/features/plan/data/plan.dart';
import 'package:julnow_mobile/features/plan/presentation/plan_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';

String tokenFor(String role) {
  final claims = base64Url.encode(utf8.encode(jsonEncode({'role': role})));
  return 'header.${claims.replaceAll('=', '')}.signature';
}

final tenant = tokenFor('TENANT');
final owner = tokenFor('OWNER');

Map<String, dynamic> subscription(
  String planCode,
  String status, {
  int limit = 5,
  int days = 10,
  int? graceDays,
  bool cancelled = false,
}) {
  final end = DateTime.now().toUtc().add(Duration(days: days, hours: -1));
  return {
    'planCode': planCode,
    'status': status,
    'startedAt': '2026-12-01T08:30:00Z',
    'endsAt': end.toIso8601String(),
    'listingLimit': limit,
    'graceUntil': graceDays == null
        ? null
        : DateTime.now()
              .toUtc()
              .add(Duration(days: graceDays, hours: -1))
              .toIso8601String(),
    'cancelAtPeriodEnd': cancelled,
  };
}

Map<String, dynamic> invoice(String status) {
  return {
    'id': 77,
    'planCode': 'PRO',
    'amount': 29.00,
    'status': status,
    'periodStart': '2027-01-05',
    'periodEnd': '2027-02-04',
  };
}

Map<String, dynamic> cardJson(int id, String last4, {bool isDefault = false}) {
  return {'id': id, 'brand': 'VISA', 'last4': last4, 'isDefault': isDefault};
}

const plans = [
  ('TRIAL', 'Trial', 0.0, 5, 14),
  ('STARTER', 'Starter', 15.0, 5, 0),
  ('PRO', 'Pro', 29.0, 10, 0),
];

class FakeApi implements HttpClientAdapter {
  Map<String, dynamic> mine = subscription('TRIAL', 'TRIALING');
  int active = 2;
  List<Map<String, dynamic>> cards = [];
  String invoiceStatus = 'PENDING'; // of GET invoice
  (int, String)? checkoutError;
  (int, String)? payError;
  (int, String)? cardError;
  (int, String)? cancelError;
  bool payTimeout = false;
  Completer<void>? wait;

  final List<String> calls = [];
  final List<Object?> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final call = '${options.method} $path';
    var code = 200;
    Object body = {'items': <dynamic>[], 'page': 0, 'totalPages': 0};
    if (options.method != 'GET') {
      calls.add(call);
      bodies.add(options.data);
    }
    (int, String)? error;

    if (path == '/api/categories') {
      body = <dynamic>[];
    } else if (path == '/api/auth/upgrade-to-owner') {
      body = {'accessToken': owner};
    } else if (path == '/api/subscriptions/plans') {
      body = {
        'items': [
          for (final (code, name, price, limit, days) in plans)
            {
              'code': code,
              'name': name,
              'priceMonthly': price,
              'listingLimit': limit,
              'trialDays': days,
            },
        ],
      };
    } else if (path == '/api/subscriptions/me') {
      calls.add('plan');
      body = mine;
    } else if (path == '/api/subscriptions/cancel' ||
        path == '/api/subscriptions/resume') {
      error = cancelError;
      if (error == null) {
        mine = {...mine, 'cancelAtPeriodEnd': path.endsWith('cancel')};
      }
      body = mine;
    } else if (options.queryParameters['size'] == 1) {
      body = {'totalItems': active};
    } else if (call == 'GET /api/auth/me/payment-methods') {
      body = {'items': cards};
    } else if (path.startsWith('/api/auth/me/payment-methods')) {
      await wait?.future;
      error = cardError;
      if (error == null && options.method == 'POST') {
        code = 201;
        cards = [...cards, cardJson(9, '4242', isDefault: cards.isEmpty)];
      } else if (error == null && options.method == 'PUT') {
        final id = int.parse(path.split('/')[5]);
        cards = [
          for (final card in cards) {...card, 'isDefault': card['id'] == id},
        ];
      } else if (error == null) {
        final id = int.parse(path.split('/')[5]);
        cards = cards.where((card) => card['id'] != id).toList();
      }
      body = <String, dynamic>{};
    } else if (path == '/api/subscriptions/checkout') {
      error = checkoutError;
      body = invoice('PENDING');
    } else if (path == '/api/subscriptions/invoices/77/pay') {
      await wait?.future;
      if (payTimeout) {
        throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: options,
        );
      }
      error = payError;
      body = {'invoice': invoice('PAID')};
      if (error == null) mine = subscription('PRO', 'ACTIVE', limit: 10);
    } else if (path == '/api/subscriptions/invoices/77') {
      calls.add(call);
      body = invoice(invoiceStatus);
    }

    if (error != null) {
      code = error.$1;
      body = {'code': error.$2};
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

Future<void> open(
  WidgetTester tester,
  FakeApi api,
  String path, {
  String? token,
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
  container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      dioProvider.overrideWithValue(Dio()..httpClientAdapter = api),
      tokenStorageProvider.overrideWithValue(FakeTokenStorage(token)),
    ],
    retry: (retryCount, error) => null,
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const JulNowApp()),
  );
  await tester.pumpAndSettle();
  unawaited(container.read(routerProvider).push(path));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextField, label);

Finder button(String label) => find.widgetWithText(FilledButton, label);

String textOf(WidgetTester tester, String label) =>
    tester.widget<TextField>(field(label)).controller!.text;

Future<void> addCard(WidgetTester tester, String number) async {
  await tester.enterText(field('Card number'), number);
  await tester.enterText(field('Expiry (MM/YY)'), '12/30');
  await tester.enterText(field('CVV'), '123');
  await tap(tester, button('Add card'));
}

void expectSecretsEmpty(WidgetTester tester) {
  expect(textOf(tester, 'Card number'), '');
  expect(textOf(tester, 'CVV'), '');
}

FakeApi withCards() =>
    FakeApi()
      ..cards = [cardJson(1, '0002', isDefault: true), cardJson(2, '4242')];

void main() {
  test('days left counts a part of a day', () {
    final plan = Subscription.fromJson({
      'planCode': 'TRIAL',
      'status': 'TRIALING',
      'endsAt': '2027-01-05T08:30:00Z',
      'listingLimit': 5,
    });

    expect(plan.daysLeft(DateTime.utc(2027, 1, 4, 9)), 1);
    expect(plan.daysLeft(DateTime.utc(2027, 1, 3, 8)), 3);
    expect(plan.daysLeft(DateTime.utc(2027, 1, 6)), 0);
  });

  testWidgets('a tenant sees three plans, the trial is free', (tester) async {
    final api = FakeApi();
    await open(tester, api, '/plans', token: tenant);

    expect(find.byType(PlanCard), findsNWidgets(3));
    expect(find.text('• 14-day free trial'), findsOneWidget);
    expect(button('Choose plan'), findsNWidgets(2));
    expect(find.textContaining('The trial days left are kept'), findsOneWidget);
    expect(api.calls, isEmpty); // no subscription call for a tenant

    await tap(tester, button('Start free trial'));
    await tap(tester, find.text('Become an owner'));
    expect(api.calls.first, 'POST /api/auth/upgrade-to-owner');
    expect(find.text('My Properties'), findsOneWidget);
  });

  testWidgets('a tenant who picks Pro becomes owner, then pays', (
    tester,
  ) async {
    final api = withCards();
    await open(tester, api, '/plans', token: tenant);
    await tap(tester, button('Choose plan').last);
    expect(find.textContaining('Then you pay for Pro'), findsOneWidget);
    await tap(tester, find.text('Become an owner'));

    expect(api.calls.where((call) => call.startsWith('POST')), [
      'POST /api/auth/upgrade-to-owner',
      'POST /api/subscriptions/checkout',
    ]);
    expect(find.text(r'$29'), findsOneWidget);
    expect(find.text('05-01-2027 → 04-02-2027'), findsOneWidget);
  });

  testWidgets('an owner on trial is not offered the trial again', (
    tester,
  ) async {
    await open(tester, FakeApi(), '/plans', token: owner);

    expect(find.text('Current plan'), findsOneWidget);
    expect(button('Start free trial'), findsNothing);
    expect(button('Choose plan'), findsNWidgets(2));
  });

  testWidgets('a paid plan can not be changed', (tester) async {
    final api = FakeApi()..mine = subscription('PRO', 'ACTIVE', limit: 10);
    await open(tester, api, '/plans', token: owner);

    expect(button('Choose plan'), findsNothing);
    expect(find.byType(PlanCard), findsNWidgets(2));
    expect(find.textContaining("can't be changed now"), findsOneWidget);
  });

  testWidgets('checkout answers ALREADY_SUBSCRIBED', (tester) async {
    final api = FakeApi()..checkoutError = (409, 'ALREADY_SUBSCRIBED');
    await open(tester, api, '/checkout/PRO', token: owner);

    expect(find.textContaining('You already have a paid plan'), findsOneWidget);
    expect(button('Confirm & Pay'), findsNothing);
  });

  testWidgets('checkout answers PLAN_TOO_LOW', (tester) async {
    final api = FakeApi()..checkoutError = (409, 'PLAN_TOO_LOW');
    await open(tester, api, '/checkout/STARTER', token: owner);

    expect(find.textContaining('same plan or a higher one'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('cards: add, set default, delete', (tester) async {
    final api = FakeApi();
    await open(tester, api, '/payment-methods', token: owner);
    expect(find.text('No saved cards.'), findsOneWidget);
    expect(find.text('Test mode'), findsOneWidget);

    await addCard(tester, '4242 4242 4242 4242');
    expect(api.bodies.single, {
      'cardNumber': '4242424242424242',
      'expMonth': 12,
      'expYear': 2030,
    });
    expect(find.text('VISA •••• 4242'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expectSecretsEmpty(tester);

    api.cards = [...api.cards, cardJson(10, '0002')];
    await addCard(tester, '4000000000000002');
    await tap(tester, find.byTooltip('Card options').last);
    await tap(tester, find.text('Set as default'));
    expect(api.calls.last, 'PUT /api/auth/me/payment-methods/9/default');

    await tap(tester, find.byTooltip('Card options').first);
    await tap(tester, find.text('Delete'));
    await tap(tester, find.widgetWithText(TextButton, 'Delete'));
    expect(api.calls.last, 'DELETE /api/auth/me/payment-methods/9');
  });

  testWidgets('card fields are empty after a failed submit too', (
    tester,
  ) async {
    final api = FakeApi()..cardError = (409, 'PAYMENT_METHOD_EXISTS');
    await open(tester, api, '/payment-methods', token: owner);

    await addCard(tester, '4242424242424242');
    expect(find.text('You already saved this card.'), findsOneWidget);
    expectSecretsEmpty(tester);

    // Not a test card: it is not sent at all
    await addCard(tester, '5555555555554444');
    expect(find.text('Only the test cards work here.'), findsOneWidget);
    expect(api.calls, hasLength(1));
    expectSecretsEmpty(tester);

    await addCard(tester, '4242');
    expect(find.text('Enter the 16 digits of the card'), findsOneWidget);
    expectSecretsEmpty(tester);
  });

  testWidgets('undo does not bring the number or CVV back', (tester) async {
    await open(tester, FakeApi(), '/payment-methods', token: owner);

    // The second one is refused by the form, the fields are new again
    for (final number in ['4242424242424242', '4242']) {
      await tester.enterText(field('Card number'), number);
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(field('CVV'), '123');
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, button('Add card'));

      for (final label in ['Card number', 'CVV']) {
        await tap(tester, field(label));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
        await tester.pump(const Duration(seconds: 1));
      }
      expectSecretsEmpty(tester);
    }
  });

  testWidgets('back waits for a card that is being added', (tester) async {
    final api = FakeApi()..wait = Completer<void>();
    await open(tester, api, '/payment-methods', token: owner);
    await tester.enterText(field('Card number'), '4242424242424242');
    await tester.enterText(field('Expiry (MM/YY)'), '12/30');
    await tester.enterText(field('CVV'), '123');
    await tester.tap(button('Add card'));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Card details'), findsOneWidget);

    api.wait!.complete();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Card details'), findsNothing);
  });

  testWidgets('back waits for a payment', (tester) async {
    final api = withCards()..wait = Completer<void>();
    await open(tester, api, '/checkout/PRO', token: owner);
    await tester.tap(button('Confirm & Pay'));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('VISA •••• 4242'), findsOneWidget);

    api.wait!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Payment successful'), findsOneWidget);
  });

  for (final (status, code) in [
    (500, 'INTERNAL_ERROR'),
    (503, 'SERVICE_UNAVAILABLE'),
  ]) {
    testWidgets('pay answers $status but the invoice is paid', (tester) async {
      final api = withCards()
        ..payError = (status, code)
        ..invoiceStatus = 'PAID';
      await open(tester, api, '/checkout/PRO', token: owner);
      await tap(tester, button('Confirm & Pay'));

      expect(api.calls, contains('GET /api/subscriptions/invoices/77'));
      expect(find.text('Payment successful'), findsOneWidget);
    });
  }

  testWidgets('trial days are kept only while the trial runs', (tester) async {
    const kept = 'The trial days that are left are kept.';
    final api = withCards();
    await open(tester, api, '/plans', token: owner);
    expect(find.text(kept), findsOneWidget);
    unawaited(container.read(routerProvider).push('/checkout/PRO'));
    await tester.pumpAndSettle();
    expect(find.text(kept), findsOneWidget);
  });

  testWidgets('a plan that is over keeps no days', (tester) async {
    final api = withCards()
      ..mine = subscription('TRIAL', 'EXPIRED', limit: 0, days: -3);
    await open(tester, api, '/plans', token: owner);
    expect(button('Choose plan'), findsNWidgets(2));
    expect(find.textContaining('are kept'), findsNothing);
    unawaited(container.read(routerProvider).push('/checkout/PRO'));
    await tester.pumpAndSettle();
    expect(button('Confirm & Pay'), findsOneWidget);
    expect(find.textContaining('are kept'), findsNothing);
  });

  testWidgets('card fields are not autofilled or learned', (tester) async {
    await open(tester, FakeApi(), '/payment-methods', token: owner);

    for (final label in ['Card number', 'CVV', 'Expiry (MM/YY)']) {
      final input = tester.widget<TextField>(field(label));
      expect(input.autofillHints, isNull);
      expect(input.enableSuggestions, isFalse);
      expect(input.enableIMEPersonalizedLearning, isFalse);
    }
  });

  for (final (code, message) in [
    ('CARD_DECLINED', 'The card was declined.'),
    ('INSUFFICIENT_FUNDS', 'Not enough money on the card.'),
  ]) {
    testWidgets('$code, then another card pays', (tester) async {
      final api = withCards()..payError = (402, code);
      await open(tester, api, '/checkout/PRO', token: owner);
      await tap(tester, button('Confirm & Pay'));

      expect(find.textContaining(message), findsOneWidget);
      expect(api.bodies.last, {'paymentMethodId': 1});

      api.payError = null;
      await tap(tester, find.text('VISA •••• 4242'));
      await tap(tester, button('Confirm & Pay'));
      expect(api.bodies.last, {'paymentMethodId': 2});
      expect(find.text('Payment successful'), findsOneWidget);
      expect(find.text('Pro is active until 04-02-2027.'), findsOneWidget);
    });
  }

  testWidgets('two taps pay once', (tester) async {
    final api = withCards()..wait = Completer<void>();
    await open(tester, api, '/checkout/PRO', token: owner);
    await tester.tap(button('Confirm & Pay'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();

    api.wait!.complete();
    await tester.pumpAndSettle();
    expect(api.calls.where((call) => call.endsWith('/pay')), hasLength(1));
  });

  testWidgets('already paid: the invoice is read again', (tester) async {
    final api = withCards()
      ..payError = (409, 'INVOICE_NOT_PAYABLE')
      ..invoiceStatus = 'PAID';
    await open(tester, api, '/checkout/PRO', token: owner);
    await tap(tester, button('Confirm & Pay'));

    expect(api.calls, contains('GET /api/subscriptions/invoices/77'));
    expect(find.text('Payment successful'), findsOneWidget);
  });

  testWidgets('a lost answer reads the invoice, not paid shows an error', (
    tester,
  ) async {
    final api = withCards()..payTimeout = true;
    await open(tester, api, '/checkout/PRO', token: owner);
    await tap(tester, button('Confirm & Pay'));

    expect(api.calls.last, 'GET /api/subscriptions/invoices/77');
    expect(find.text('Payment successful'), findsNothing);
    expect(button('Confirm & Pay'), findsOneWidget);
  });

  testWidgets('no card: Pay is off', (tester) async {
    await open(tester, FakeApi(), '/checkout/STARTER', token: owner);

    expect(find.text('No saved cards.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('status card on trial, with a button to the plans', (
    tester,
  ) async {
    await open(tester, FakeApi(), '/my-properties', token: owner);

    expect(find.text('10 days left'), findsOneWidget);
    expect(find.text('• Listings used: 2 / 5'), findsOneWidget);
    expect(find.textContaining('limit'), findsNothing);
    await tap(tester, find.text('See plans'));
    expect(find.text('Current plan'), findsOneWidget);
  });

  testWidgets('status card of a paid plan at its limit', (tester) async {
    final api = FakeApi()
      ..mine = subscription('STARTER', 'ACTIVE')
      ..active = 5;
    await open(tester, api, '/my-properties', token: owner);

    expect(find.text('Active'), findsOneWidget);
    expect(find.text('You reached your listing limit.'), findsOneWidget);
  });

  testWidgets('late plan: days to pay, then pays the same plan', (
    tester,
  ) async {
    final api = withCards()
      ..mine = subscription(
        'PRO',
        'PAST_DUE',
        limit: 10,
        days: 0,
        graceDays: 2,
      );
    await open(tester, api, '/my-properties', token: owner);

    expect(find.text('Payment late'), findsOneWidget);
    expect(find.text('2 days left'), findsOneWidget);
    expect(find.textContaining('Pay before'), findsOneWidget);
    expect(find.text('• Listings used: 2 / 10'), findsOneWidget);
    expect(find.text('Cancel plan'), findsNothing);
    await tap(tester, button('Pay now'));
    expect(api.calls, contains('POST /api/subscriptions/checkout'));
    expect(api.bodies.last, {'planCode': 'PRO'});
  });

  testWidgets('the last moment to pay is in Phnom Penh time', (tester) async {
    final grace = DateTime.now().toUtc().add(const Duration(days: 2));
    final api = FakeApi()
      ..mine = {
        ...subscription('PRO', 'PAST_DUE', limit: 10, days: 0),
        'graceUntil': DateTime.utc(
          grace.year,
          grace.month,
          grace.day,
          20,
          5,
        ).toIso8601String(),
      };
    await open(tester, api, '/my-properties', token: owner);
    // 20:05 UTC is 03:05 on the next day
    final next = showDate(DateTime.utc(grace.year, grace.month, grace.day + 1));
    expect(find.textContaining('Pay before $next 03:05'), findsOneWidget);
  });

  testWidgets('late days are over, the job did not run yet', (tester) async {
    final api = FakeApi()
      ..mine = subscription(
        'PRO',
        'PAST_DUE',
        limit: 0,
        days: -3,
        graceDays: 0,
      );
    await open(tester, api, '/my-properties', token: owner);
    expect(find.text('Ended'), findsOneWidget);
    expect(find.text('Pay now'), findsNothing);
    expect(find.text('Cancel plan'), findsNothing);
  });

  testWidgets('a renewal that waits for the job', (tester) async {
    final api = FakeApi()
      ..mine = subscription('PRO', 'ACTIVE', limit: 10, days: 0);
    await open(tester, api, '/my-properties', token: owner);
    expect(find.text('Active'), findsOneWidget);
    expect(find.textContaining('Renews'), findsNothing);
    expect(find.text('Cancel plan'), findsNothing);
    await tap(tester, button('See plans'));
    // Only Pro, not the lower one
    expect(find.text('Choose plan'), findsOneWidget);
  });

  testWidgets('a trial can be cancelled too', (tester) async {
    final api = FakeApi();
    await open(tester, api, '/my-properties', token: owner);
    await tap(tester, find.text('Cancel plan'));
    await tap(tester, find.text('Cancel plan').last);
    expect(api.calls, contains('POST /api/subscriptions/cancel'));
    expect(find.text('Keep renewing'), findsOneWidget);
  });

  testWidgets('late trial pays Starter', (tester) async {
    final api = withCards()
      ..mine = subscription('TRIAL', 'PAST_DUE', days: 0, graceDays: 3);
    await open(tester, api, '/my-properties', token: owner);
    await tap(tester, button('Pay now'));
    expect(api.bodies.last, {'planCode': 'STARTER'});
  });

  testWidgets('late Pro is not offered Starter', (tester) async {
    final api = FakeApi()
      ..mine = subscription(
        'PRO',
        'PAST_DUE',
        limit: 10,
        days: 0,
        graceDays: 2,
      );
    await open(tester, api, '/plans', token: owner);
    expect(find.text('Choose plan'), findsOneWidget);
  });

  testWidgets('cancel asks first, then the plan can be resumed', (
    tester,
  ) async {
    final api = FakeApi()..mine = subscription('STARTER', 'ACTIVE');
    await open(tester, api, '/my-properties', token: owner);
    expect(find.textContaining('Renews'), findsOneWidget);

    await tap(tester, find.text('Cancel plan'));
    await tap(tester, find.text('Keep plan'));
    expect(api.calls, isNot(contains('POST /api/subscriptions/cancel')));

    await tap(tester, find.text('Cancel plan'));
    await tap(tester, find.text('Cancel plan').last);
    expect(api.calls, contains('POST /api/subscriptions/cancel'));
    expect(find.textContaining('is not renewed'), findsOneWidget);
    expect(find.textContaining('Ends'), findsOneWidget);

    await tap(tester, find.text('Keep renewing'));
    expect(api.calls, contains('POST /api/subscriptions/resume'));
    expect(find.text('Cancel plan'), findsOneWidget);
  });

  testWidgets('cancel refused: shows why and reads the plan again', (
    tester,
  ) async {
    final api = FakeApi()
      ..mine = subscription('STARTER', 'ACTIVE')
      ..cancelError = (409, 'SUBSCRIPTION_NOT_RUNNING');
    await open(tester, api, '/my-properties', token: owner);
    await tap(tester, find.text('Cancel plan'));
    api.calls.clear();
    await tester.tap(find.text('Cancel plan').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('not running'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(api.calls, contains('plan'));
  });

  testWidgets('late plan in Khmer', (tester) async {
    final api = FakeApi()
      ..mine = subscription('STARTER', 'PAST_DUE', days: 0, graceDays: 1);
    await open(tester, api, '/my-properties', token: owner, language: 'km');
    expect(find.text('យឺតបង់ប្រាក់'), findsOneWidget);
    expect(button('បង់ឥឡូវ'), findsOneWidget);
  });

  testWidgets('status card when the plan is over', (tester) async {
    final api = FakeApi()
      ..mine = subscription('TRIAL', 'EXPIRED', limit: 0, days: -3);
    await open(tester, api, '/my-properties', token: owner);

    expect(find.text('Ended'), findsOneWidget);
    expect(find.textContaining('No running plan'), findsOneWidget);
    expect(find.text('See plans'), findsOneWidget);
  });

  for (final path in ['/payment-methods', '/checkout/PRO']) {
    testWidgets('$path needs an owner', (tester) async {
      final api = FakeApi();
      await open(tester, api, path, token: tenant);
      expect(find.text('Log in as an owner to see this.'), findsOneWidget);
      expect(button('Log in'), findsNothing);
      expect(api.calls, isEmpty);
    });

    testWidgets('$path logged out', (tester) async {
      final api = FakeApi();
      await open(tester, api, path);
      expect(button('Log in'), findsOneWidget);
      expect(api.calls, isEmpty);
    });
  }

  testWidgets('plans logged out asks to log in', (tester) async {
    await open(tester, FakeApi(), '/plans');

    expect(find.text('Sign in to see the plans'), findsOneWidget);
    expect(find.byType(PlanCard), findsNothing);
  });

  testWidgets('Settings: a tenant upgrades, an owner has cards', (
    tester,
  ) async {
    await open(tester, FakeApi(), '/owner-settings', token: tenant);
    expect(find.text('Payment methods'), findsNothing);
    await tap(tester, find.text('Upgrade to Business'));
    expect(find.text('Plans'), findsOneWidget);
  });

  testWidgets('Settings: an owner opens Payment methods', (tester) async {
    await open(tester, FakeApi(), '/owner-settings', token: owner);
    expect(find.text('Upgrade to Business'), findsNothing);
    await tap(tester, find.text('Payment methods'));
    expect(find.text('Card details'), findsOneWidget);
  });

  testWidgets('Khmer plans', (tester) async {
    await open(tester, FakeApi(), '/plans', token: tenant, language: 'km');

    expect(find.text('ជ្រើស Plan'), findsNWidgets(2));
    expect(find.text('• Free trial 14 ថ្ងៃ'), findsOneWidget);
  });
}
