import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/locale_provider.dart';
import 'pill_switch.dart';

// Each language is shown in its own name, so these are not translated.
const _names = {'en': 'English', 'km': 'ខ្មែរ'};
const _shortNames = {'en': 'EN', 'km': 'ខ្មែរ'};

// For a row of Settings or the side menu
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    PillOption<String> option(String code) =>
        (value: code, label: _names[code]!, child: Text(_shortNames[code]!));

    return PillSwitch(
      first: option('en'),
      second: option('km'),
      value: ref.watch(localeProvider).languageCode,
      onChanged: (code) =>
          ref.read(localeProvider.notifier).change(Locale(code)),
    );
  }
}
