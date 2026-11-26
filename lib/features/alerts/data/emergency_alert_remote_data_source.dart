import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/idempotency.dart';

class EmergencyAlertRemoteDataSource {
  EmergencyAlertRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.emergencyAlerts, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.emergencyAlert(id));

  /// The idempotency key stops a retried request from paging security twice.
  Future<Map<String, dynamic>> raise(Map<String, dynamic> body) => _api.postJson(
        ApiEndpoints.emergencyAlerts,
        body: body,
        headers: {'Idempotency-Key': newIdempotencyKey()},
      );

  Future<Map<String, dynamic>> cancel(String id, String? reason) =>
      _api.postJson(ApiEndpoints.cancelEmergencyAlert(id), body: {if (reason != null && reason.isNotEmpty) 'reason': reason});

  Future<Map<String, dynamic>> acknowledge(String id) => _api.postJson(ApiEndpoints.acknowledgeEmergencyAlert(id));

  Future<Map<String, dynamic>> respond(String id) => _api.postJson(ApiEndpoints.respondEmergencyAlert(id));

  Future<Map<String, dynamic>> resolve(String id, String? note) =>
      _api.postJson(ApiEndpoints.resolveEmergencyAlert(id), body: {if (note != null && note.isNotEmpty) 'note': note});
}
