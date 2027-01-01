import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';

const _provinceKey = 'homeProvince';
const defaultProvince = 'Phnom Penh';

// The province picked on Home, saved on the phone only. The app has no GPS.
final homeProvinceProvider = NotifierProvider<HomeProvince, String>(
  HomeProvince.new,
);

class HomeProvince extends Notifier<String> {
  @override
  String build() =>
      ref.watch(prefsProvider).getString(_provinceKey) ?? defaultProvince;

  Future<void> set(String value) async {
    state = value;
    await ref.read(prefsProvider).setString(_provinceKey, value);
  }
}

// Owners type the province by hand, so case and spaces can differ
bool sameProvince(String a, String b) =>
    a.trim().toLowerCase() == b.trim().toLowerCase();
