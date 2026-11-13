import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';

enum NotificationType {
  visitorApprovalRequest,
  visitorApproved,
  visitorRejected,
  visitorCheckedIn,
  deliveryArrival,
  domesticHelpArrival,
  complaintUpdate,
  announcement,

  /// Vehicle registration, parking request, permit, overstay or payment
  /// update (`PARKING_UPDATE`).
  parkingUpdate,
  general,
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.referenceId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  /// Id of the visitor / delivery / complaint / notice this refers to.
  final String? referenceId;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        referenceId: referenceId,
      );
}

/// Per-type opt-in settings. Visitor approval requests cannot be disabled
/// because gate entry depends on them.
@immutable
class NotificationPreferences {
  const NotificationPreferences(this.enabled);

  factory NotificationPreferences.defaults() =>
      NotificationPreferences({for (final type in NotificationType.values) type: true});

  final Map<NotificationType, bool> enabled;

  static const mandatory = {NotificationType.visitorApprovalRequest};

  bool isEnabled(NotificationType type) => mandatory.contains(type) || (enabled[type] ?? true);

  NotificationPreferences toggle(NotificationType type, bool value) {
    if (mandatory.contains(type)) return this;
    return NotificationPreferences({...enabled, type: value});
  }
}

abstract interface class NotificationRepository {
  Future<Paginated<AppNotification>> getNotifications({int page = 0, int size = 20});
  Future<int> getUnreadCount();
  Future<void> markRead(String id);
  Future<void> markAllRead();

  /// Registers this device's FCM token with the backend.
  Future<void> registerDevice({required String token, required String platform});
  Future<void> unregisterDevice(String token);

  Future<NotificationPreferences> getPreferences();
  Future<NotificationPreferences> updatePreferences(NotificationPreferences preferences);
}
