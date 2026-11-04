import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class NotificationRemoteDataSource {
  NotificationRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> getNotifications({required int page, required int size}) =>
      _api.getJson(ApiEndpoints.notifications, query: {'page': page, 'size': size});

  /// `{ "count": 3 }`
  Future<Map<String, dynamic>> getUnreadCount() => _api.getJson(ApiEndpoints.notificationsUnreadCount);

  Future<void> markRead(String id) => _api.postJson(ApiEndpoints.markNotificationRead(id));

  Future<void> markAllRead() => _api.postJson(ApiEndpoints.notificationsReadAll);

  Future<void> registerDevice({required String token, required String platform}) =>
      _api.postJson(ApiEndpoints.devices, body: {'token': token, 'platform': platform});

  Future<void> unregisterDevice(String token) => _api.delete('${ApiEndpoints.devices}/$token');

  Future<Map<String, dynamic>> getPreferences() => _api.getJson(ApiEndpoints.myNotificationPreferences);

  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> body) =>
      _api.putJson(ApiEndpoints.myNotificationPreferences, body: body);
}
