import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/gen/app_localizations.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Shows one widget with the app setup (Riverpod, l10n, saved language).
// Pass overrides to replace a repository with a fake.
Future<void> pumpTestApp(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  String language = 'en',
}) async {
  SharedPreferences.setMockInitialValues({'language': language});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs), ...overrides],
      retry: (retryCount, error) => null,
      child: MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: child),
      ),
    ),
  );
}
