import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer.test(
    overrides: [prefsProvider.overrideWithValue(prefs)],
  );
}

void main() {
  test('nothing saved -> English (test phone is not Khmer)', () async {
    final container = await makeContainer({});

    expect(container.read(localeProvider), const Locale('en'));
  });

  test('change saves the language', () async {
    final container = await makeContainer({});

    await container.read(localeProvider.notifier).change(const Locale('km'));

    expect(container.read(localeProvider), const Locale('km'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), 'km');
  });

  test('saved km is used on the next start', () async {
    final container = await makeContainer({'language': 'km'});

    expect(container.read(localeProvider), const Locale('km'));
  });

  test('change to a language the app does not support does nothing', () async {
    final container = await makeContainer({'language': 'km'});

    await container.read(localeProvider.notifier).change(const Locale('zh'));

    expect(container.read(localeProvider), const Locale('km'));
  });

  test('a saved language the app does not support is ignored', () async {
    final container = await makeContainer({'language': 'zh'});

    expect(container.read(localeProvider), const Locale('en'));
  });
}
