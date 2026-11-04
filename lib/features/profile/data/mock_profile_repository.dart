import '../../../mock/mock_backend.dart';
import '../../auth/domain/app_user.dart';
import '../domain/profile_repository.dart';

/// DEVELOPMENT ONLY.
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<AppUser> updateProfile({required String name, String? email}) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final trimmedEmail = email?.trim();
    final updated = user.copyWith(
      name: name.trim(),
      email: trimmedEmail,
      clearEmail: trimmedEmail == null || trimmedEmail.isEmpty,
      isProfileComplete: true,
    );
    _backend.updateAccount(updated);
    return updated;
  }
}
