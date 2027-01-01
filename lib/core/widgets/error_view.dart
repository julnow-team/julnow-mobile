import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../l10n/error_text.dart';
import '../l10n/gen/app_localizations.dart';
import '../theme/app_palette.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.compact = false,
  });

  final Object error;
  final VoidCallback onRetry;
  // One line for small places, for example a row of cards
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final message = errorText(context, error);
    final retry = AppLocalizations.of(context).tryAgain;

    if (compact) {
      return Row(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            color: context.colors.danger,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          TextButton(onPressed: onRetry, child: Text(retry)),
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.exclamationmark_circle,
              size: 48,
              color: context.colors.danger,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(retry)),
          ],
        ),
      ),
    );
  }
}
