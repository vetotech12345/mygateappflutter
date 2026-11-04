import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class DeliveryRemoteDataSource {
  DeliveryRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.deliveries, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.delivery(id));

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) => _api.postJson(ApiEndpoints.deliveries, body: body);

  Future<Map<String, dynamic>> approve(String id) => _api.postJson(ApiEndpoints.approveDelivery(id));

  Future<Map<String, dynamic>> reject(String id) => _api.postJson(ApiEndpoints.rejectDelivery(id));

  Future<Map<String, dynamic>> leaveAtGate(String id) => _api.postJson(ApiEndpoints.leaveDeliveryAtGate(id));

  Future<Map<String, dynamic>> entry(String id) => _api.postJson(ApiEndpoints.deliveryEntry(id));

  Future<Map<String, dynamic>> exit(String id) => _api.postJson(ApiEndpoints.deliveryExit(id));
}
