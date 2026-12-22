import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

DioException badResponse(int status, Object? body) {
  final options = RequestOptions(path: '/api/test');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

DioException ofType(DioExceptionType type) {
  return DioException(
    requestOptions: RequestOptions(path: '/api/test'),
    type: type,
  );
}

void main() {
  group('server body', () {
    test('uses code and detail from the body', () {
      final e = ApiException.from(
        badResponse(404, {'code': 'NOT_FOUND', 'detail': 'Listing not found'}),
      );

      expect(e.code, 'NOT_FOUND');
      expect(e.statusCode, 404);
      expect(e.detail, 'Listing not found');
    });

    test('keeps a feature code the app does not know', () {
      final e = ApiException.from(
        badResponse(400, {'code': 'MFA_INVALID', 'detail': 'Wrong code'}),
      );

      expect(e.code, 'MFA_INVALID');
    });
  });

  group('no code in the body', () {
    test('gateway 503 with only detail -> SERVICE_UNAVAILABLE', () {
      final e = ApiException.from(
        badResponse(503, {'detail': 'listing-service is not running'}),
      );

      expect(e.code, 'SERVICE_UNAVAILABLE');
      expect(e.detail, 'listing-service is not running');
    });

    test('500 with an HTML body -> INTERNAL_ERROR', () {
      final e = ApiException.from(badResponse(500, '<html>error</html>'));

      expect(e.code, 'INTERNAL_ERROR');
      expect(e.detail, isNull);
    });

    test('401 without body -> UNAUTHORIZED', () {
      expect(ApiException.from(badResponse(401, null)).code, 'UNAUTHORIZED');
    });

    test('403 and 404 without body', () {
      expect(ApiException.from(badResponse(403, null)).code, 'FORBIDDEN');
      expect(ApiException.from(badResponse(404, '')).code, 'NOT_FOUND');
    });

    test('other status -> UNKNOWN_ERROR', () {
      expect(ApiException.from(badResponse(418, null)).code, 'UNKNOWN_ERROR');
    });
  });

  group('no response', () {
    for (final type in [
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      test('$type -> NETWORK_ERROR', () {
        final e = ApiException.from(ofType(type));

        expect(e.code, ApiException.networkError);
        expect(e.statusCode, isNull);
      });
    }

    test('cancel -> UNKNOWN_ERROR', () {
      expect(
        ApiException.from(ofType(DioExceptionType.cancel)).code,
        'UNKNOWN_ERROR',
      );
    });
  });

  group('dioProvider timeouts', () {
    late ProviderContainer container;
    late Dio dio;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer.test(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      dio = container.read(dioProvider);
    });

    test('connect and receive timeouts are set', () {
      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.receiveTimeout, const Duration(seconds: 10));
    });

    test('a server that does not answer in time -> NETWORK_ERROR', () async {
      // Local server that accepts the request and never answers
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {});
      addTearDown(() => server.close(force: true));

      dio.options
        ..baseUrl = 'http://127.0.0.1:${server.port}'
        ..receiveTimeout = const Duration(milliseconds: 200);

      try {
        await dio.get<dynamic>('/api/categories');
        fail('expected a timeout');
      } on DioException catch (e) {
        expect(e.type, DioExceptionType.receiveTimeout);
        expect(ApiException.from(e).code, ApiException.networkError);
      }
    });
  });
}
