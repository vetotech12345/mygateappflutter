import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppEnvironment { dev, staging, prod }

/// Runtime configuration resolved from `--dart-define` values.
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # live backend (default)
/// flutter run --dart-define=USE_MOCK=true                         # in-memory mock data, no backend
/// flutter run --dart-define=AMENITY_API=false --dart-define=BILLING_API=false  # server older than backend V11
/// flutter build apk --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.example.com
/// ```
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.useMockData,
    required this.enablePushNotifications,
    this.parkingApiEnabled = false,
    this.amenityApiEnabled = false,
    this.billingApiEnabled = false,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 20),
    this.mockLatency = const Duration(milliseconds: 450),
    this.mockAutoResponseDelay = const Duration(seconds: 8),
    this.approvalPollInterval = const Duration(seconds: 5),
    this.splashMinDuration = const Duration(milliseconds: 1100),
  });

  factory AppConfig.fromEnvironment() {
    const envName = String.fromEnvironment('APP_ENV');
    const mockFlag = bool.fromEnvironment('USE_MOCK');
    const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8080');
    const pushFlag = bool.fromEnvironment('ENABLE_PUSH');
    const parkingFlag = bool.fromEnvironment('PARKING_API', defaultValue: true);
    // On by default since the backend ships them (migration V11); false hides
    // the entry points for a server that does not have them yet.
    const amenityFlag = bool.fromEnvironment('AMENITY_API', defaultValue: true);
    const billingFlag = bool.fromEnvironment('BILLING_API', defaultValue: true);
    final environment = parseEnvironment(envName, isReleaseBuild: kReleaseMode);
    return AppConfig(
      environment: environment,
      apiBaseUrl: baseUrl,
      useMockData: resolveUseMock(requested: mockFlag, environment: environment),
      enablePushNotifications: pushFlag,
      parkingApiEnabled: parkingFlag,
      amenityApiEnabled: amenityFlag,
      billingApiEnabled: billingFlag,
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

  /// When true, the real backend implements the society profile, vehicle and
  /// parking endpoints in docs/PARKING_API_REQUIREMENTS.md
  /// (`--dart-define=PARKING_API=true`). Ignored in mock mode, where those
  /// features are always simulated.
  final bool parkingApiEnabled;

  /// Parking screens are usable: simulated in mock mode, or the server
  /// implements the parking APIs.
  bool get parkingAvailable => useMockData || parkingApiEnabled;

  /// The server implements amenity booking (docs/AMENITY_BILLING_API.md;
  /// on unless `--dart-define=AMENITY_API=false`). Ignored in mock mode.
  final bool amenityApiEnabled;

  /// The server implements maintenance bills (on unless
  /// `--dart-define=BILLING_API=false`). Ignored in mock mode.
  final bool billingApiEnabled;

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
    bool? parkingApiEnabled,
    bool? amenityApiEnabled,
    bool? billingApiEnabled,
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
      parkingApiEnabled: parkingApiEnabled ?? this.parkingApiEnabled,
      amenityApiEnabled: amenityApiEnabled ?? this.amenityApiEnabled,
      billingApiEnabled: billingApiEnabled ?? this.billingApiEnabled,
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
