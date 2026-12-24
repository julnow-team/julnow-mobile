import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/locale_provider.dart';
import 'language_interceptor.dart';

// Android emulator reaches the computer at 10.0.2.2, not localhost.
// Change it at run time: flutter run --dart-define=API_URL=http://192.168.1.10:8090
const apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8090',
);

// Uploaded photos come as a path, demo photos as a full link
String photoUrl(String url) => url.startsWith('/') ? '$apiBaseUrl$url' : url;

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );
  dio.interceptors.add(
    LanguageInterceptor(() => ref.read(localeProvider).languageCode),
  );
  return dio;
});
