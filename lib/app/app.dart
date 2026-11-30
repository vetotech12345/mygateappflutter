import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../core/widgets/network_status_banner.dart';
import '../features/auth/application/offline_cache_sync.dart';
import '../features/notifications/presentation/push_notification_handler.dart';
import '../features/society/application/society_providers.dart';
import '../l10n/l10n.dart';
import 'locale_controller.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_mode_controller.dart';

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class SocietyApp extends ConsumerWidget {
  const SocietyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(societyContextSyncProvider);
    ref.watch(offlineCacheSyncProvider);
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      builder: (context, child) {
        // Formatters, validators and status labels have no BuildContext:
        // point them at the resolved language before anything below builds.
        final locale = Localizations.localeOf(context);
        CurrentStrings.use(context.l10n, locale);
        return PushNotificationHandler(
          messengerKey: scaffoldMessengerKey,
          child: NetworkStatusBanner(
            // A language change rebuilds every screen, so no text keeps the
            // old language. Navigation survives (the router owns the stack).
            child: KeyedSubtree(key: ValueKey(locale.languageCode), child: child ?? const SizedBox.shrink()),
          ),
        );
      },
    );
  }
}
