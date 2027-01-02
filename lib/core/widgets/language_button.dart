import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_palette.dart';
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

// Small button for the top of Home. It shows the language in use and opens a sheet.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;

    return Tooltip(
      message: AppLocalizations.of(context).language,
      child: TextButton(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true, // above the tab bar
          showDragHandle: true,
          backgroundColor: context.colors.surface,
          builder: (context) => const _LanguageSheet(),
        ),
        style: TextButton.styleFrom(
          foregroundColor: context.colors.textPrimary,
          backgroundColor: context.colors.fill,
          minimumSize: const Size(48, 34),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          textStyle: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        child: Text(_shortNames[current]!),
      ),
    );
  }
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).language,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final code in supportedLanguages)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(_names[code]!),
                selected: code == current,
                selectedColor: context.colors.accent,
                trailing: code == current
                    ? const Icon(CupertinoIcons.check_mark)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  ref.read(localeProvider.notifier).change(Locale(code));
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
