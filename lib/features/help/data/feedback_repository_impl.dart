import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/help_content.dart';

/// `{ "message": "...", "appVersion": "1.0.0", "platform": "ANDROID" }`
class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<void> send(String message) => _api.postJson(ApiEndpoints.feedback, body: {
        'message': message.trim(),
        'appVersion': AppConstants.appVersion,
        'platform': defaultTargetPlatform.name.toUpperCase(),
      });
}
