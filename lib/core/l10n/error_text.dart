import 'package:flutter/widgets.dart';

import '../network/api_exception.dart';
import 'gen/app_localizations.dart';

// Turns an error into text for the screen. The server detail is never shown.
String errorText(BuildContext context, Object error) {
  final t = AppLocalizations.of(context);
  if (error is! ApiException) return t.errorUnknown;

  return switch (error.code) {
    ApiException.networkError => t.errorNetwork,
    'UNAUTHORIZED' => t.errorUnauthorized,
    'FORBIDDEN' => t.errorForbidden,
    'NOT_FOUND' => t.errorNotFound,
    'INTERNAL_ERROR' || 'SERVICE_UNAVAILABLE' => t.errorServer,
    'AUTH_SERVICE_UNAVAILABLE' => t.errorTryLater,
    _ => t.errorUnknown,
  };
}
