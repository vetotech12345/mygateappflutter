import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_client.dart';
import 'package:society_app/core/network/api_endpoints.dart';
import 'package:society_app/core/network/auth_interceptor.dart';
import 'package:society_app/core/storage/auth_tokens.dart';
import 'package:society_app/core/storage/token_storage.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late InMemoryTokenStorage storage;
  late Dio dio;
  late Dio refreshDio;
  late int expiredCalls;

  setUp(() {
    storage = InMemoryTokenStorage()..tokens = const AuthTokens(accessToken: 'old', refreshToken: 'r1');
    dio = Dio(BaseOptions(baseUrl: 'http://test'));
    refreshDio = Dio(BaseOptions(baseUrl: 'http://test'));
    expiredCalls = 0;
    final interceptor = AuthInterceptor(
      storage: storage,
      refreshClient: refreshDio,
      onSessionExpired: () => expiredCalls++,
    )..attach(dio);
    dio.interceptors.add(interceptor);
  });

  void serveApi() {
    dio.httpClientAdapter = _FakeAdapter((options) async {
      if (options.extra[AuthFlags.skipAuth] == true) {
        return _json(200, {'auth': options.headers['Authorization']});
      }
      return options.headers['Authorization'] == 'Bearer new' ? _json(200, {'ok': true}) : _json(401, {'message': 'expired'});
    });
  }

  test('refreshes once for concurrent 401s and retries the requests', () async {
    serveApi();
    final refresh = _FakeAdapter((options) async {
      expect(options.path, ApiEndpoints.refresh);
      return _json(200, {'accessToken': 'new', 'refreshToken': 'r2', 'expiresIn': 900});
    });
    refreshDio.httpClientAdapter = refresh;

    final results = await Future.wait([dio.get<dynamic>('/a'), dio.get<dynamic>('/b')]);
    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(refresh.requests, hasLength(1));
    expect(storage.tokens?.accessToken, 'new');
    expect(storage.tokens?.refreshToken, 'r2');
    expect(expiredCalls, 0);
  });

  test('a rejected refresh token clears credentials and expires the session', () async {
    serveApi();
    refreshDio.httpClientAdapter = _FakeAdapter((_) async => _json(401, {'message': 'invalid refresh token'}));

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));
    expect(expiredCalls, 1);
    expect(storage.tokens, isNull);
  });

  test('a network failure during refresh keeps the user signed in', () async {
    serveApi();
    refreshDio.httpClientAdapter = _FakeAdapter(
      (options) async => throw DioException(requestOptions: options, type: DioExceptionType.connectionError),
    );

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));
    expect(expiredCalls, 0);
    expect(storage.tokens?.accessToken, 'old');
  });

  test('auth endpoints are sent without the bearer token', () async {
    serveApi();
    final response = await dio.post<dynamic>('/login', options: Options(extra: {AuthFlags.skipAuth: true}));
    expect((response.data as Map)['auth'], isNull);
  });

  test('ApiClient maps backend errors to user-facing exceptions', () async {
    dio.httpClientAdapter = _FakeAdapter((options) async => switch (options.path) {
          '/conflict' => _json(409, {'message': 'This request has already been handled.'}),
          '/invalid' => _json(422, {
              'message': 'Invalid input',
              'errors': [
                {'field': 'mobile', 'message': 'Mobile is invalid'},
              ],
            }),
          _ => _json(503, {}),
        });
    storage.tokens = const AuthTokens(accessToken: 'new', refreshToken: 'r');
    final api = ApiClient(dio);

    await expectLater(
      api.postJson('/conflict'),
      throwsA(isA<ConflictException>().having((e) => e.message, 'message', 'This request has already been handled.')),
    );
    await expectLater(
      api.postJson('/invalid'),
      throwsA(isA<ValidationException>().having((e) => e.fieldErrors['mobile'], 'field error', 'Mobile is invalid')),
    );
    await expectLater(api.getJson('/down'), throwsA(isA<ServerException>()));
  });
}
