import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../owner/presentation/my_property_card.dart';

// On every payment screen
class TestModeNote extends StatelessWidget {
  const TestModeNote({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return NoteBanner(
      color: context.colors.warning,
      title: t.testMode,
      text: t.testModeHint,
    );
  }
}
