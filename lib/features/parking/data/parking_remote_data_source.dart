import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Raw HTTP calls for the proposed parking API (docs/PARKING_API_REQUIREMENTS.md).
class ParkingRemoteDataSource {
  ParkingRemoteDataSource(this._api);

  final ApiClient _api;

  static Map<String, String> _idempotent(String key) => {'Idempotency-Key': key};

  Future<Map<String, dynamic>> config() => _api.getJson(ApiEndpoints.parkingConfig);

  Future<List<Map<String, dynamic>>> rates(Map<String, dynamic> query) =>
      _api.getList(ApiEndpoints.parkingRates, query: query);

  Future<Map<String, dynamic>> quote(Map<String, dynamic> body) => _api.postJson(ApiEndpoints.parkingQuotes, body: body);

  Future<Map<String, dynamic>> availability(Map<String, dynamic> query) =>
      _api.getJson(ApiEndpoints.parkingAvailability, query: query);

  Future<Map<String, dynamic>> sessions(Map<String, dynamic> query) =>
      _api.getJson(ApiEndpoints.parkingSessions, query: query);

  Future<Map<String, dynamic>> session(String id) => _api.getJson(ApiEndpoints.parkingSession(id));

  Future<Map<String, dynamic>> payment(String id) => _api.getJson(ApiEndpoints.parkingPayment(id));

  Future<Map<String, dynamic>> payments(Map<String, dynamic> query) =>
      _api.getJson(ApiEndpoints.parkingPayments, query: query);

  Future<Map<String, dynamic>> summary() => _api.getJson(ApiEndpoints.parkingSummary);

  Future<List<Map<String, dynamic>>> myAllocations() => _api.getList(ApiEndpoints.myParkingAllocations);

  Future<List<Map<String, dynamic>>> myPermits() => _api.getList(ApiEndpoints.myParkingPermits);

  Future<Map<String, dynamic>> myRequests(Map<String, dynamic> query) =>
      _api.getJson(ApiEndpoints.myParkingRequests, query: query);

  Future<Map<String, dynamic>> createRequest(Map<String, dynamic> body) =>
      _api.postJson(ApiEndpoints.parkingRequests, body: body);

  Future<Map<String, dynamic>> cancelRequest(String id) => _api.postJson(ApiEndpoints.cancelParkingRequest(id), body: {});

  Future<Map<String, dynamic>> createVisitorRequest(Map<String, dynamic> body) =>
      _api.postJson(ApiEndpoints.visitorParkingRequests, body: body);

  Future<Map<String, dynamic>> guardDashboard() => _api.getJson(ApiEndpoints.guardParkingDashboard);

  Future<List<Map<String, dynamic>>> searchVehicles(Map<String, dynamic> query) =>
      _api.getList(ApiEndpoints.parkingVehicleSearch, query: query);

  Future<List<Map<String, dynamic>>> slots(String areaId) =>
      _api.getList(ApiEndpoints.parkingSlots, query: {'areaId': areaId});

  Future<Map<String, dynamic>> verify(String vehicleNumber) => _api.postJson(
        ApiEndpoints.parkingVerifications,
        body: {'vehicleNumber': vehicleNumber, 'purpose': 'ENTRY'},
      );

  Future<Map<String, dynamic>> recordEntry(Map<String, dynamic> body, String idempotencyKey) =>
      _api.postJson(ApiEndpoints.parkingSessions, body: body, headers: _idempotent(idempotencyKey));

  Future<Map<String, dynamic>> recordPayment(String sessionId, Map<String, dynamic> body, String idempotencyKey) =>
      _api.postJson(ApiEndpoints.parkingSessionPayments(sessionId), body: body, headers: _idempotent(idempotencyKey));

  Future<Map<String, dynamic>> close(String sessionId, String idempotencyKey) =>
      _api.postJson(ApiEndpoints.closeParkingSession(sessionId), body: {}, headers: _idempotent(idempotencyKey));
}
