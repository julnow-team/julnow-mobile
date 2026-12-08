import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home shows the app name and changes to Khmer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        retry: (retryCount, error) => null,
        child: const JulNowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JulNow'), findsOneWidget);
    expect(find.text('Rent anything, anytime'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'ខ្មែរ'));
    await tester.pumpAndSettle();

    expect(find.text('ជួលអ្វីក៏បាន គ្រប់ពេល'), findsOneWidget);
    expect(find.text('ចូលគណនី'), findsOneWidget);
    expect(prefs.getString('language'), 'km');
  });
}
