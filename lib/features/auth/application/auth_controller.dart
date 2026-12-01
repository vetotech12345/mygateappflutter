import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/session_events.dart';
import '../../../core/storage/storage_providers.dart';
import '../../notifications/application/notification_providers.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'auth_providers.dart';

sealed class AuthState {
  const AuthState();
}

/// Startup: stored credentials have not been checked yet.
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.message});

  /// Shown on the login screen (e.g. "Your session has expired").
  final String? message;
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AppUser user;
}

/// Owns the app-wide session. The role used for navigation always comes from
/// the backend's `/users/me` response, never from user input.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final subscription = ref.watch(sessionEventsProvider).stream.listen((event) {
      if (event == SessionEvent.expired && state is AuthAuthenticated) {
        unawaited(_endSession(const UnauthorizedException().message, callBackend: false));
      }
    });
    ref.onDispose(subscription.cancel);
    return const AuthUnknown();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// Restores a stored session at startup. The result is applied no earlier
  /// than [minimumDuration] so the splash screen does not flash.
  Future<void> restoreSession({Duration minimumDuration = Duration.zero}) async {
    final stopwatch = Stopwatch()..start();
    final result = await _resolveStoredSession();
    final remaining = minimumDuration - stopwatch.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
    if (ref.mounted) state = result;
  }

  Future<AuthState> _resolveStoredSession() async {
    try {
      if (!await _repository.hasStoredSession()) return const AuthUnauthenticated();
      final user = await _repository.fetchCurrentUser();
      ensureAllowed(user);
      return AuthAuthenticated(user);
    } on NetworkException {
      return _offlineState();
    } on RequestTimeoutException {
      return _offlineState();
    } on AppException catch (error) {
      await _repository.clearLocalSession();
      return AuthUnauthenticated(message: error.message);
    } catch (error, stack) {
      debugPrint('restoreSession failed: $error\n$stack');
      await _repository.clearLocalSession();
      return const AuthUnauthenticated();
    }
  }

  /// Offline start: reuse the last verified profile; the backend still
  /// authorises every request once the connection is back.
  Future<AuthState> _offlineState() async {
    final cached = await _repository.readCachedUser();
    if (cached != null && cached.isActive && cached.role != UserRole.unknown) {
      return AuthAuthenticated(cached);
    }
    return const AuthUnauthenticated(message: "You're offline. Connect to the internet to sign in.");
  }

  /// Called after OTP verification: loads the profile, validates it and opens
  /// the session. Throws [AppException] when the account cannot sign in.
  Future<AppUser> completeSignIn() async {
    try {
      final user = await _repository.fetchCurrentUser();
      ensureAllowed(user);
      state = AuthAuthenticated(user);
      return user;
    } on AppException catch (error) {
      if (error is! NetworkException && error is! RequestTimeoutException) {
        await _repository.clearLocalSession();
      }
      rethrow;
    }
  }

  /// Rejects inactive accounts and guards without a gate. Someone without an
  /// approved flat (a new number, or a request still waiting) is let in: the
  /// router keeps them on Add Home / My homes ([AppUser.needsHome]).
  @visibleForTesting
  static void ensureAllowed(AppUser user) {
    if (!user.isActive) {
      throw const ForbiddenException('This account is inactive. Please contact your society office.', 'USER_INACTIVE');
    }
    if (user.role == UserRole.guard && user.guard == null) {
      throw const ForbiddenException('No gate is assigned to your account yet. Please contact your supervisor.');
    }
  }

  /// Re-reads `/users/me`, e.g. after an Add Home request was approved, so the
  /// app opens the resident home without signing in again. Keeps the current
  /// session when the server cannot be reached.
  Future<void> refreshUser() async {
    if (state is! AuthAuthenticated) return;
    try {
      final user = await _repository.fetchCurrentUser();
      ensureAllowed(user);
      final current = state;
      if (ref.mounted && current is AuthAuthenticated && current.user.id == user.id) {
        state = AuthAuthenticated(user);
      }
    } on AppException catch (error) {
      debugPrint('refreshUser failed: ${error.message}');
    }
  }

  /// Replaces the user after a profile update or duty change.
  void updateUser(AppUser user) {
    final current = state;
    if (current is AuthAuthenticated && current.user.id == user.id) {
      state = AuthAuthenticated(user);
    }
  }

  Future<void> logout() => _endSession(null, callBackend: true);

  Future<void> _endSession(String? message, {required bool callBackend}) async {
    try {
      if (callBackend) {
        await ref.read(deviceRegistrationProvider).unregister();
        await _repository.logout();
      } else {
        await _repository.clearLocalSession();
      }
      await ref.read(appPreferencesProvider).clearUserData();
    } finally {
      state = AuthUnauthenticated(message: message);
    }
  }
}
