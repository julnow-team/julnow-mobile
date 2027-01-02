import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/theme_provider.dart';
import 'pill_switch.dart';

// Names the mode in use. Tapping the row changes it too.
class ThemeTile extends ConsumerWidget {
  const ThemeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final dark = ref.watch(darkModeProvider);
    final mode = ref.read(darkModeProvider.notifier);

    return ListTile(
      leading: Icon(dark ? CupertinoIcons.moon : CupertinoIcons.sun_max),
      title: Text(dark ? t.darkMode : t.lightMode),
      trailing: PillSwitch(
        first: (
          value: false,
          label: t.lightMode,
          child: const Icon(CupertinoIcons.sun_max),
        ),
        second: (
          value: true,
          label: t.darkMode,
          child: const Icon(CupertinoIcons.moon),
        ),
        value: dark,
        onChanged: mode.set,
      ),
      onTap: () => mode.set(!dark),
    );
  }
}
