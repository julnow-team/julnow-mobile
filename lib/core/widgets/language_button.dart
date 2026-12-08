import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/locale_provider.dart';

// Each language is shown in its own name, so these are not translated.
const _languageNames = {'en': 'English', 'km': 'ខ្មែរ'};

class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;

    return PopupMenuButton<String>(
      icon: const Icon(Icons.translate),
      tooltip: AppLocalizations.of(context).language,
      onSelected: (code) =>
          ref.read(localeProvider.notifier).change(Locale(code)),
      itemBuilder: (context) => [
        for (final code in supportedLanguages)
          CheckedPopupMenuItem(
            value: code,
            checked: code == current,
            child: Text(_languageNames[code]!),
          ),
      ],
    );
  }
}
