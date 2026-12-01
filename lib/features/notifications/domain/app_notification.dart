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

  /// A resident raised an emergency (`EMERGENCY_ALERT`). Sent to security
  /// and to the flat's other residents; opens the alert straight away.
  emergencyAlert,

  /// Security acknowledged, responded to or resolved an alert, or the
  /// resident cancelled it (`EMERGENCY_ALERT_UPDATE`).
  emergencyAlertUpdate,

  /// A child of the flat left or came back on a kid exit pass
  /// (`KID_EXIT_UPDATE`).
  kidExitUpdate,

  /// Security let the items of a gate pass out, or stopped them
  /// (`GATE_PASS_UPDATE`).
  gatePassUpdate,

  /// A resident started a society poll (`POLL`).
  poll,

  /// A society event was announced or cancelled (`EVENT`).
  event,

  /// The society office confirmed or rejected an amenity booking of the flat
  /// (`AMENITY_BOOKING`).
  amenityBooking,

  /// A maintenance bill was issued to the flat (`MAINTENANCE_BILL`).
  maintenanceBill,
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
    this.referenceType,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  /// Id of the visitor / delivery / complaint / notice this refers to.
  final String? referenceId;

  /// What [referenceId] is, as the backend sends it (`VISITOR`, `RESIDENCE`…).
  /// `RESIDENCE`: a flat request was approved or not (opens My homes).
  final String? referenceType;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        referenceId: referenceId,
        referenceType: referenceType,
      );
}

/// Per-type opt-in settings. Visitor approval requests and emergency alerts
/// cannot be disabled because gate entry and safety depend on them.
@immutable
class NotificationPreferences {
  const NotificationPreferences(this.enabled);

  factory NotificationPreferences.defaults() =>
      NotificationPreferences({for (final type in NotificationType.values) type: true});

  final Map<NotificationType, bool> enabled;

  static const mandatory = {
    NotificationType.visitorApprovalRequest,
    NotificationType.emergencyAlert,
    NotificationType.emergencyAlertUpdate,
  };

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
