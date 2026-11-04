import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class VisitorRemoteDataSource {
  VisitorRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.visitors, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.visitor(id));

  Future<Map<String, dynamic>> create(Map<String, dynamic> body, {String? photoPath}) {
    if (photoPath == null) return _api.postJson(ApiEndpoints.visitors, body: body);
    return _api.postMultipart(ApiEndpoints.visitors, data: body, files: {'photo': photoPath});
  }

  Future<Map<String, dynamic>> invite(Map<String, dynamic> body) => _api.postJson(ApiEndpoints.visitorInvites, body: body);

  Future<Map<String, dynamic>> approve(String id) => _api.postJson(ApiEndpoints.approveVisitor(id));

  Future<Map<String, dynamic>> reject(String id, String? reason) =>
      _api.postJson(ApiEndpoints.rejectVisitor(id), body: {'reason': reason});

  Future<Map<String, dynamic>> cancel(String id) => _api.postJson(ApiEndpoints.cancelVisitor(id));

  Future<Map<String, dynamic>> entry(String id) => _api.postJson(ApiEndpoints.visitorEntry(id));

  Future<Map<String, dynamic>> exit(String id) => _api.postJson(ApiEndpoints.visitorExit(id));

  Future<Map<String, dynamic>> verifyPass(String code) =>
      _api.postJson(ApiEndpoints.verifyVisitorPass, body: {'passCode': code});
}
