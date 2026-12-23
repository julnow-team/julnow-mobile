import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/gen/app_localizations.dart';
import 'package:julnow_mobile/features/auth/data/auth_repository.dart';
import 'package:julnow_mobile/features/auth/presentation/auth_error_text.dart';
import 'package:julnow_mobile/features/auth/presentation/auth_validators.dart';

import '../../helpers/test_app.dart';

void main() {
  test('form rules', () async {
    final t = await AppLocalizations.delegate.load(const Locale('en'));

    expect(nameError(t, ' '), isNotNull);
    expect(nameError(t, 'a' * 101), isNotNull);
    expect(nameError(t, 'Sok Dara'), isNull);
    expect(emailError(t, 'dara'), isNotNull);
    expect(emailError(t, ' dara@example.com '), isNull);
    expect(phoneError(t, ''), isNull);
    expect(phoneError(t, '012 345 678'), isNull);
    expect(phoneError(t, '+85512345678'), isNull);
    expect(phoneError(t, '12345'), isNotNull);
    expect(newPasswordError(t, '1234567'), isNotNull);
    expect(newPasswordError(t, '12345678'), isNull);
    // 25 Khmer letters are 75 bytes
    expect(newPasswordError(t, 'ក' * 25), t.errorPasswordLong);
  });

  for (final language in ['en', 'km']) {
    testWidgets('every error code has its own text ($language)', (
      tester,
    ) async {
      await pumpTestApp(tester, const SizedBox(), language: language);
      final context = tester.element(find.byType(SizedBox).first);
      String text(String code) =>
          authErrorText(context, AuthException(code: code));

      final codes = [
        'VALIDATION_FAILED',
        'LOGIN_INVALID',
        'EMAIL_NOT_VERIFIED',
        'ACCOUNT_SUSPENDED',
        'ACCOUNT_EXPIRED',
        'EMAIL_TAKEN',
        'PHONE_TAKEN',
        'OTP_INVALID',
        'OTP_LOCKED',
        'OTP_EXPIRED',
        'PASSWORD_CHANGED',
        'OTP_RESEND_TOO_SOON',
        'NETWORK_ERROR',
      ];
      final texts = codes.map(text).toSet();

      expect(texts, hasLength(codes.length));
      expect(texts, isNot(contains(text('SOMETHING_ELSE'))));
    });
  }
}
