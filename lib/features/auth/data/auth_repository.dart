import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});

// ApiException with the two extra values of the code screens
class AuthException extends ApiException {
  const AuthException({
    required super.code,
    super.statusCode,
    super.detail,
    this.attemptsLeft,
    this.retryAfter,
  });

  final int? attemptsLeft; // OTP_INVALID
  final int? retryAfter; // seconds, OTP_RESEND_TOO_SOON
}

// Mobile auth, see api-contract.md
class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  // Returns the seconds to wait before "send code again"
  Future<int> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final data = await _post('/api/auth/register', {
      'fullName': fullName,
      'email': email,
      'phone': ?phone,
      'password': password,
    });
    return data['resendAfter'] as int;
  }

  // Returns the access token
  Future<String> verifyOtp({
    required String email,
    required String code,
    required String password,
  }) async {
    final data = await _post('/api/auth/otp/verify', {
      'email': email,
      'code': code,
      'password': password,
    });
    return data['accessToken'] as String;
  }

  Future<int> resendOtp(String email) async {
    final data = await _post('/api/auth/otp/resend', {'email': email});
    return data['resendAfter'] as int;
  }

  Future<String> login({
    required String login,
    required String password,
  }) async {
    final data = await _post('/api/auth/login', {
      'login': login,
      'password': password,
    });
    return data['accessToken'] as String;
  }

  // A TENANT becomes OWNER. The new token has the new role.
  Future<String> upgradeToOwner() async {
    final data = await _post('/api/auth/upgrade-to-owner');
    return data['accessToken'] as String;
  }

  Future<Map<String, dynamic>> _post(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return response.data!;
    } on DioException catch (e) {
      final error = ApiException.from(e);
      final data = e.response?.data;
      throw AuthException(
        code: error.code,
        statusCode: error.statusCode,
        detail: error.detail,
        attemptsLeft: data is Map ? data['attemptsLeft'] as int? : null,
        retryAfter: int.tryParse(
          e.response?.headers.value('retry-after') ?? '',
        ),
      );
    }
  }
}
