import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/society.dart';

/// DEVELOPMENT ONLY. Applies the backend's society rules: members only see
/// their active society, residents only read their own flats, and switching
/// requires an active membership.
class MockSocietyRepository implements SocietyRepository {
  MockSocietyRepository(this._backend, this._auth);

  final MockBackend _backend;
  final AuthRepository _auth;

  @override
  Future<SocietyProfile> getMySociety() async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final profile = _backend.societyDirectory[user.currentSocietyId];
    if (profile == null) throw const NotFoundException('Society details are not available yet.');
    return profile;
  }

  @override
  Future<FlatDetails> getFlatDetails(String flatId) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final ownsFlat = user.resident?.flats.any((f) => f.id == flatId) ?? false;
    if (!ownsFlat) throw const ForbiddenException('You can only view details of your own flat.', 'ACCESS_DENIED');
    final details = _backend.flatDetails[flatId];
    if (details == null) throw const NotFoundException('This flat no longer exists.');
    return details;
  }

  @override
  Future<AppUser> loadUserInSociety(String societyId) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final membership = user.memberships.where((m) => m.societyId == societyId).firstOrNull;
    if (membership == null) {
      throw const ForbiddenException("You don't have access to this society.", 'SOCIETY_ACCESS_DENIED');
    }
    if (!membership.isActive) {
      throw ForbiddenException(
        'Your membership in ${membership.societyName} is still awaiting approval by its society office.',
        'MEMBERSHIP_PENDING',
      );
    }
    final current = user.currentSocietyId;
    if (current != societyId) {
      final profiles = _backend.userSocietyProfiles.putIfAbsent(user.id, () => {});
      if (current != null) profiles[current] = user;
      final target = profiles[societyId];
      if (target == null) {
        throw const ForbiddenException(
          'Your account is not linked to a flat or gate in this society yet.',
          'NO_ACTIVE_MEMBERSHIP',
        );
      }
      _backend.updateAccount(target.copyWith(
        name: user.name,
        email: user.email,
        isProfileComplete: user.isProfileComplete,
        memberships: user.memberships,
        activeSocietyId: societyId,
      ));
    }
    // Same path as the real app: re-read /users/me in the new context.
    return _auth.fetchCurrentUser();
  }
}
