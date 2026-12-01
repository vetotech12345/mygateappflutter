import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/storage_providers.dart';
import '../utils/json_reader.dart';
import 'auth_interceptor.dart';
import 'dio_error_mapper.dart';
import 'network_status.dart';
import 'offline_cache.dart';
import 'session_events.dart';
import 'society_context.dart';

/// Thin wrapper over Dio. Every method throws [AppException] on failure, so
/// repositories and UI never see transport-level errors.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(String path, {Map<String, dynamic>? query}) async {
    final data = await _send(() => _dio.get<dynamic>(path, queryParameters: _clean(query)));
    return asJsonObject(data);
  }

  Future<List<Map<String, dynamic>>> getList(String path, {Map<String, dynamic>? query}) async {
    final data = await _send(() => _dio.get<dynamic>(path, queryParameters: _clean(query)));
    if (data is List) return data.map(asJsonObject).toList();
    if (data is Map && data['content'] is List) {
      return (data['content'] as List).map(asJsonObject).toList();
    }
    throw const ServerException('Unexpected response from server.');
  }

  /// [headers] carries per-request headers such as `Idempotency-Key`.
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    bool skipAuth = false,
    Map<String, String>? headers,
  }) async {
    final data = await _send(() => _dio.post<dynamic>(path, data: body, options: _options(skipAuth, headers)));
    return data == null ? const {} : asJsonObject(data);
  }

  Future<Map<String, dynamic>> putJson(String path, {Object? body}) async {
    final data = await _send(() => _dio.put<dynamic>(path, data: body));
    return data == null ? const {} : asJsonObject(data);
  }

  Future<Map<String, dynamic>> patchJson(String path, {Object? body}) async {
    final data = await _send(() => _dio.patch<dynamic>(path, data: body));
    return data == null ? const {} : asJsonObject(data);
  }

  Future<void> delete(String path) async {
    await _send(() => _dio.delete<dynamic>(path));
  }

  /// Multipart request with a JSON `data` part plus file parts, matching a
  /// Spring `@RequestPart("data")` / `@RequestPart("photo")` controller.
  ///
  /// [fileList] adds several in-memory files under one part name (a Spring
  /// `List<MultipartFile>` part), e.g. `('documents', [(name: 'deed.pdf', bytes: …)])`.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, dynamic> data,
    Map<String, String> files = const {},
    (String, List<({String name, List<int> bytes})>)? fileList,
  }) async {
    final form = FormData();
    form.files.add(MapEntry(
      'data',
      MultipartFile.fromString(jsonEncode(data), contentType: DioMediaType('application', 'json')),
    ));
    for (final entry in files.entries) {
      form.files.add(MapEntry(entry.key, await MultipartFile.fromFile(entry.value)));
    }
    if (fileList != null) {
      for (final file in fileList.$2) {
        form.files.add(MapEntry(fileList.$1, MultipartFile.fromBytes(file.bytes, filename: file.name)));
      }
    }
    final result = await _send(() => _dio.post<dynamic>(path, data: form));
    return result == null ? const {} : asJsonObject(result);
  }

  Options? _options(bool skipAuth, [Map<String, String>? headers]) {
    if (!skipAuth && (headers == null || headers.isEmpty)) return null;
    return Options(extra: skipAuth ? {AuthFlags.skipAuth: true} : null, headers: headers);
  }

  Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    return Map.of(query)..removeWhere((_, value) => value == null || (value is String && value.isEmpty));
  }

  Future<Object?> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      final data = response.data;
      // 204 No Content (mark-read, logout, ...) arrives as an empty string with
      // ResponseType.json; treat it as "no body" rather than malformed JSON.
      if (response.statusCode == 204 || (data is String && data.trim().isEmpty)) return null;
      return data;
    } on DioException catch (e) {
      throw mapDioException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw const UnknownException();
    }
  }
}

BaseOptions _baseOptions(AppConfig config) => BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json'},
    );

final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final storage = ref.watch(tokenStorageProvider);
  final sessionEvents = ref.watch(sessionEventsProvider);

  final dio = Dio(_baseOptions(config));
  final refreshClient = Dio(_baseOptions(config));
  final authInterceptor = AuthInterceptor(
    storage: storage,
    refreshClient: refreshClient,
    onSessionExpired: () => sessionEvents.emit(SessionEvent.expired),
  )..attach(dio);

  dio.interceptors.add(authInterceptor);
  // Read lazily so choosing another society never rebuilds the client.
  dio.interceptors.add(SocietyContextInterceptor(() => ref.read(societyContextProvider)));
  // After the auth interceptor, so a 401 is refreshed first and only
  // "could not reach the server" falls back to saved data.
  dio.interceptors.add(OfflineCacheInterceptor(
    cache: ref.watch(offlineCacheProvider),
    onServedFromCache: (savedAt) => ref.read(networkStatusProvider.notifier).servedFromCache(savedAt),
    onReachedServer: () => ref.read(networkStatusProvider.notifier).reachedServer(),
  ));
  if (kDebugMode && !config.isProduction) {
    dio.interceptors.add(LogInterceptor(
      requestHeader: false,
      responseHeader: false,
      requestBody: true,
      responseBody: false,
      logPrint: (line) => debugPrint(line.toString()),
    ));
  }
  ref.onDispose(() {
    dio.close();
    refreshClient.close();
  });
  return dio;
});

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(dioProvider)));
