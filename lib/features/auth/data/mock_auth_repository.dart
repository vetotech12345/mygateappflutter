import 'dart:convert';

import '../../../core/errors/app_exception.dart';
import '../../../core/storage/auth_tokens.dart';
import '../../../core/storage/token_storage.dart';
import '../../../mock/mock_backend.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'app_user_dto.dart';
import 'auth_repository_impl.dart';

/// DEVELOPMENT ONLY. Authenticates the demo accounts from the mock backend
/// with the fixed OTP [MockBackend.demoOtp]. Wired in only when
/// `AppConfig.useMockData` is true, which is impossible in production.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._backend, this._storage);

  static const _tokenPrefix = 'mock.';
  static const _maxAttempts = 5;

  final MockBackend _backend;
  final TokenStorage _storage;

  @override
  Future<OtpChallenge> requestOtp(String mobile) async {
    await _backend.simulateLatency();
    final account = _backend.accountByMobile(mobile);
    // A new number signs up: its account is created when the code is
    // verified, and it starts on Add Home (like the backend's self sign-up).
    if (account != null && !account.user.isActive) {
      throw const ForbiddenException(
        'This account is inactive. Please contact your society office to reactivate it.',
        'USER_INACTIVE',
      );
    }
    _backend.failedOtpAttempts[mobile] = 0;
    return OtpChallenge(mobile: mobile, requestId: 'mock-otp-$mobile');
  }

  @override
  Future<void> verifyOtp({required OtpChallenge challenge, required String otp}) async {
    await _backend.simulateLatency();
    final attempts = _backend.failedOtpAttempts[challenge.mobile] ?? 0;
    if (attempts >= _maxAttempts) {
      throw const ValidationException('Too many incorrect attempts. Request a new code.', {}, 'OTP_LOCKED');
    }
    if (otp != MockBackend.demoOtp) {
      final used = attempts + 1;
      _backend.failedOtpAttempts[challenge.mobile] = used;
      final left = _maxAttempts - used;
      throw ValidationException(
        left > 0 ? 'Incorrect code. $left ${left == 1 ? 'attempt' : 'attempts'} left.' : 'Too many incorrect attempts. Request a new code.',
        const {},
        'OTP_INVALID',
      );
    }
    final account = _backend.accountByMobile(challenge.mobile) ?? _signUp(challenge.mobile);
    final issuedAt = _backend.now.millisecondsSinceEpoch;
    await _storage.saveTokens(AuthTokens(
      accessToken: '$_tokenPrefix${account.user.id}.$issuedAt',
      refreshToken: 'mock-refresh.${account.user.id}.$issuedAt',
      accessTokenExpiresAt: _backend.now.add(const Duration(hours: 12)),
    ));
    _backend.sessionUserId = account.user.id;
  }

  /// New number: an account with no name and no role yet.
  MockAccount _signUp(String mobile) {
    final account = MockAccount(AppUser(
      id: _backend.nextId('usr_new'),
      name: '',
      mobile: mobile,
      role: UserRole.unknown,
      isProfileComplete: false,
    ));
    _backend.accounts.add(account);
    return account;
  }

  @override
  Future<bool> hasStoredSession() async {
    final tokens = await _storage.readTokens();
    return tokens != null && tokens.accessToken.startsWith(_tokenPrefix);
  }

  @override
  Future<AppUser> fetchCurrentUser() async {
    await _backend.simulateLatency();
    final tokens = await _storage.readTokens();
    if (tokens == null || !tokens.accessToken.startsWith(_tokenPrefix)) throw const UnauthorizedException();
    final userId = tokens.accessToken.substring(_tokenPrefix.length).split('.').first;
    final account = _backend.accountById(userId);
    if (account == null) throw const UnauthorizedException();
    _backend.sessionUserId = userId;
    final user = account.user;
    await _storage.saveCachedUser(jsonEncode(AppUserDto.toJson(user)));
    return user;
  }

  @override
  Future<AppUser?> readCachedUser() => readCachedUserFrom(_storage);

  @override
  Future<void> logout() async {
    _backend.sessionUserId = null;
    await _storage.clear();
  }

  @override
  Future<void> clearLocalSession() async {
    _backend.sessionUserId = null;
    await _storage.clear();
  }
}
