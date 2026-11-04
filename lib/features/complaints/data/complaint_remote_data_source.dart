import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class ComplaintRemoteDataSource {
  ComplaintRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.complaints, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.complaint(id));

  /// Sent as multipart (`data` + `image`) when an image is attached.
  Future<Map<String, dynamic>> create(Map<String, dynamic> body, {String? imagePath}) {
    if (imagePath == null) return _api.postJson(ApiEndpoints.complaints, body: body);
    return _api.postMultipart(ApiEndpoints.complaints, data: body, files: {'image': imagePath});
  }
}
