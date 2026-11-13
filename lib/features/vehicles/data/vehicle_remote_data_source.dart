import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Raw `/vehicles` calls (proposed; see docs/PARKING_API_REQUIREMENTS.md V1–V5).
class VehicleRemoteDataSource {
  VehicleRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.vehicles, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.vehicle(id));

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) => _api.postJson(ApiEndpoints.vehicles, body: body);

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> body) =>
      _api.patchJson(ApiEndpoints.vehicle(id), body: body);

  Future<Map<String, dynamic>> submit(String id) => _api.postJson(ApiEndpoints.submitVehicle(id), body: {});
}
