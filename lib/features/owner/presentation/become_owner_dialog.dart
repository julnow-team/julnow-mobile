import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_provider.dart';

// Confirm step of the upgrade to owner. Closes with true when it worked.
class BecomeOwnerDialog extends ConsumerStatefulWidget {
  const BecomeOwnerDialog({super.key});

  @override
  ConsumerState<BecomeOwnerDialog> createState() => _BecomeOwnerDialogState();
}

class _BecomeOwnerDialogState extends ConsumerState<BecomeOwnerDialog> {
  bool _sending = false;
  Object? _error;

  Future<void> _upgrade() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final repository = ref.read(authRepositoryProvider);
    final session = ref.read(sessionProvider.notifier);
    try {
      // The old token still says TENANT, so keep the new one
      await session.signIn(await repository.upgradeToOwner());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  String _errorMessage(AppLocalizations t, Object error) {
    return switch (error is ApiException ? error.code : null) {
      'ALREADY_OWNER' => t.alreadyOwner,
      'ACCOUNT_SUSPENDED' => t.errorAccountSuspended,
      'EMAIL_NOT_VERIFIED' => t.errorEmailNotVerified,
      _ => errorText(context, error),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        title: Text(t.becomeOwnerTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.becomeOwnerHint),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage(t, _error!),
                style: const TextStyle(color: AppColors.danger),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryLight,
            ),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: _sending ? null : _upgrade,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryLight,
            ),
            child: _sending
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: t.becomeOwner,
                    ),
                  )
                : Text(t.becomeOwner),
          ),
        ],
      ),
    );
  }
}
