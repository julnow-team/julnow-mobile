import '../../../core/l10n/gen/app_localizations.dart';
import '../../booking/presentation/guest_step.dart';

// The limits of the API, see api-contract.md (Owner listings).
// Spaces only count as empty. null = the value is fine.

final _whole = RegExp(r'^\d+$');

String? textError(
  AppLocalizations t,
  String text,
  int max, {
  bool required = false,
}) {
  final value = text.trim();
  if (value.isEmpty) return required ? t.fieldRequired : null;
  return value.length > max ? t.guestTooLong(max) : null;
}

// USD amounts have 10 digits and 2 decimals, the size has 6 and 2
String? decimalError(AppLocalizations t, String text, {int digits = 10}) {
  final value = text.trim();
  if (value.isEmpty) return null;
  final pattern = RegExp('^\\d{1,$digits}(\\.\\d{1,2})?\$');
  return pattern.hasMatch(value) ? null : t.amountInvalid;
}

String? priceError(AppLocalizations t, String text) {
  return text.trim().isEmpty ? t.fieldRequired : decimalError(t, text);
}

String? discountError(AppLocalizations t, String text, String type) {
  final error = decimalError(t, text);
  if (error != null || type != 'PERCENT') return error;
  final value = double.tryParse(text.trim()) ?? 0;
  return value > 100 ? t.percentTooHigh : null;
}

String? sizeError(AppLocalizations t, String text) {
  final error = decimalError(t, text, digits: 6);
  if (error != null) return error;
  return double.tryParse(text.trim()) == 0 ? t.sizeTooSmall : null;
}

String? wholeError(AppLocalizations t, String text, int min, int max) {
  final value = text.trim();
  if (value.isEmpty) return null;
  final number = _whole.hasMatch(value) ? int.tryParse(value) : null;
  if (number != null && number >= min && number <= max) return null;
  return t.numberRange('$min', '$max');
}

String? emailError(AppLocalizations t, String text) => guestEmailError(t, text);
