import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../mock/mock_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/app_user.dart';
import '../data/mock_profile_repository.dart';
import '../data/profile_repository_impl.dart';
import '../domain/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return selectRepository<ProfileRepository>(
    ref,
    mock: MockProfileRepository.new,
    real: () => ProfileRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

/// Saves profile changes and publishes the updated user to the session.
class ProfileController {
  ProfileController(this._ref);

  final Ref _ref;

  Future<AppUser> save({required String name, String? email}) async {
    final user = await _ref.read(profileRepositoryProvider).updateProfile(name: name, email: email);
    _ref.read(authControllerProvider.notifier).updateUser(user);
    return user;
  }
}

final profileControllerProvider = Provider<ProfileController>(ProfileController.new);
