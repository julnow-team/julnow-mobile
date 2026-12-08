import 'package:dio/dio.dart';

// One error type for every API call.
// code is the UPPER_SNAKE code from the server body { code, detail },
// or a code made here when there is no response or no code in the body.
class ApiException implements Exception {
  const ApiException({required this.code, this.statusCode, this.detail});

  static const networkError = 'NETWORK_ERROR';
  static const unknownError = 'UNKNOWN_ERROR';

  final String code;
  final int? statusCode; // null when the server was not reached
  final String? detail; // server text, for logs only (English)

  factory ApiException.from(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const ApiException(code: networkError),
      DioExceptionType.badResponse => _fromResponse(e.response),
      _ => const ApiException(code: unknownError),
    };
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final body = response?.data;
    final detail = body is Map && body['detail'] is String
        ? body['detail'] as String
        : null;

    if (body is Map && body['code'] is String) {
      return ApiException(
        code: body['code'] as String,
        statusCode: status,
        detail: detail,
      );
    }
    // No code in the body (for example the gateway 503 sends only detail)
    return ApiException(
      code: _codeForStatus(status),
      statusCode: status,
      detail: detail,
    );
  }

  static String _codeForStatus(int? status) {
    return switch (status) {
      401 => 'UNAUTHORIZED',
      403 => 'FORBIDDEN',
      404 => 'NOT_FOUND',
      503 => 'SERVICE_UNAVAILABLE',
      final s? when s >= 500 => 'INTERNAL_ERROR',
      _ => unknownError,
    };
  }

  @override
  String toString() => 'ApiException($statusCode, $code, $detail)';
}
