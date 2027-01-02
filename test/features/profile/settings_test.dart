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
import 'package:julnow_mobile/core/theme/theme_provider.dart';
import 'package:julnow_mobile/core/widgets/app_button.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';
import 'package:julnow_mobile/core/widgets/pill_switch.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/session_provider.dart';
import 'package:julnow_mobile/features/owner/presentation/account_drawer.dart';
import 'package:julnow_mobile/features/profile/presentation/edit_profile_screen.dart';
import 'package:julnow_mobile/features/profile/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_token_storage.dart';

class FakeApi implements HttpClientAdapter {
  Map<String, dynamic> profile = {
    'fullName': 'Sok Dara',
    'email': 'dara@example.com',
    'phone': '+85512345678',
    'avatarUrl': null,
    'location': 'Phnom Penh',
    'bio': null,
  };
  // Error answers of GET, PUT and DELETE, null = it works
  (int, String)? loadError;
  (int, String)? saveError;
  (int, String)? deleteError;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    var code = 200;
    Object body = <dynamic>[];
    if (options.path == '/api/listings') {
      body = {'items': <dynamic>[], 'page': 0, 'totalPages': 0};
    } else if (options.path == '/api/auth/me') {
      requests.add(options);
      final error = switch (options.method) {
        'GET' => loadError,
        'PUT' => saveError,
        'DELETE' => deleteError,
        _ => null,
      };
      if (error != null) {
        code = error.$1;
        body = {'code': error.$2};
      } else if (options.method == 'DELETE') {
        return ResponseBody.fromString('', 204);
      } else {
        if (options.method == 'PUT') {
          profile = {...profile, ...options.data as Map<String, dynamic>};
        }
        body = profile;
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
late FakeTokenStorage storage;

// Starts the app and opens the Settings tab
Future<void> pumpSettings(
  WidgetTester tester,
  FakeApi api, {
  String? token = 'abc',
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(440, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'startSeen': true,
    'language': language,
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
  await tap(tester, find.byTooltip(language == 'en' ? 'Settings' : 'ការកំណត់'));
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextField, label);

Future<void> deleteWith(WidgetTester tester, String password) async {
  await tap(tester, find.text('Delete account'));
  await tester.enterText(field('Password'), password);
  await tap(tester, find.widgetWithText(TextButton, 'Delete'));
}

void main() {
  testWidgets('the side menu shows the profile, My Profile and Dark mode', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpSettings(tester, api);
    await tap(tester, find.byTooltip('Home'));
    await tap(tester, find.byTooltip('Menu'));

    final menu = find.byType(AccountDrawer);
    Finder inMenu(String text) =>
        find.descendant(of: menu, matching: find.text(text));
    expect(inMenu(api.profile['fullName'] as String), findsOneWidget);
    expect(inMenu(api.profile['email'] as String), findsOneWidget);

    final before = container.read(darkModeProvider);
    await tap(tester, inMenu('Dark mode'));
    expect(container.read(darkModeProvider), !before);

    await tap(tester, inMenu('My Profile'));
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(menu, findsNothing);
  });

  testWidgets('pull to refresh on Home loads a failed profile again', (
    tester,
  ) async {
    final api = FakeApi()..loadError = (500, 'INTERNAL_ERROR');
    await pumpSettings(tester, api);
    await tap(tester, find.byTooltip('Home'));

    api.loadError = null;
    await tester.fling(find.text('Categories'), const Offset(0, 900), 2000);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Menu'));
    expect(
      find.descendant(
        of: find.byType(AccountDrawer),
        matching: find.text('Sok Dara'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a guest sees Log in and the preferences only', (tester) async {
    final api = FakeApi();
    await pumpSettings(tester, api, token: null);

    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(find.text('Delete account'), findsNothing);
    expect(api.requests, isEmpty);
  });

  testWidgets('the rows without an API open Coming soon', (tester) async {
    await pumpSettings(tester, FakeApi(), token: null);

    for (final row in ['Notifications', 'Help Center', 'Terms & Privacy']) {
      await tap(tester, find.text(row));
      expect(find.byType(ComingSoonView), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
    expect(find.byType(Switch), findsNothing); // nothing to switch yet
  });

  testWidgets('dark mode off changes the theme and is saved', (tester) async {
    await pumpSettings(tester, FakeApi());
    Color background() => Theme.of(
      tester.element(find.byType(SettingsScreen)),
    ).scaffoldBackgroundColor;
    expect(background(), AppColors.background);

    await tap(tester, find.text('Dark mode'));

    expect(background(), AppColors.lightBackground);
    expect(container.read(prefsProvider).getBool('darkMode'), isFalse);
    // The row names the mode in use
    expect(find.text('Dark mode'), findsNothing);
    expect(find.text('Light mode'), findsOneWidget);

    await tap(tester, find.byIcon(CupertinoIcons.moon));
    expect(background(), AppColors.background);
    expect(find.text('Dark mode'), findsOneWidget);
  });

  testWidgets('the language switch changes the texts at once', (tester) async {
    await pumpSettings(tester, FakeApi());

    await tap(tester, find.text('ខ្មែរ'));
    expect(find.text('ភាសា'), findsOneWidget);
    expect(container.read(prefsProvider).getString('language'), 'km');

    await tap(tester, find.text('EN'));
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('a tap at the edge of the picked half changes nothing', (
    tester,
  ) async {
    await pumpSettings(tester, FakeApi());
    final pill = tester.getRect(find.byType(PillSwitch<bool>));
    expect(pill.height, 48);

    await tester.tapAt(pill.centerRight - const Offset(1, 0));
    await tester.pumpAndSettle();

    expect(container.read(darkModeProvider), isTrue);
  });

  testWidgets('language sheet in landscape with large Khmer text', (
    tester,
  ) async {
    await pumpSettings(tester, FakeApi(), token: null, language: 'km');
    tester.view.physicalSize = const Size(800, 360);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('ទំព័រដើម'));
    await tap(tester, find.byTooltip('ភាសា'));

    expect(find.text('English'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit profile sends the four fields', (tester) async {
    final api = FakeApi();
    await pumpSettings(tester, api);
    await tap(tester, find.text('Personal information'));

    await tester.enterText(field('Full name'), ' Sok Dalin ');
    await tester.enterText(field('Location'), '');
    await tap(tester, find.byType(AppButton));

    expect(api.requests.singleWhere((r) => r.method == 'PUT').data, {
      'fullName': 'Sok Dalin',
      'phone': '+85512345678',
      'location': null,
      'bio': null,
    });
    // Back on Settings with the new name
    expect(find.text('Sok Dalin'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('a wrong name is not sent', (tester) async {
    final api = FakeApi();
    await pumpSettings(tester, api);
    await tap(tester, find.text('Personal information'));

    await tester.enterText(field('Full name'), '  ');
    await tap(tester, find.byType(AppButton));

    expect(find.text('Required'), findsOneWidget);
    expect(api.requests.where((r) => r.method == 'PUT'), isEmpty);
  });

  testWidgets('a taken phone stays on the form', (tester) async {
    final api = FakeApi()..saveError = (409, 'PHONE_TAKEN');
    await pumpSettings(tester, api);
    await tap(tester, find.text('Personal information'));

    await tap(tester, find.byType(AppButton));

    expect(find.text('This phone number is already used.'), findsOneWidget);
  });

  testWidgets('delete clears the token and goes to the guest Home', (
    tester,
  ) async {
    await pumpSettings(tester, FakeApi());

    await deleteWith(tester, 'password1');

    expect(await storage.read(), isNull);
    expect(container.read(loggedInProvider), isFalse);
    expect(find.text('Your account is deleted.'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  for (final (code, status, text) in [
    ('PASSWORD_INVALID', 400, 'Wrong password.'),
    (
      'OWNER_DELETE_NOT_ALLOWED',
      409,
      "Owners can't delete yet. Contact JulNow.",
    ),
  ]) {
    testWidgets('delete: $code keeps the user logged in', (tester) async {
      await pumpSettings(tester, FakeApi()..deleteError = (status, code));

      await deleteWith(tester, 'password1');

      expect(find.text(text), findsOneWidget);
      expect(await storage.read(), 'abc');
    });
  }

  testWidgets('delete needs the password, cancel sends nothing', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpSettings(tester, api);

    await deleteWith(tester, '');
    expect(find.text('Required'), findsOneWidget);
    await tap(tester, find.text('Cancel'));

    expect(api.requests.where((r) => r.method == 'DELETE'), isEmpty);
    expect(await storage.read(), 'abc');
  });

  testWidgets('log out', (tester) async {
    await pumpSettings(tester, FakeApi());

    await tap(tester, find.text('Log out'));

    expect(await storage.read(), isNull);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('Khmer texts', (tester) async {
    await pumpSettings(tester, FakeApi(), language: 'km');

    expect(find.text('ផ្ទៃងងឹត'), findsOneWidget);
    expect(find.text('លុប Account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
