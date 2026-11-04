import 'package:flutter/foundation.dart';

import 'app_user.dart';

/// Result of requesting an OTP.
@immutable
class OtpChallenge {
  const OtpChallenge({
    required this.mobile,
    this.requestId,
    this.resendAfter = const Duration(seconds: 30),
    this.expiresIn = const Duration(minutes: 5),
  });

  final String mobile;

  /// Server-side id for this OTP attempt, if the backend issues one.
  final String? requestId;
  final Duration resendAfter;
  final Duration expiresIn;
}

abstract interface class AuthRepository {
  /// Sends an OTP to a registered mobile number.
  Future<OtpChallenge> requestOtp(String mobile);

  /// Verifies the OTP and securely stores the returned JWT pair.
  Future<void> verifyOtp({required OtpChallenge challenge, required String otp});

  /// True when credentials are stored on this device.
  Future<bool> hasStoredSession();

  /// Loads the authenticated user (`GET /users/me`) and caches it locally.
  Future<AppUser> fetchCurrentUser();

  /// The last profile cached on this device, used when offline.
  Future<AppUser?> readCachedUser();

  /// Revokes the refresh token (best effort) and clears local credentials.
  Future<void> logout();

  /// Clears local credentials without calling the backend.
  Future<void> clearLocalSession();
}
