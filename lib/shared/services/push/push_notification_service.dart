import 'package:flutter/foundation.dart';

import '../../../core/utils/json_reader.dart';
import '../../../features/notifications/domain/app_notification.dart';

enum PushPermission { granted, denied, notDetermined, unsupported }

/// Platform-neutral push payload.
///
/// Expected FCM data payload (set by the backend):
/// `{ "type": "VISITOR_APPROVAL_REQUEST", "referenceId": "vis_123", "referenceType": "VISITOR",
///    "notificationId": "ntf_9" }`
@immutable
class PushMessage {
  const PushMessage({
    required this.type,
    this.title,
    this.body,
    this.referenceId,
    this.referenceType,
    this.notificationId,
  });

  factory PushMessage.fromData({String? title, String? body, required Map<String, dynamic> data}) {
    return PushMessage(
      type: enumFromWire(NotificationType.values, data['type']?.toString(), NotificationType.general),
      title: title ?? data['title']?.toString(),
      body: body ?? data['body']?.toString(),
      referenceId: data['referenceId']?.toString(),
      referenceType: data['referenceType']?.toString(),
      notificationId: data['notificationId']?.toString(),
    );
  }

  factory PushMessage.fromNotification(AppNotification notification) => PushMessage(
        type: notification.type,
        title: notification.title,
        body: notification.body,
        referenceId: notification.referenceId,
        referenceType: notification.referenceType,
        notificationId: notification.id,
      );

  final NotificationType type;
  final String? title;
  final String? body;
  final String? referenceId;

  /// `RESIDENCE` when a flat request was approved or not.
  final String? referenceType;
  final String? notificationId;

  /// A flat request was decided: the user's access may have changed.
  bool get isResidenceUpdate => referenceType == 'RESIDENCE';
}

/// Abstraction over Firebase Cloud Messaging so the rest of the app (and the
/// tests) never touch Firebase directly.
abstract interface class PushNotificationService {
  /// False when push is not configured for this build.
  bool get isSupported;

  /// `ANDROID` or `IOS`, sent to the backend with the token.
  String get platform;

  Future<PushPermission> requestPermission();
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;

  /// Messages received while the app is in the foreground.
  Stream<PushMessage> get onForegroundMessage;

  /// User tapped a notification while the app was in the background.
  Stream<PushMessage> get onMessageOpenedApp;

  /// Notification that launched the app from a terminated state.
  Future<PushMessage?> getInitialMessage();
}

/// Used when Firebase is not configured (`ENABLE_PUSH=false`) or failed to
/// initialise. In-app notification lists keep working through the API.
class DisabledPushNotificationService implements PushNotificationService {
  const DisabledPushNotificationService();

  @override
  bool get isSupported => false;

  @override
  String get platform => defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

  @override
  Future<PushPermission> requestPermission() async => PushPermission.unsupported;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Stream<PushMessage> get onForegroundMessage => const Stream.empty();

  @override
  Stream<PushMessage> get onMessageOpenedApp => const Stream.empty();

  @override
  Future<PushMessage?> getInitialMessage() async => null;
}
