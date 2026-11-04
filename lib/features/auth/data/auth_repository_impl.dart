import 'dart:convert';

import '../../../core/storage/auth_tokens.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/utils/json_reader.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'app_user_dto.dart';
import 'auth_remote_data_source.dart';

/// Production authentication against the Spring Boot backend.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._storage);

  final AuthRemoteDataSource _remote;
  final TokenStorage _storage;

  @override
  Future<OtpChallenge> requestOtp(String mobile) async {
    final json = await _remote.requestOtp(mobile);
    return OtpChallenge(
      mobile: mobile,
      requestId: json.optString('requestId'),
      resendAfter: Duration(seconds: json.intOr('resendAfterSeconds', 30)),
      expiresIn: Duration(seconds: json.intOr('expiresInSeconds', 300)),
    );
  }

  @override
  Future<void> verifyOtp({required OtpChallenge challenge, required String otp}) async {
    final json = await _remote.verifyOtp(mobile: challenge.mobile, otp: otp, requestId: challenge.requestId);
    await _storage.saveTokens(AuthTokens.fromJson(json));
  }

  @override
  Future<bool> hasStoredSession() async => (await _storage.readTokens()) != null;

  @override
  Future<AppUser> fetchCurrentUser() async {
    final json = await _remote.currentUser();
    final user = AppUserDto.fromJson(json);
    await _storage.saveCachedUser(jsonEncode(AppUserDto.toJson(user)));
    return user;
  }

  @override
  Future<AppUser?> readCachedUser() => readCachedUserFrom(_storage);

  @override
  Future<void> logout() async {
    final tokens = await _storage.readTokens();
    if (tokens != null) {
      try {
        await _remote.logout(tokens.refreshToken);
      } catch (_) {
        // Logging out must always succeed locally.
      }
    }
    await _storage.clear();
  }

  @override
  Future<void> clearLocalSession() => _storage.clear();
}

Future<AppUser?> readCachedUserFrom(TokenStorage storage) async {
  final raw = await storage.readCachedUser();
  if (raw == null) return null;
  try {
    return AppUserDto.fromJson(asJsonObject(jsonDecode(raw)));
  } catch (_) {
    return null;
  }
}
