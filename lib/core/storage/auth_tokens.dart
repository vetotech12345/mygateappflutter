import 'package:flutter/foundation.dart';

import '../utils/json_reader.dart';

/// JWT pair returned by the backend.
@immutable
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken, this.accessTokenExpiresAt});

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final expiresIn = json.optInt('expiresIn');
    return AuthTokens(
      accessToken: json.reqString('accessToken'),
      refreshToken: json.reqString('refreshToken'),
      accessTokenExpiresAt: expiresIn == null ? json.optDate('accessTokenExpiresAt') : DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  final String accessToken;
  final String refreshToken;
  final DateTime? accessTokenExpiresAt;
}
