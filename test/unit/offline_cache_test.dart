import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_client.dart';
import 'package:society_app/core/network/api_endpoints.dart';
import 'package:society_app/core/network/offline_cache.dart';

/// Answers from [respond], or fails like a dropped connection when [offline].
class _FakeAdapter implements HttpClientAdapter {
  bool offline = false;
  int status = 200;
  Object body = const {'content': [{'id': 'v1'}], 'number': 0, 'size': 20, 'totalElements': 1, 'totalPages': 1, 'last': true};

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (offline) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _FakeAdapter adapter;
  late OfflineCache cache;
  late ApiClient api;
  final served = <DateTime>[];
  var reached = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = OfflineCache(await SharedPreferences.getInstance(), maxEntries: 3)..scope = 'usr_grd@soc_1';
    adapter = _FakeAdapter();
    served.clear();
    reached = 0;
    final dio = Dio(BaseOptions(baseUrl: 'http://gate.test', responseType: ResponseType.json))..httpClientAdapter = adapter;
    dio.interceptors.add(OfflineCacheInterceptor(
      cache: cache,
      onServedFromCache: served.add,
      onReachedServer: () => reached++,
    ));
    api = ApiClient(dio);
  });

  test('a guard list is answered from the last good response when the network drops', () async {
    final live = await api.getJson(ApiEndpoints.visitors, query: {'scope': 'INSIDE', 'page': 0});
    expect(reached, 1);

    adapter.offline = true;
    final saved = await api.getJson(ApiEndpoints.visitors, query: {'page': 0, 'scope': 'INSIDE'});
    expect(saved, live);
    expect(served, hasLength(1));
  });

  test('without a saved copy the friendly offline error still reaches the screen', () async {
    adapter.offline = true;
    await expectLater(api.getJson(ApiEndpoints.visitors), throwsA(isA<NetworkException>()));
    expect(served, isEmpty);
  });

  test('server errors are never hidden behind saved data', () async {
    await api.getJson(ApiEndpoints.deliveries);
    adapter
      ..status = 500
      ..body = const {'message': 'Database down'};
    await expectLater(api.getJson(ApiEndpoints.deliveries), throwsA(isA<ServerException>()));
    expect(served, isEmpty);
  });

  test('detail pages, later pages and writes are not cached', () async {
    await api.getJson(ApiEndpoints.visitor('v1'));
    await api.getJson(ApiEndpoints.visitors, query: {'page': 1});
    await api.postJson(ApiEndpoints.visitors, body: const {'name': 'x'});
    adapter.offline = true;
    await expectLater(api.getJson(ApiEndpoints.visitor('v1')), throwsA(isA<NetworkException>()));
    await expectLater(api.getJson(ApiEndpoints.visitors, query: {'page': 1}), throwsA(isA<NetworkException>()));
  });

  test('saved data belongs to one user and society and is wiped on clear', () async {
    await api.getJson(ApiEndpoints.gatePasses);
    cache.scope = 'usr_other@soc_1';
    adapter.offline = true;
    await expectLater(api.getJson(ApiEndpoints.gatePasses), throwsA(isA<NetworkException>()));

    cache.scope = 'usr_grd@soc_1';
    await api.getJson(ApiEndpoints.gatePasses);
    await cache.clear();
    await expectLater(api.getJson(ApiEndpoints.gatePasses), throwsA(isA<NetworkException>()));

    cache.scope = null;
    adapter.offline = false;
    await api.getJson(ApiEndpoints.gatePasses);
    adapter.offline = true;
    await expectLater(api.getJson(ApiEndpoints.gatePasses), throwsA(isA<NetworkException>()), reason: 'signed out: nothing saved');
  });

  test('keeps only the newest entries', () async {
    for (final path in [ApiEndpoints.visitors, ApiEndpoints.deliveries, ApiEndpoints.kidPasses, ApiEndpoints.gatePasses]) {
      await api.getJson(path);
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    adapter.offline = true;
    await expectLater(api.getJson(ApiEndpoints.visitors), throwsA(isA<NetworkException>()), reason: 'oldest dropped');
    await expectLater(api.getJson(ApiEndpoints.gatePasses), completes);
  });
}
