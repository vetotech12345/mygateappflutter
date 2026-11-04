import 'package:flutter/foundation.dart';

import '../shared/services/push/push_notification_service.dart';
import 'mock_backend.dart';

/// DEVELOPMENT ONLY. Delivers mock-backend notifications as foreground pushes
/// so the in-app banner, badge and deep-link flows can be exercised without
/// Firebase.
class MockPushNotificationService implements PushNotificationService {
  MockPushNotificationService(this._backend);

  final MockBackend _backend;

  @override
  bool get isSupported => true;

  @override
  String get platform => defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

  @override
  Future<PushPermission> requestPermission() async => PushPermission.granted;

  @override
  Future<String?> getToken() async => 'mock-device-token';

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Stream<PushMessage> get onForegroundMessage => _backend.pushStream.map(PushMessage.fromNotification);

  @override
  Stream<PushMessage> get onMessageOpenedApp => const Stream.empty();

  @override
  Future<PushMessage?> getInitialMessage() async => null;
}
