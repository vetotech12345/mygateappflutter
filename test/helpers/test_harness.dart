import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:society_app/app/app.dart';
import 'package:society_app/core/config/app_config.dart';
import 'package:society_app/core/constants/app_constants.dart';
import 'package:society_app/core/storage/auth_tokens.dart';
import 'package:society_app/core/storage/storage_providers.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/mock/mock_backend.dart';
import 'package:society_app/mock/mock_providers.dart';

/// Mock mode with no artificial latency and no background timers.
const testConfig = AppConfig(
  environment: AppEnvironment.dev,
  apiBaseUrl: 'http://localhost:8080',
  useMockData: true,
  enablePushNotifications: false,
  mockLatency: Duration.zero,
  mockAutoResponseDelay: null,
  approvalPollInterval: Duration(minutes: 30),
  splashMinDuration: Duration.zero,
);

const residentId = 'usr_res_aarav';
const guardId = 'usr_grd_ramesh';
const newResidentId = 'usr_res_new';

/// Stored credentials equivalent to a previous mock sign-in.
InMemoryTokenStorage storageSignedInAs(String userId) => InMemoryTokenStorage()
  ..tokens = AuthTokens(accessToken: 'mock.$userId.1', refreshToken: 'mock-refresh.$userId.1');

Future<ProviderContainer> createTestContainer({
  TokenStorage? storage,
  bool onboardingSeen = true,
  List<Override> extraOverrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({if (onboardingSeen) PreferenceKeys.onboardingSeen: true});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      appConfigProvider.overrideWithValue(testConfig),
      sharedPreferencesProvider.overrideWithValue(prefs),
      tokenStorageProvider.overrideWithValue(storage ?? InMemoryTokenStorage()),
      ...extraOverrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Pumps the full app on a phone-sized screen.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  TokenStorage? storage,
  bool onboardingSeen = true,
  List<Override> extraOverrides = const [],
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final container = await createTestContainer(storage: storage, onboardingSeen: onboardingSeen, extraOverrides: extraOverrides);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SocietyApp()));
  await tester.pumpAndSettle();
  return container;
}

extension TestBackend on ProviderContainer {
  MockBackend get backend => read(mockBackendProvider);
}
