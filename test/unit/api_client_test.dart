import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/network/api_client.dart';

class _StaticAdapter implements HttpClientAdapter {
  _StaticAdapter(this.status, this.body, {this.contentType});

  final int status;
  final String body;
  final String? contentType;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      ResponseBody.fromString(body, status, headers: {
        if (contentType != null) Headers.contentTypeHeader: [contentType!],
      });

  @override
  void close({bool force = false}) {}
}

ApiClient _client(int status, String body, {String? contentType}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test', responseType: ResponseType.json))
    ..httpClientAdapter = _StaticAdapter(status, body, contentType: contentType);
  return ApiClient(dio);
}

void main() {
  group('ApiClient empty bodies', () {
    // The backend answers mark-read, read-all and logout with 204 No Content.
    test('POST answered with 204 No Content returns an empty map', () async {
      expect(await _client(204, '').postJson('/api/v1/notifications/read-all'), isEmpty);
    });

    test('PUT and PATCH answered with 204 return an empty map', () async {
      expect(await _client(204, '').putJson('/x'), isEmpty);
      expect(await _client(204, '').patchJson('/x'), isEmpty);
    });

    test('200 with an empty body returns an empty map', () async {
      expect(await _client(200, '').postJson('/x'), isEmpty);
    });

    test('a JSON object body is still parsed', () async {
      final json = await _client(200, '{"id":"1"}', contentType: 'application/json').postJson('/x');
      expect(json['id'], '1');
    });
  });
}
