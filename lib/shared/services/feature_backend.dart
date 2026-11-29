import '../../core/config/app_config.dart';

/// Where a feature that the server may not have yet gets its data.
enum FeatureBackend {
  /// In-memory mock backend (`USE_MOCK=true`).
  mock,

  /// The real server.
  live,

  /// Live build, but the server does not offer the feature: screens explain
  /// that instead of failing with 404s, and entry points are hidden.
  unavailable;

  static FeatureBackend resolve(AppConfig config, {required bool serverHasIt}) {
    if (config.useMockData) return FeatureBackend.mock;
    return serverHasIt ? FeatureBackend.live : FeatureBackend.unavailable;
  }
}
