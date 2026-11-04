import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppEnvironment { dev, staging, prod }

/// Runtime configuration resolved from `--dart-define` values.
///
/// ```
/// flutter run --dart-define=APP_ENV=dev --dart-define=USE_MOCK=true
/// flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=http://10.0.2.2:8080
/// flutter build apk --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.example.com
/// ```
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.useMockData,
    required this.enablePushNotifications,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 20),
    this.mockLatency = const Duration(milliseconds: 450),
    this.mockAutoResponseDelay = const Duration(seconds: 8),
    this.approvalPollInterval = const Duration(seconds: 5),
    this.splashMinDuration = const Duration(milliseconds: 1100),
  });

  factory AppConfig.fromEnvironment() {
    const envName = String.fromEnvironment('APP_ENV');
    const mockFlag = bool.fromEnvironment('USE_MOCK', defaultValue: true);
    const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8080');
    const pushFlag = bool.fromEnvironment('ENABLE_PUSH');
    final environment = parseEnvironment(envName, isReleaseBuild: kReleaseMode);
    return AppConfig(
      environment: environment,
      apiBaseUrl: baseUrl,
      useMockData: resolveUseMock(requested: mockFlag, environment: environment),
      enablePushNotifications: pushFlag,
    );
  }

  /// Unknown values fall back to `prod` so a typo can never enable mock mode.
  /// Release builds without an explicit `APP_ENV` are treated as production.
  static AppEnvironment parseEnvironment(String name, {required bool isReleaseBuild}) {
    if (name.isEmpty) return isReleaseBuild ? AppEnvironment.prod : AppEnvironment.dev;
    for (final env in AppEnvironment.values) {
      if (env.name == name.toLowerCase()) return env;
    }
    return AppEnvironment.prod;
  }

  /// Mock data is a development aid only and is always disabled in production.
  static bool resolveUseMock({required bool requested, required AppEnvironment environment}) {
    return requested && environment != AppEnvironment.prod;
  }

  final AppEnvironment environment;
  final String apiBaseUrl;

  /// When true, every repository is backed by the in-memory mock backend.
  final bool useMockData;

  /// When true, Firebase is initialised. Requires google-services.json /
  /// GoogleService-Info.plist to be added to the platform projects.
  final bool enablePushNotifications;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Simulated network latency for mock repositories.
  final Duration mockLatency;

  /// Delay before the mock backend simulates a resident responding to a gate
  /// request for flats that are not demo accounts. `null` disables it.
  final Duration? mockAutoResponseDelay;

  /// How often pending approval screens re-fetch status from the backend.
  final Duration approvalPollInterval;

  final Duration splashMinDuration;

  bool get isProduction => environment == AppEnvironment.prod;

  AppConfig copyWith({
    AppEnvironment? environment,
    String? apiBaseUrl,
    bool? useMockData,
    bool? enablePushNotifications,
    Duration? mockLatency,
    Duration? mockAutoResponseDelay,
    bool clearMockAutoResponse = false,
    Duration? approvalPollInterval,
    Duration? splashMinDuration,
  }) {
    final env = environment ?? this.environment;
    return AppConfig(
      environment: env,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      useMockData: resolveUseMock(requested: useMockData ?? this.useMockData, environment: env),
      enablePushNotifications: enablePushNotifications ?? this.enablePushNotifications,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      mockLatency: mockLatency ?? this.mockLatency,
      mockAutoResponseDelay:
          clearMockAutoResponse ? null : (mockAutoResponseDelay ?? this.mockAutoResponseDelay),
      approvalPollInterval: approvalPollInterval ?? this.approvalPollInterval,
      splashMinDuration: splashMinDuration ?? this.splashMinDuration,
    );
  }
}

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());
