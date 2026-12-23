import 'dart:convert';

import '../../../core/l10n/gen/app_localizations.dart';

// Same rules as the API (api-contract.md, register). null = valid.
final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _phone = RegExp(r'^(0|\+855)[1-9]\d{7,8}$');

String? requiredError(AppLocalizations t, String value) {
  return value.trim().isEmpty ? t.errorRequired : null;
}

String? nameError(AppLocalizations t, String value) {
  if (value.trim().isEmpty) return t.errorRequired;
  return value.trim().length > 100 ? t.errorNameLength : null;
}

String? emailError(AppLocalizations t, String value) {
  final email = value.trim();
  if (email.isEmpty) return t.errorRequired;
  return email.length > 150 || !_email.hasMatch(email) ? t.errorEmail : null;
}

// Optional
String? phoneError(AppLocalizations t, String value) {
  final phone = cleanPhone(value);
  return phone.isEmpty || _phone.hasMatch(phone) ? null : t.errorPhone;
}

String cleanPhone(String value) => value.replaceAll(' ', '');

String? newPasswordError(AppLocalizations t, String value) {
  if (value.isEmpty) return t.errorRequired;
  if (value.length < 8) return t.errorPasswordShort;
  // The API counts bytes, a Khmer letter is 3
  return utf8.encode(value).length > 72 ? t.errorPasswordLong : null;
}
