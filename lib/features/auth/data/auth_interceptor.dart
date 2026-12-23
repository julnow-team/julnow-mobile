import 'package:dio/dio.dart';

// These forms have no token, their 401 is a form error
const _noToken = {
  '/api/auth/register',
  '/api/auth/otp/verify',
  '/api/auth/otp/resend',
  '/api/auth/login',
};

// Adds the access token, and ends the session when the API rejects it.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.token, required this.onExpired});

  final String? Function() token;
  final void Function() onExpired;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final current = token();
    if (current != null && !_noToken.contains(options.path)) {
      options.headers['Authorization'] = 'Bearer $current';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sent = err.requestOptions.headers['Authorization'];
    // An old call that fails after a new login must not log the user out
    if (err.response?.statusCode == 401 && sent == 'Bearer ${token()}') {
      onExpired();
    }
    handler.next(err);
  }
}
