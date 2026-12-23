import 'package:flutter/widgets.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../data/auth_repository.dart';

// Text for the auth error codes, other errors use errorText
String authErrorText(BuildContext context, Object error) {
  if (error is! AuthException) return errorText(context, error);
  final t = AppLocalizations.of(context);

  return switch (error.code) {
    'VALIDATION_FAILED' => t.errorValidation,
    'LOGIN_INVALID' => t.errorLoginInvalid,
    'EMAIL_NOT_VERIFIED' => t.errorEmailNotVerified,
    'ACCOUNT_SUSPENDED' => t.errorAccountSuspended,
    'ACCOUNT_EXPIRED' => t.errorAccountExpired,
    'EMAIL_TAKEN' => t.errorEmailTaken,
    'PHONE_TAKEN' => t.errorPhoneTaken,
    'OTP_INVALID' => t.errorOtpInvalid(error.attemptsLeft ?? 0),
    'OTP_LOCKED' => t.errorOtpLocked,
    'OTP_EXPIRED' => t.errorOtpExpired,
    'PASSWORD_CHANGED' => t.errorPasswordChanged,
    'OTP_RESEND_TOO_SOON' => t.errorResendTooSoon(error.retryAfter ?? 60),
    _ => errorText(context, error),
  };
}
