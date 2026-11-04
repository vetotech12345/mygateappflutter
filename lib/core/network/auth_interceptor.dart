import 'package:dio/dio.dart';

import '../storage/auth_tokens.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';

/// Request option flags understood by [AuthInterceptor].
abstract final class AuthFlags {
  /// Do not attach the bearer token and never try to refresh (auth endpoints).
  static const skipAuth = 'skipAuth';
  static const retried = 'authRetried';
}

enum _RefreshOutcome { refreshed, rejected, failed }

class _RefreshResult {
  const _RefreshResult(this.outcome, [this.tokens, this.error]);
  final _RefreshOutcome outcome;
  final AuthTokens? tokens;
  final DioException? error;
}

/// Attaches the access token and transparently refreshes it on `401`.
///
/// * Concurrent 401s share a single refresh call.
/// * A request that already failed after a refresh is not retried again.
/// * When the refresh token is rejected, credentials are cleared and
///   [onSessionExpired] is called so the app can return to login.
/// * Network failures during refresh do NOT log the user out.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._storage,
    required this._refreshClient,
    required this._onSessionExpired,
  });

  final TokenStorage _storage;
  final Dio _refreshClient;
  final void Function() _onSessionExpired;
  late Dio _client;
  Future<_RefreshResult>? _inFlightRefresh;

  /// The Dio instance this interceptor is attached to (used for retries).
  void attach(Dio client) => _client = client;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[AuthFlags.skipAuth] == true) return handler.next(options);
    final tokens = await _storage.readTokens();
    if (tokens != null) options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    if (!isUnauthorized || options.extra[AuthFlags.skipAuth] == true) {
      return handler.next(err);
    }
    if (options.extra[AuthFlags.retried] == true) {
      // A fresh token was rejected too: the session is no longer valid.
      await _expireSession();
      return handler.next(err);
    }

    final usedHeader = options.headers['Authorization'];
    final stored = await _storage.readTokens();
    if (stored == null) {
      await _expireSession();
      return handler.next(err);
    }

    AuthTokens tokens;
    if (usedHeader != 'Bearer ${stored.accessToken}') {
      // Another request refreshed the token while this one was in flight.
      tokens = stored;
    } else {
      final result = await (_inFlightRefresh ??= _refresh(stored).whenComplete(() => _inFlightRefresh = null));
      switch (result.outcome) {
        case _RefreshOutcome.refreshed:
          tokens = result.tokens!;
        case _RefreshOutcome.rejected:
          await _expireSession();
          return handler.next(err);
        case _RefreshOutcome.failed:
          return handler.next(result.error ?? err);
      }
    }

    try {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      options.extra[AuthFlags.retried] = true;
      final response = await _client.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<_RefreshResult> _refresh(AuthTokens current) async {
    try {
      final response = await _refreshClient.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {'refreshToken': current.refreshToken},
      );
      final data = response.data;
      if (data == null) return const _RefreshResult(_RefreshOutcome.rejected);
      final tokens = AuthTokens.fromJson(data);
      await _storage.saveTokens(tokens);
      return _RefreshResult(_RefreshOutcome.refreshed, tokens);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500) {
        return const _RefreshResult(_RefreshOutcome.rejected);
      }
      return _RefreshResult(_RefreshOutcome.failed, null, e);
    } catch (_) {
      return const _RefreshResult(_RefreshOutcome.rejected);
    }
  }

  Future<void> _expireSession() async {
    await _storage.clear();
    _onSessionExpired();
  }
}
