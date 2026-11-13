import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/society_context.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/app_user.dart';
import '../data/mock_society_repository.dart';
import '../data/society_repository_impl.dart';
import '../domain/society.dart';

final societyRepositoryProvider = Provider<SocietyRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  return selectRepository<SocietyRepository>(
    ref,
    mock: (backend) => MockSocietyRepository(backend, auth),
    real: () => SocietyRepositoryImpl(
      SocietyRemoteDataSource(ref.watch(apiClientProvider)),
      auth,
      profileApiEnabled: ref.watch(appConfigProvider).parkingApiEnabled,
    ),
  );
});

final mySocietyProvider = FutureProvider.autoDispose<SocietyProfile>((ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(societyRepositoryProvider).getMySociety();
});

final flatDetailsProvider = FutureProvider.autoDispose.family<FlatDetails, String>((ref, flatId) {
  ref.watch(sessionKeyProvider);
  return ref.watch(societyRepositoryProvider).getFlatDetails(flatId);
});

/// Keeps the stored society selection consistent with `/users/me`: cleared on
/// logout, dropped when the user no longer has several societies, and
/// corrected when the backend resolved a different society (for example a
/// membership that was removed). Watched by the app root.
final societyContextSyncProvider = Provider<void>((ref) {
  ref.listen<AppUser?>(currentUserProvider, (previous, next) {
    final selected = ref.read(societyContextProvider);
    final context = ref.read(societyContextProvider.notifier);
    if (next == null) {
      if (previous != null && selected != null) unawaited(context.select(null));
      return;
    }
    if (selected == null) return;
    final stillMember = next.switchableMemberships.any((m) => m.societyId == selected);
    if (!next.hasMultipleSocieties || !stillMember) {
      unawaited(context.select(null));
      return;
    }
    final active = next.activeSocietyId;
    if (active != null && active != selected) unawaited(context.select(active));
  });
});

/// Switches the active society of a user with several memberships. The state
/// is the id being switched to, or `null` when idle.
class SocietySwitchController extends Notifier<String?> {
  @override
  String? build() => null;

  Future<AppUser> switchTo(String societyId) async {
    if (state != null) throw const ConflictException('Already switching society. Please wait.');
    final current = ref.read(currentUserProvider);
    if (current == null) throw const UnauthorizedException();
    if (current.currentSocietyId == societyId) return current;
    final membership = current.memberships.where((m) => m.societyId == societyId).firstOrNull;
    if (membership == null) {
      throw const ForbiddenException("You don't have access to this society.", 'SOCIETY_ACCESS_DENIED');
    }

    state = societyId;
    final context = ref.read(societyContextProvider.notifier);
    final previousSelection = ref.read(societyContextProvider);
    final previousSociety = current.currentSocietyId;
    final repository = ref.read(societyRepositoryProvider);
    try {
      await context.select(societyId);
      final user = await repository.loadUserInSociety(societyId);
      if (user.activeSocietyId != null && user.activeSocietyId != societyId) {
        throw const ForbiddenException(
          "This society isn't available for your account right now.",
          'SOCIETY_ACCESS_DENIED',
        );
      }
      _ensureUsable(user);
      ref.read(authControllerProvider.notifier).updateUser(user);
      ref.read(liveRefreshProvider.notifier).bump();
      return user;
    } catch (_) {
      await context.select(previousSelection);
      if (previousSociety != null) {
        try {
          // Re-read the profile in the previous society so the cached user
          // matches the session again.
          final restored = await repository.loadUserInSociety(previousSociety);
          ref.read(authControllerProvider.notifier).updateUser(restored);
        } catch (_) {
          // Keep the current in-memory profile; the next refresh fixes it.
        }
      }
      rethrow;
    } finally {
      if (ref.mounted) state = null;
    }
  }

  /// Same rules as sign-in: the new context must have a flat (resident) or a
  /// gate (guard) for the mobile app to work.
  static void _ensureUsable(AppUser user) {
    if (!user.isActive) throw const ForbiddenException('This account is inactive in that society.');
    if (user.role == UserRole.resident && user.resident == null) {
      throw const ForbiddenException('No flat is linked to your account in that society yet.');
    }
    if (user.role == UserRole.guard && user.guard == null) {
      throw const ForbiddenException('No gate is assigned to you in that society yet.');
    }
    if (user.role == UserRole.unknown) {
      throw const ForbiddenException("That society membership can't be used in the mobile app.");
    }
  }
}

final societySwitchControllerProvider = NotifierProvider<SocietySwitchController, String?>(SocietySwitchController.new);
