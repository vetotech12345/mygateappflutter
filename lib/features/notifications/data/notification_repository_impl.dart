import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../domain/app_notification.dart';
import 'notification_dto.dart';
import 'notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remote);

  final NotificationRemoteDataSource _remote;

  @override
  Future<Paginated<AppNotification>> getNotifications({int page = 0, int size = 20}) async {
    final json = await _remote.getNotifications(page: page, size: size);
    return Paginated.fromSpringPage(json, NotificationDto.fromJson);
  }

  @override
  Future<int> getUnreadCount() async => (await _remote.getUnreadCount()).intOr('count', 0);

  @override
  Future<void> markRead(String id) => _remote.markRead(id);

  @override
  Future<void> markAllRead() => _remote.markAllRead();

  @override
  Future<void> registerDevice({required String token, required String platform}) =>
      _remote.registerDevice(token: token, platform: platform);

  @override
  Future<void> unregisterDevice(String token) => _remote.unregisterDevice(token);

  @override
  Future<NotificationPreferences> getPreferences() async =>
      NotificationDto.preferencesFromJson(await _remote.getPreferences());

  @override
  Future<NotificationPreferences> updatePreferences(NotificationPreferences preferences) async {
    final json = await _remote.updatePreferences(NotificationDto.preferencesToJson(preferences));
    return json.isEmpty ? preferences : NotificationDto.preferencesFromJson(json);
  }
}
