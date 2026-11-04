import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../mock/mock_providers.dart';
import '../../../mock/mock_push_notification_service.dart';
import 'firebase_push_notification_service.dart';
import 'push_notification_service.dart';

/// Overridden in `bootstrap()` with the result of Firebase initialisation.
final firebaseReadyProvider = Provider<bool>((ref) => false);

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockData) return MockPushNotificationService(ref.watch(mockBackendProvider));
  if (ref.watch(firebaseReadyProvider)) return FirebasePushNotificationService();
  return const DisabledPushNotificationService();
});
