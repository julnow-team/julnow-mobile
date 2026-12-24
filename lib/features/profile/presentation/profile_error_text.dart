import 'package:flutter/widgets.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';

// Texts for the codes of /api/auth/me
String profileErrorText(BuildContext context, Object error) {
  final t = AppLocalizations.of(context);

  return switch (error is ApiException ? error.code : null) {
    'VALIDATION_FAILED' => t.errorValidation,
    'PHONE_TAKEN' => t.errorPhoneTaken,
    'ACCOUNT_SUSPENDED' => t.errorAccountSuspended,
    'PASSWORD_INVALID' => t.errorWrongPassword,
    'OWNER_DELETE_NOT_ALLOWED' => t.errorOwnerDelete,
    _ => errorText(context, error),
  };
}
