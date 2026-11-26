import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../domain/kid_exit_pass.dart';
import 'kid_pass_dto.dart';

/// Repeated requests are safe without idempotency keys: the backend rejects
/// overlapping passes and exit / return on a pass in the wrong state (409).
class KidPassRepositoryImpl implements KidPassRepository {
  KidPassRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<KidExitPass>> getPasses({required KidPassScope scope, int page = 0, int size = 20}) async {
    final json = await _api.getJson(ApiEndpoints.kidPasses, query: {'scope': enumToWire(scope), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, KidPassDto.fromJson);
  }

  @override
  Future<KidExitPass> getPass(String id) async => KidPassDto.fromJson(await _api.getJson(ApiEndpoints.kidPass(id)));

  @override
  Future<KidExitPass> create(NewKidExitPass pass) async =>
      KidPassDto.fromJson(await _api.postJson(ApiEndpoints.kidPasses, body: KidPassDto.toJson(pass)));

  @override
  Future<KidExitPass> cancel(String id) async => KidPassDto.fromJson(await _api.postJson(ApiEndpoints.cancelKidPass(id)));

  @override
  Future<KidExitPass> markExit(String id) async => KidPassDto.fromJson(await _api.postJson(ApiEndpoints.kidPassExit(id)));

  @override
  Future<KidExitPass> markReturn(String id) async => KidPassDto.fromJson(await _api.postJson(ApiEndpoints.kidPassReturn(id)));
}
