import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_palette.dart';

// For features without an API. When the real one lands, replace the
// showComingSoon line at its entry point with the real route.
Future<void> showComingSoon(
  BuildContext context, {
  IconData icon = CupertinoIcons.hammer,
}) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the bottom nav of the tabs
    useRootNavigator: true,
    backgroundColor: context.colors.surface,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(child: ComingSoonView(icon: icon)),
    ),
  );
}

class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key, this.icon = CupertinoIcons.hammer});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: context.colors.accent),
            const SizedBox(height: 12),
            Text(
              t.comingSoonTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              t.comingSoonText,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
