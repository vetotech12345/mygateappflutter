import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/storage/storage_providers.dart';
import '../shared/services/push/firebase_push_notification_service.dart';
import '../shared/services/push/push_providers.dart';
import 'app.dart';

/// Loads configuration and platform services, then starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };

  final config = AppConfig.fromEnvironment();
  final prefs = await SharedPreferences.getInstance();
  final firebaseReady = config.enablePushNotifications && !config.useMockData && await initializeFirebasePush();

  runApp(
    ProviderScope(
      // Failed requests surface an error with a retry button instead of
      // retrying silently in the background.
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseReadyProvider.overrideWithValue(firebaseReady),
      ],
      child: const SocietyApp(),
    ),
  );
}
