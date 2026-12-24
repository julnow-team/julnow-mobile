import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/locale_provider.dart';

const _darkModeKey = 'darkMode';

// Saved on the phone only. Dark is the design, so it is the default.
final darkModeProvider = NotifierProvider<DarkMode, bool>(DarkMode.new);

class DarkMode extends Notifier<bool> {
  @override
  bool build() => ref.watch(prefsProvider).getBool(_darkModeKey) ?? true;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(prefsProvider).setBool(_darkModeKey, value);
  }
}
