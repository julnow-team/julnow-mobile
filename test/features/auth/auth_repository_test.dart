import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/auth/data/auth_repository.dart';

import '../../helpers/fake_adapter.dart';

AuthRepository repository(FakeAdapter adapter) {
  return AuthRepository(Dio()..httpClientAdapter = adapter);
}

void main() {
  test('register leaves out an empty phone', () async {
    final adapter = FakeAdapter(statusCode: 201, body: '{"resendAfter": 60}');

    final seconds = await repository(adapter).register(
      fullName: 'Sok Dara',
      email: 'dara@example.com',
      password: 'password1',
    );

    expect(seconds, 60);
    expect(adapter.requests.single.path, '/api/auth/register');
    expect(adapter.requests.single.data, {
      'fullName': 'Sok Dara',
      'email': 'dara@example.com',
      'password': 'password1',
    });
  });

  test('verify sends email, code and password', () async {
    final adapter = FakeAdapter(body: '{"accessToken": "abc"}');

    final token = await repository(adapter).verifyOtp(
      email: 'dara@example.com',
      code: '123456',
      password: 'password1',
    );

    expect(token, 'abc');
    expect(adapter.requests.single.path, '/api/auth/otp/verify');
    expect(adapter.requests.single.data, {
      'email': 'dara@example.com',
      'code': '123456',
      'password': 'password1',
    });
  });

  test('login and resend', () async {
    final login = FakeAdapter(body: '{"accessToken": "abc"}');
    expect(
      await repository(login).login(login: '012345678', password: 'x'),
      'abc',
    );
    expect(login.requests.single.data, {'login': '012345678', 'password': 'x'});

    final resend = FakeAdapter(body: '{"expiresIn": 300, "resendAfter": 60}');
    expect(await repository(resend).resendOtp('dara@example.com'), 60);
    expect(resend.requests.single.path, '/api/auth/otp/resend');
  });

  test('error keeps code, attemptsLeft and Retry-After', () async {
    final adapter = FakeAdapter(
      statusCode: 429,
      body: '{"code": "OTP_RESEND_TOO_SOON", "attemptsLeft": 3}',
      headers: {'retry-after': '42'},
    );

    await expectLater(
      repository(adapter).resendOtp('dara@example.com'),
      throwsA(
        isA<AuthException>()
            .having((e) => e.code, 'code', 'OTP_RESEND_TOO_SOON')
            .having((e) => e.retryAfter, 'retryAfter', 42)
            .having((e) => e.attemptsLeft, 'attemptsLeft', 3),
      ),
    );
  });

  test('no network', () async {
    await expectLater(
      repository(FakeAdapter.offline()).login(login: 'a', password: 'b'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiException.networkError,
        ),
      ),
    );
  });
}
