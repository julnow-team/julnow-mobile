import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/profile_repository.dart';
import 'profile_error_text.dart';

// Confirm step with the password. Closes with true when the account is deleted.
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  ConsumerState<DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final _password = TextEditingController();

  bool _sending = false;
  bool _empty = false;
  Object? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _empty = _password.text.isEmpty;
      _error = null;
    });
    if (_empty) return;

    setState(() => _sending = true);
    try {
      await ref.read(profileRepositoryProvider).deleteAccount(_password.text);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final colors = context.colors;
    final error = _error;

    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        scrollable: true,
        title: Text(t.deleteAccountTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.deleteAccountHint),
            const SizedBox(height: 16),
            AppTextField(
              label: t.password,
              controller: _password,
              isPassword: true,
              enabled: !_sending,
              onSubmitted: (_) => _delete(),
              errorText: _empty ? t.errorRequired : null,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                profileErrorText(context, error),
                style: TextStyle(color: colors.danger),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: colors.accent),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: _sending ? null : _delete,
            style: TextButton.styleFrom(foregroundColor: colors.danger),
            child: _sending
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: t.delete,
                    ),
                  )
                : Text(t.delete),
          ),
        ],
      ),
    );
  }
}
