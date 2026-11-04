import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class DomesticHelpRemoteDataSource {
  DomesticHelpRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.domesticStaff, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.staffMember(id));

  Future<Map<String, dynamic>> attendance(Map<String, dynamic> query) =>
      _api.getJson(ApiEndpoints.domesticStaffAttendance, query: query);

  Future<Map<String, dynamic>> checkIn(String id) => _api.postJson(ApiEndpoints.staffCheckIn(id));

  Future<Map<String, dynamic>> checkOut(String id) => _api.postJson(ApiEndpoints.staffCheckOut(id));
}
