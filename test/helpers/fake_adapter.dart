import 'dart:typed_data';

import 'package:dio/dio.dart';

// Answers every request with one status and body, no real network.
// Use it with: dio.httpClientAdapter = FakeAdapter(...)
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter({
    this.statusCode = 200,
    this.body = '[]',
    this.headers = const {},
  }) : offline = false;

  // Every request fails as if there is no network
  FakeAdapter.offline()
    : statusCode = 0,
      body = '',
      headers = const {},
      offline = true;

  final int statusCode;
  final String body;
  final bool offline;
  final Map<String, String> headers;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'no network (test)',
      );
    }
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        for (final entry in headers.entries) entry.key: [entry.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
