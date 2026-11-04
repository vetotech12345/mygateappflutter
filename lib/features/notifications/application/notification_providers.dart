import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../../shared/services/push/push_notification_service.dart';
import '../../../shared/services/push/push_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/mock_notification_repository.dart';
import '../data/notification_remote_data_source.dart';
import '../data/notification_repository_impl.dart';
import '../domain/app_notification.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return selectRepository<NotificationRepository>(
    ref,
    mock: MockNotificationRepository.new,
    real: () => NotificationRepositoryImpl(NotificationRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

class NotificationsNotifier extends PagedNotifier<AppNotification> {
  @override
  Future<PagedState<AppNotification>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<AppNotification>> fetchPage(int page, int pageSize) =>
      ref.read(notificationRepositoryProvider).getNotifications(page: page, size: pageSize);

  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    replaceWhere((n) => n.id == notification.id, notification.copyWith(isRead: true));
    await ref.read(notificationRepositoryProvider).markRead(notification.id);
    ref.invalidate(unreadNotificationCountProvider);
  }

  Future<void> markAllRead() async {
    await ref.read(notificationRepositoryProvider).markAllRead();
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(items: [for (final n in current.items) n.copyWith(isRead: true)]));
    }
    ref.invalidate(unreadNotificationCountProvider);
  }
}

final notificationsProvider =
    AsyncNotifierProvider.autoDispose<NotificationsNotifier, PagedState<AppNotification>>(NotificationsNotifier.new);

final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((ref) async {
  ref.watch(liveRefreshProvider);
  if (ref.watch(sessionKeyProvider) == null) return 0;
  return ref.watch(notificationRepositoryProvider).getUnreadCount();
});

class NotificationPreferencesNotifier extends AsyncNotifier<NotificationPreferences> {
  @override
  Future<NotificationPreferences> build() {
    ref.watch(sessionKeyProvider);
    return ref.read(notificationRepositoryProvider).getPreferences();
  }

  Future<void> toggle(NotificationType type, bool enabled) async {
    final current = state.value;
    if (current == null) return;
    final updated = current.toggle(type, enabled);
    state = AsyncData(updated);
    try {
      state = AsyncData(await ref.read(notificationRepositoryProvider).updatePreferences(updated));
    } catch (error) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

final notificationPreferencesProvider =
    AsyncNotifierProvider.autoDispose<NotificationPreferencesNotifier, NotificationPreferences>(
  NotificationPreferencesNotifier.new,
);

/// Registers / unregisters this device's push token with the backend.
class DeviceRegistration {
  DeviceRegistration(this._ref);

  final Ref _ref;
  String? _registeredToken;
  PushPermission _permission = PushPermission.notDetermined;

  PushPermission get permission => _permission;

  Future<PushPermission> register() async {
    final service = _ref.read(pushNotificationServiceProvider);
    if (!service.isSupported) return _permission = PushPermission.unsupported;
    _permission = await service.requestPermission();
    if (_permission != PushPermission.granted) return _permission;
    final token = await service.getToken();
    if (token == null) return _permission;
    try {
      await _ref.read(notificationRepositoryProvider).registerDevice(token: token, platform: service.platform);
      _registeredToken = token;
    } catch (error) {
      debugPrint('Device registration failed: $error');
    }
    return _permission;
  }

  Future<void> unregister() async {
    final token = _registeredToken;
    if (token == null) return;
    _registeredToken = null;
    try {
      await _ref.read(notificationRepositoryProvider).unregisterDevice(token);
    } catch (_) {
      // The backend also drops tokens of logged-out sessions.
    }
  }
}

final deviceRegistrationProvider = Provider<DeviceRegistration>(DeviceRegistration.new);
