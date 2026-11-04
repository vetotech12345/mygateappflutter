import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import 'mock_backend.dart';

/// DEVELOPMENT ONLY. Throws when mock mode is disabled, so production builds
/// can never reach mock data or mock authentication.
final mockBackendProvider = Provider<MockBackend>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.useMockData) {
    throw StateError('The mock backend is not available in this build configuration.');
  }
  final backend = MockBackend(latency: config.mockLatency, autoResponseDelay: config.mockAutoResponseDelay);
  ref.onDispose(backend.dispose);
  return backend;
});

/// Selects the mock or the real implementation of a repository.
T selectRepository<T>(Ref ref, {required T Function(MockBackend backend) mock, required T Function() real}) {
  final config = ref.watch(appConfigProvider);
  return config.useMockData ? mock(ref.watch(mockBackendProvider)) : real();
}
