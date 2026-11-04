import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../auth/data/app_user_dto.dart';
import '../../auth/domain/app_user.dart';
import '../domain/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<AppUser> updateProfile({required String name, String? email}) async {
    final json = await _api.patchJson(ApiEndpoints.me, body: {'name': name, 'email': email});
    return AppUserDto.fromJson(json);
  }
}
