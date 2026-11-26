import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../domain/gate_pass.dart';
import 'gate_pass_dto.dart';

/// A pass is used once, so repeated gate actions are rejected by the backend
/// (409) rather than recorded twice.
class GatePassRepositoryImpl implements GatePassRepository {
  GatePassRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<GatePass>> getPasses({required GatePassScope scope, int page = 0, int size = 20}) async {
    final json = await _api.getJson(ApiEndpoints.gatePasses, query: {'scope': enumToWire(scope), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, GatePassDto.fromJson);
  }

  @override
  Future<GatePass> getPass(String id) async => GatePassDto.fromJson(await _api.getJson(ApiEndpoints.gatePass(id)));

  @override
  Future<GatePass> findByCode(String code) async =>
      GatePassDto.fromJson(await _api.getJson(ApiEndpoints.verifyGatePass, query: {'code': code.trim()}));

  @override
  Future<GatePass> create(NewGatePass pass) async =>
      GatePassDto.fromJson(await _api.postJson(ApiEndpoints.gatePasses, body: GatePassDto.toJson(pass)));

  @override
  Future<GatePass> cancel(String id) async => GatePassDto.fromJson(await _api.postJson(ApiEndpoints.cancelGatePass(id)));

  @override
  Future<GatePass> allowExit(String id) async => GatePassDto.fromJson(await _api.postJson(ApiEndpoints.gatePassExit(id)));

  @override
  Future<GatePass> reject(String id, {required String reason}) async =>
      GatePassDto.fromJson(await _api.postJson(ApiEndpoints.rejectGatePass(id), body: {'reason': reason}));
}
