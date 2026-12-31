import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/router/app_router.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/login_screen.dart';
import 'package:julnow_mobile/features/auth/presentation/session_provider.dart';
import 'package:julnow_mobile/features/auth/presentation/verify_screen.dart';
import 'package:julnow_mobile/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_adapter.dart';
import '../../helpers/fake_token_storage.dart';

late Dio dio;
late ProviderContainer container;

Future<void> pumpApp(
  WidgetTester tester, {
  bool startSeen = true,
  String? savedToken,
}) async {
  // Tall screen, so every form fits
  tester.view.physicalSize = const Size(440, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'startSeen': startSeen});
  final prefs = await SharedPreferences.getInstance();
  dio = Dio()..httpClientAdapter = FakeAdapter();
  container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      dioProvider.overrideWithValue(dio),
      tokenStorageProvider.overrideWithValue(FakeTokenStorage(savedToken)),
    ],
    retry: (retryCount, error) => null,
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const JulNowApp()),
  );
  await tester.pumpAndSettle();
}

Future<void> openLogin(WidgetTester tester) async {
  await tester.tap(find.text('Log in'));
  await tester.pumpAndSettle();
}

Future<void> submitLogin(WidgetTester tester, String login) async {
  await tester.enterText(find.byType(TextField).first, login);
  await tester.enterText(find.byType(TextField).last, 'password1');
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first start: Get Started goes to Home and is remembered', (
    tester,
  ) async {
    await pumpApp(tester, startSeen: false);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    final prefs = container.read(prefsProvider);
    expect(prefs.getBool('startSeen'), isTrue);
  });

  testWidgets('login goes back and keeps the token; a 401 ends it', (
    tester,
  ) async {
    await pumpApp(tester);
    await openLogin(tester);
    dio.httpClientAdapter = FakeAdapter(body: '{"accessToken": "abc"}');
    await submitLogin(tester, 'dara@example.com');

    expect(find.byType(LoginScreen), findsNothing);
    expect(container.read(loggedInProvider), isTrue);
    expect(find.text('Log in'), findsNothing);

    final rejected = FakeAdapter(statusCode: 401, body: '{}');
    dio.httpClientAdapter = rejected;
    await tester.runAsync(
      () => dio.get<void>('/api/bookings').then((_) {}, onError: (_) {}),
    );
    await tester.pumpAndSettle();

    expect(rejected.requests.single.headers['Authorization'], 'Bearer abc');
    expect(container.read(loggedInProvider), isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a saved token survives a restart, Home does not ask to log in', (
    tester,
  ) async {
    await pumpApp(tester, savedToken: 'old');

    expect(container.read(loggedInProvider), isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('the links without an API open Coming soon', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    Future<void> opensAndCloses(String link) async {
      await tester.ensureVisible(find.text(link));
      await tester.tap(find.text(link));
      await tester.pumpAndSettle();
      expect(find.byType(ComingSoonView), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }

    await opensAndCloses('Forgot password?');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    await opensAndCloses('Terms of service');
    await opensAndCloses('Privacy policy');

    container.read(routerProvider).push('/verify');
    await tester.pumpAndSettle();
    await opensAndCloses('Need help?');
  });

  testWidgets('Forgot password is off while a login runs', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    // Holds the request until the test answers it
    late void Function() answer;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => answer = () => handler.resolve(
          Response(requestOptions: options, data: {'accessToken': 'abc'}),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'dara@example.com');
    await tester.enterText(find.byType(TextField).last, 'password1');
    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 100));

    final link = find.widgetWithText(TextButton, 'Forgot password?');
    expect(tester.widget<TextButton>(link).onPressed, isNull);

    answer();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('wrong login stays on the form', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    dio.httpClientAdapter = FakeAdapter(
      statusCode: 401,
      body: '{"code": "LOGIN_INVALID"}',
    );
    await submitLogin(tester, 'dara@example.com');

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Wrong email, phone or password.'), findsOneWidget);
  });

  testWidgets('not verified: code screen asks a phone user for the email', (
    tester,
  ) async {
    await pumpApp(tester);
    await openLogin(tester);
    dio.httpClientAdapter = FakeAdapter(
      statusCode: 403,
      body: '{"code": "EMAIL_NOT_VERIFIED"}',
    );
    await submitLogin(tester, '012345678');

    expect(find.byType(VerifyScreen), findsOneWidget);
    // Email and code. The password is already known
    expect(find.byType(TextField), findsNWidgets(2));

    final verify = FakeAdapter(body: '{"accessToken": "abc"}');
    dio.httpClientAdapter = verify;
    await tester.enterText(find.byType(TextField).first, 'dara@example.com');
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    // The saved ids load after the login, so take the first call
    expect(verify.requests.first.data, {
      'email': 'dara@example.com',
      'code': '123456',
      'password': 'password1',
    });
    // Both the code screen and Login are closed
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('register, then a changed password goes back to Register', (
    tester,
  ) async {
    await pumpApp(tester);
    await openLogin(tester);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    dio.httpClientAdapter = FakeAdapter(
      statusCode: 201,
      body: '{"resendAfter": 60}',
    );
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Sok Dara');
    await tester.enterText(fields.at(1), 'dara@example.com');
    await tester.enterText(fields.at(3), 'password1');
    await tester.enterText(fields.at(4), 'password1');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.byType(VerifyScreen), findsOneWidget);
    expect(find.text('Send code again in 60s'), findsOneWidget);

    dio.httpClientAdapter = FakeAdapter(
      statusCode: 401,
      body: '{"code": "PASSWORD_CHANGED"}',
    );
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register again'));
    await tester.pumpAndSettle();

    expect(find.byType(VerifyScreen), findsNothing);
    expect(find.text('Create your account'), findsOneWidget);
  });
}
