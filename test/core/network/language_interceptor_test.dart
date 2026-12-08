import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  test('sends the current language in Accept-Language', () async {
    SharedPreferences.setMockInitialValues({'language': 'km'});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    final adapter = FakeAdapter();
    final dio = container.read(dioProvider)..httpClientAdapter = adapter;

    await dio.get<dynamic>('/api/categories');
    expect(adapter.requests.last.headers['Accept-Language'], 'km');

    // Same Dio after a language change: the next request uses the new language
    await container.read(localeProvider.notifier).change(const Locale('en'));
    await dio.get<dynamic>('/api/categories');
    expect(adapter.requests.last.headers['Accept-Language'], 'en');
    expect(identical(container.read(dioProvider), dio), isTrue);
  });
}
