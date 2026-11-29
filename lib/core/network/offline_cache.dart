import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/storage_providers.dart';
import 'api_endpoints.dart';

/// A response body saved by [OfflineCache], with when it was fetched.
@immutable
class CachedResponse {
  const CachedResponse(this.data, this.savedAt);

  final Object? data;
  final DateTime savedAt;
}

/// Last good response of the lists a guard needs at the gate, so the screens
/// still show something useful when the network drops.
///
/// Entries are scoped to the signed-in user and society ([scope]); nothing is
/// read or written while [scope] is null (signed out). [clear] runs on logout,
/// session expiry and account switch, so one person's data never shows for
/// another on a shared gate phone.
class OfflineCache {
  OfflineCache(this._prefs, {this.maxEntries = 40});

  static const _prefix = 'offline_cache.v1.';

  final SharedPreferences _prefs;
  final int maxEntries;

  /// `userId@societyId` of the current session, set by the auth layer.
  String? scope;

  /// List endpoints worth keeping. Exact paths only: detail pages are not
  /// cached, and only the first page of a list is.
  static final cacheablePaths = <String>{
    ApiEndpoints.guardDashboard,
    ApiEndpoints.guardActivity,
    ApiEndpoints.visitors,
    ApiEndpoints.deliveries,
    ApiEndpoints.domesticStaff,
    ApiEndpoints.domesticStaffAttendance,
    ApiEndpoints.gatePasses,
    ApiEndpoints.kidPasses,
    ApiEndpoints.emergencyAlerts,
    ApiEndpoints.notices,
    ApiEndpoints.lookups,
    ApiEndpoints.societyFlats,
    ApiEndpoints.guardParkingDashboard,
  };

  static bool isCacheable(RequestOptions options) {
    if (options.method.toUpperCase() != 'GET') return false;
    if (!cacheablePaths.contains(options.path)) return false;
    final page = options.queryParameters['page'];
    return page == null || page.toString() == '0';
  }

  String? _key(RequestOptions options) {
    final scope = this.scope;
    if (scope == null) return null;
    final query = options.queryParameters.entries.map((e) => '${e.key}=${e.value}').toList()..sort();
    return '$_prefix$scope|${options.path}?${query.join('&')}';
  }

  CachedResponse? read(RequestOptions options) {
    final key = _key(options);
    final raw = key == null ? null : _prefs.getString(key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CachedResponse(json['data'], DateTime.parse(json['savedAt'] as String));
    } catch (_) {
      // Unreadable entry (format change, partial write): drop it.
      _prefs.remove(key!);
      return null;
    }
  }

  Future<void> write(RequestOptions options, Object? data, {DateTime? now}) async {
    final key = _key(options);
    if (key == null || data == null) return;
    final savedAt = (now ?? DateTime.now()).toUtc();
    await _prefs.setString(key, jsonEncode({'savedAt': savedAt.toIso8601String(), 'data': data}));
    await _trim();
  }

  /// Keeps at most [maxEntries], dropping the oldest saves first.
  Future<void> _trim() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList();
    if (keys.length <= maxEntries) return;
    DateTime savedAt(String key) {
      try {
        return DateTime.parse((jsonDecode(_prefs.getString(key) ?? '') as Map)['savedAt'] as String);
      } catch (_) {
        return DateTime.fromMillisecondsSinceEpoch(0);
      }
    }

    keys.sort((a, b) => savedAt(a).compareTo(savedAt(b)));
    for (final key in keys.take(keys.length - maxEntries)) {
      await _prefs.remove(key);
    }
  }

  Future<void> clear() async {
    for (final key in _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await _prefs.remove(key);
    }
  }
}

final offlineCacheProvider = Provider<OfflineCache>((ref) => OfflineCache(ref.watch(sharedPreferencesProvider)));

/// Saves good responses of [OfflineCache.cacheablePaths] and answers from
/// them when the network fails. Errors the server returned (4xx/5xx) are
/// never hidden: only "could not reach the server" falls back to the cache.
class OfflineCacheInterceptor extends Interceptor {
  OfflineCacheInterceptor({
    required this.cache,
    required this.onServedFromCache,
    required this.onReachedServer,
  });

  /// `extra` flag on a response that came from the cache.
  static const fromCacheFlag = 'offlineCacheSavedAt';

  final OfflineCache cache;
  final void Function(DateTime savedAt) onServedFromCache;
  final void Function() onReachedServer;

  static bool isNetworkFailure(DioException error) => switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          true,
        DioExceptionType.unknown => error.response == null,
        _ => false,
      };

  @override
  Future<void> onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) async {
    onReachedServer();
    final options = response.requestOptions;
    if (response.statusCode == 200 && OfflineCache.isCacheable(options)) {
      try {
        await cache.write(options, response.data);
      } catch (error) {
        debugPrint('Offline cache write failed: $error');
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) onReachedServer();
    if (!isNetworkFailure(err) || !OfflineCache.isCacheable(err.requestOptions)) return handler.next(err);
    final cached = cache.read(err.requestOptions);
    if (cached == null) return handler.next(err);
    onServedFromCache(cached.savedAt.toLocal());
    handler.resolve(Response<dynamic>(
      requestOptions: err.requestOptions,
      data: cached.data,
      statusCode: 200,
      extra: {fromCacheFlag: cached.savedAt.toIso8601String()},
    ));
  }
}
