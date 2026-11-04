import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/storage/storage_providers.dart';
import '../domain/auth_repository.dart';
import 'auth_providers.dart';

@immutable
class LoginFlowState {
  const LoginFlowState({this.challenge, this.resendAvailableAt});

  final OtpChallenge? challenge;
  final DateTime? resendAvailableAt;
}

/// Holds the OTP challenge between the mobile entry and OTP screens.
class LoginFlowController extends Notifier<LoginFlowState> {
  @override
  LoginFlowState build() => const LoginFlowState();

  Future<OtpChallenge> requestOtp(String mobile) async {
    final challenge = await ref.read(authRepositoryProvider).requestOtp(mobile);
    state = LoginFlowState(challenge: challenge, resendAvailableAt: DateTime.now().add(challenge.resendAfter));
    await ref.read(appPreferencesProvider).setLastMobile(mobile);
    return challenge;
  }

  Future<void> verifyOtp(String otp) async {
    final challenge = state.challenge;
    if (challenge == null) {
      throw const ValidationException('Your code has expired. Request a new one.');
    }
    await ref.read(authRepositoryProvider).verifyOtp(challenge: challenge, otp: otp);
  }

  void reset() => state = const LoginFlowState();
}

final loginFlowProvider = NotifierProvider<LoginFlowController, LoginFlowState>(LoginFlowController.new);
