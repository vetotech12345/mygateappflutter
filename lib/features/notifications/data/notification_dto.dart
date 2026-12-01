import '../../../core/utils/json_reader.dart';
import '../domain/app_notification.dart';

/// `{ "id": "ntf_1", "type": "VISITOR_APPROVAL_REQUEST", "title": "...", "body": "...",
///    "createdAt": "2026-11-03T10:15:00Z", "read": false, "referenceId": "vis_1001" }`
abstract final class NotificationDto {
  static AppNotification fromJson(Map<String, dynamic> json) => AppNotification(
        id: json.reqString('id'),
        type: enumFromWire(NotificationType.values, json.optString('type'), NotificationType.general),
        title: json.reqString('title'),
        body: json.optString('body') ?? '',
        createdAt: json.reqDate('createdAt'),
        isRead: json.boolOr('read', false),
        referenceId: json.optString('referenceId'),
        referenceType: json.optString('referenceType'),
      );

  /// `{ "VISITOR_APPROVED": true, "DELIVERY_ARRIVAL": false, ... }`
  static NotificationPreferences preferencesFromJson(Map<String, dynamic> json) {
    final defaults = NotificationPreferences.defaults().enabled;
    return NotificationPreferences({
      for (final type in NotificationType.values) type: json[enumToWire(type)] is bool ? json[enumToWire(type)] as bool : defaults[type]!,
    });
  }

  static Map<String, dynamic> preferencesToJson(NotificationPreferences preferences) => {
        for (final entry in preferences.enabled.entries) enumToWire(entry.key): entry.value,
      };
}
