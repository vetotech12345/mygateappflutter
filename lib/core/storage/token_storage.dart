import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import 'auth_tokens.dart';

/// Persists authentication credentials. Tokens never go to shared_preferences.
abstract interface class TokenStorage {
  Future<AuthTokens?> readTokens();
  Future<void> saveTokens(AuthTokens tokens);

  /// Last known user profile (JSON) so the app can open offline.
  Future<String?> readCachedUser();
  Future<void> saveCachedUser(String json);

  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  AuthTokens? _cache;
  bool _loaded = false;

  @override
  Future<AuthTokens?> readTokens() async {
    if (_loaded) return _cache;
    final access = await _storage.read(key: SecureKeys.accessToken);
    final refresh = await _storage.read(key: SecureKeys.refreshToken);
    final expiry = await _storage.read(key: SecureKeys.accessTokenExpiry);
    _cache = (access == null || refresh == null)
        ? null
        : AuthTokens(
            accessToken: access,
            refreshToken: refresh,
            accessTokenExpiresAt: expiry == null ? null : DateTime.tryParse(expiry),
          );
    _loaded = true;
    return _cache;
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    await _storage.write(key: SecureKeys.accessToken, value: tokens.accessToken);
    await _storage.write(key: SecureKeys.refreshToken, value: tokens.refreshToken);
    final expiry = tokens.accessTokenExpiresAt;
    if (expiry == null) {
      await _storage.delete(key: SecureKeys.accessTokenExpiry);
    } else {
      await _storage.write(key: SecureKeys.accessTokenExpiry, value: expiry.toIso8601String());
    }
    _cache = tokens;
    _loaded = true;
  }

  @override
  Future<String?> readCachedUser() => _storage.read(key: SecureKeys.cachedUser);

  @override
  Future<void> saveCachedUser(String json) => _storage.write(key: SecureKeys.cachedUser, value: json);

  @override
  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    await _storage.delete(key: SecureKeys.accessToken);
    await _storage.delete(key: SecureKeys.refreshToken);
    await _storage.delete(key: SecureKeys.accessTokenExpiry);
    await _storage.delete(key: SecureKeys.cachedUser);
  }
}

/// Used by tests.
class InMemoryTokenStorage implements TokenStorage {
  AuthTokens? tokens;
  String? cachedUser;

  @override
  Future<AuthTokens?> readTokens() async => tokens;

  @override
  Future<void> saveTokens(AuthTokens value) async => tokens = value;

  @override
  Future<String?> readCachedUser() async => cachedUser;

  @override
  Future<void> saveCachedUser(String json) async => cachedUser = json;

  @override
  Future<void> clear() async {
    tokens = null;
    cachedUser = null;
  }
}
