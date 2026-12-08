import 'dart:typed_data';

import 'package:dio/dio.dart';

// Answers every request with one status and body, no real network.
// Use it with: dio.httpClientAdapter = FakeAdapter(...)
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter({this.statusCode = 200, this.body = '[]'});

  final int statusCode;
  final String body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
