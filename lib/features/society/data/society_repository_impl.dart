import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/society.dart';
import 'society_dto.dart';

class SocietyRemoteDataSource {
  SocietyRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> mySociety() => _api.getJson(ApiEndpoints.mySociety);

  Future<Map<String, dynamic>> flat(String id) => _api.getJson(ApiEndpoints.flat(id));
}

/// Real backend implementation.
///
/// * Flat details use the existing `GET /flats/{id}` (residents may read
///   their own flat).
/// * Switching society uses the existing `X-Society-Id` header (set by the
///   caller before [loadUserInSociety]) and re-reads `GET /users/me`.
/// * The society profile (`GET /societies/my`) is not implemented by the
///   backend yet, so it is only requested when [profileApiEnabled] is true.
class SocietyRepositoryImpl implements SocietyRepository {
  SocietyRepositoryImpl(this._remote, this._auth, {required this.profileApiEnabled});

  final SocietyRemoteDataSource _remote;
  final AuthRepository _auth;
  final bool profileApiEnabled;

  @override
  Future<SocietyProfile> getMySociety() async {
    if (!profileApiEnabled) {
      throw const FeatureUnavailableException(
        "Your society's address and contact details aren't published in the app yet.",
      );
    }
    return SocietyDto.profile(await _remote.mySociety());
  }

  @override
  Future<FlatDetails> getFlatDetails(String flatId) async => SocietyDto.flat(await _remote.flat(flatId));

  @override
  Future<AppUser> loadUserInSociety(String societyId) => _auth.fetchCurrentUser();
}
