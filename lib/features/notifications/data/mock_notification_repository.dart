import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../domain/app_notification.dart';

/// DEVELOPMENT ONLY.
class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository(this._backend);

  final MockBackend _backend;

  List<AppNotification> get _mine => _backend.notificationsFor(_backend.requireUser().id);

  @override
  Future<Paginated<AppNotification>> getNotifications({int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final items = [..._mine]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Paginated.slice(items, page: page, pageSize: size);
  }

  @override
  Future<int> getUnreadCount() async => _mine.where((n) => !n.isRead).length;

  @override
  Future<void> markRead(String id) async {
    final list = _mine;
    final index = list.indexWhere((n) => n.id == id);
    if (index != -1) list[index] = list[index].copyWith(isRead: true);
  }

  @override
  Future<void> markAllRead() async {
    await _backend.simulateLatency();
    final list = _mine;
    for (var i = 0; i < list.length; i++) {
      list[i] = list[i].copyWith(isRead: true);
    }
  }

  @override
  Future<void> registerDevice({required String token, required String platform}) async {
    _backend.devices.putIfAbsent(_backend.requireUser().id, () => {}).add('$platform:$token');
  }

  @override
  Future<void> unregisterDevice(String token) async {
    final userId = _backend.sessionUserId;
    if (userId == null) return;
    _backend.devices[userId]?.removeWhere((entry) => entry.endsWith(':$token'));
  }

  @override
  Future<NotificationPreferences> getPreferences() async {
    await _backend.simulateLatency();
    return _backend.preferencesFor(_backend.requireUser().id);
  }

  @override
  Future<NotificationPreferences> updatePreferences(NotificationPreferences preferences) async {
    await _backend.simulateLatency();
    _backend.preferences[_backend.requireUser().id] = preferences;
    return preferences;
  }
}
