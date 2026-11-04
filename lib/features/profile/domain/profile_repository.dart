import '../../auth/domain/app_user.dart';

abstract interface class ProfileRepository {
  /// `PATCH /users/me`. Society, flat and role are read-only for the user.
  Future<AppUser> updateProfile({required String name, String? email});
}
