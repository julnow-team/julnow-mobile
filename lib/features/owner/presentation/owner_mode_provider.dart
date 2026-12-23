import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';

const ownerModeKey = 'ownerMode';

// Only which screens to show, the server decides what the user may do
final ownerModeProvider = NotifierProvider<OwnerMode, bool>(OwnerMode.new);

class OwnerMode extends Notifier<bool> {
  @override
  bool build() => ref.watch(prefsProvider).getBool(ownerModeKey) ?? false;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(prefsProvider).setBool(ownerModeKey, value);
  }
}
