import 'package:flutter/material.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';

// Error codes of the cards and the payment
String planErrorText(BuildContext context, Object error) {
  final t = AppLocalizations.of(context);
  final code = error is ApiException ? error.code : null;

  return switch (code) {
    'CARD_DECLINED' => t.errorCardDeclined,
    'INSUFFICIENT_FUNDS' => t.errorInsufficientFunds,
    'INVOICE_NOT_PAYABLE' => t.errorInvoiceChanged,
    'ALREADY_SUBSCRIBED' => t.errorAlreadySubscribed,
    'PLAN_TOO_LOW' => t.errorPlanTooLow,
    'SUBSCRIPTION_NOT_RUNNING' => t.errorPlanNotRunning,
    'TEST_CARD_ONLY' => t.errorTestCardOnly,
    'CARD_EXPIRED' => t.errorCardExpired,
    'PAYMENT_METHOD_EXISTS' => t.errorCardExists,
    'PAYMENT_METHOD_LIMIT' => t.errorCardLimit,
    'PAYMENT_METHOD_NOT_FOUND' => t.errorCardGone,
    _ => errorText(context, error),
  };
}
