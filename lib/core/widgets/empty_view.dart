import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message, this.compact = false});

  // Default text is "Nothing here yet."
  final String? message;
  // One line for small places, for example a row of cards
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message ?? AppLocalizations.of(context).emptyList,
      textAlign: compact ? TextAlign.start : TextAlign.center,
      maxLines: compact ? 2 : null,
      overflow: compact ? TextOverflow.ellipsis : null,
      style: const TextStyle(color: AppColors.textMuted),
    );

    if (compact) {
      return Row(
        children: [
          const Icon(Icons.inbox_outlined, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(child: text),
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            text,
          ],
        ),
      ),
    );
  }
}
