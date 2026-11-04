import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Raw HTTP calls for authentication.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiClient _api;

  /// Response: `{ "requestId": "...", "resendAfterSeconds": 30, "expiresInSeconds": 300 }`
  Future<Map<String, dynamic>> requestOtp(String mobile) => _api.postJson(
        ApiEndpoints.requestOtp,
        body: {'mobile': mobile, 'countryCode': AppConstants.countryCode},
        skipAuth: true,
      );

  /// Response: `{ "accessToken": "...", "refreshToken": "...", "expiresIn": 900, "user": {...} }`
  Future<Map<String, dynamic>> verifyOtp({required String mobile, required String otp, String? requestId}) =>
      _api.postJson(
        ApiEndpoints.verifyOtp,
        body: {'mobile': mobile, 'otp': otp, 'requestId': ?requestId},
        skipAuth: true,
      );

  Future<Map<String, dynamic>> currentUser() => _api.getJson(ApiEndpoints.me);

  Future<void> logout(String refreshToken) => _api.postJson(ApiEndpoints.logout, body: {'refreshToken': refreshToken});
}
