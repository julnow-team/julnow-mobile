import 'package:dio/dio.dart';

// Sends the app language on every request, so the API answers in en or km.
class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._languageCode);

  // Read at request time, so a language change needs no new Dio.
  final String Function() _languageCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _languageCode();
    handler.next(options);
  }
}
