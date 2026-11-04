import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_notification_service.dart';

/// Background / terminated message handler. Must be a top-level function.
/// Notification payloads are shown by the OS; this only makes sure Firebase is
/// initialised for data-only messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Background push received: ${message.messageId}');
}

/// Initialises Firebase from the platform config files
/// (android/app/google-services.json, ios/Runner/GoogleService-Info.plist).
/// Returns false when they are missing so the app can run without push.
Future<bool> initializeFirebasePush() async {
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    return true;
  } catch (error) {
    debugPrint('Push notifications disabled: Firebase could not be initialised ($error).');
    return false;
  }
}

class FirebasePushNotificationService implements PushNotificationService {
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  bool get isSupported => true;

  @override
  String get platform => defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

  @override
  Future<PushPermission> requestPermission() async {
    final settings = await _messaging.requestPermission(alert: true, badge: true, sound: true);
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.granted,
      AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently => PushPermission.denied,
      AuthorizationStatus.notDetermined => PushPermission.notDetermined,
    };
  }

  /// firebase_messaging 17+ registers the device and reports its Firebase
  /// Installation ID through `onRegistered`; the backend uses it as the
  /// direct-send target.
  @override
  Future<String?> getToken() async {
    try {
      final registered = _messaging.onRegistered.first.timeout(const Duration(seconds: 20));
      await _messaging.register();
      return await registered;
    } catch (error) {
      debugPrint('Could not register for push notifications: $error');
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh => _messaging.onRegistered;

  @override
  Stream<PushMessage> get onForegroundMessage => FirebaseMessaging.onMessage.map(_map);

  @override
  Stream<PushMessage> get onMessageOpenedApp => FirebaseMessaging.onMessageOpenedApp.map(_map);

  @override
  Future<PushMessage?> getInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _map(message);
  }

  PushMessage _map(RemoteMessage message) => PushMessage.fromData(
        title: message.notification?.title,
        body: message.notification?.body,
        data: message.data,
      );
}
