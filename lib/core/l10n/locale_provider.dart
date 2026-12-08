import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// main.dart loads SharedPreferences before runApp and overrides this.
final prefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('prefsProvider must be overridden in main.dart');
});

const supportedLanguages = ['en', 'km'];
const _languageKey = 'language';

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.watch(prefsProvider).getString(_languageKey);
    if (saved != null && supportedLanguages.contains(saved)) {
      return Locale(saved);
    }
    // First start: Khmer if the phone is in Khmer, else English
    final phone = PlatformDispatcher.instance.locale.languageCode;
    return Locale(phone == 'km' ? 'km' : 'en');
  }

  Future<void> change(Locale locale) async {
    if (!supportedLanguages.contains(locale.languageCode)) return;
    state = locale;
    await ref.read(prefsProvider).setString(_languageKey, locale.languageCode);
  }
}
