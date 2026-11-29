// Shared sign-in for the live contract tests in this folder. Not a test file
// itself (no `_test.dart` suffix), so `flutter test` does not run it.

import 'package:dio/dio.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_client.dart';
import 'package:society_app/core/network/auth_interceptor.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/features/auth/data/auth_remote_data_source.dart';
import 'package:society_app/features/auth/data/auth_repository_impl.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/auth/domain/auth_repository.dart';

const liveBaseUrl = String.fromEnvironment('LIVE_API_BASE_URL');
const liveOtp = String.fromEnvironment('LIVE_API_OTP', defaultValue: '123456');

/// Demo accounts seeded by the backend's dev profile.
const liveResidentMobile = '9876543210'; // Aarav Mehta, A-1204
const liveGuardMobile = '9876500001'; // Ramesh Yadav, Main Gate

/// Non-null (the skip reason) when no backend URL was given.
const String? liveSkipReason =
    liveBaseUrl == '' ? 'Set --dart-define=LIVE_API_BASE_URL to run against a backend' : null;

class LiveSession {
  LiveSession(this.api, this.user);

  final ApiClient api;
  final AppUser user;
}

/// Signs in through the real OTP flow with the app's own interceptor, so
/// tokens refresh exactly as on a phone.
Future<LiveSession> signInLive(String mobile) async {
  final storage = InMemoryTokenStorage();
  BaseOptions options() => BaseOptions(
        baseUrl: liveBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      );
  final dio = Dio(options());
  final interceptor = AuthInterceptor(storage: storage, refreshClient: Dio(options()), onSessionExpired: () {})
    ..attach(dio);
  dio.interceptors.add(interceptor);
  final api = ApiClient(dio);
  final auth = AuthRepositoryImpl(AuthRemoteDataSource(api), storage);
  OtpChallenge challenge;
  try {
    challenge = await auth.requestOtp(mobile);
  } on AppException catch (error) {
    // The OTP resend cooldown: wait it out once.
    final wait = int.tryParse(RegExp(r'wait (\d+) seconds').firstMatch(error.message)?.group(1) ?? '');
    if (wait == null) rethrow;
    await Future<void>.delayed(Duration(seconds: wait + 1));
    challenge = await auth.requestOtp(mobile);
  }
  await auth.verifyOtp(challenge: challenge, otp: liveOtp);
  return LiveSession(api, await auth.fetchCurrentUser());
}
