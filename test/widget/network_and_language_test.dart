import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/locale_controller.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/network/network_status.dart';
import 'package:society_app/core/storage/storage_providers.dart';
import 'package:society_app/l10n/l10n.dart';
import 'package:society_app/shared/services/live_refresh.dart';

import '../helpers/test_harness.dart';

class _FakeConnectivity implements ConnectivitySource {
  final changes = StreamController<bool>.broadcast();

  @override
  Future<bool> isOnline() async => true;

  @override
  Stream<bool> get onlineChanges => changes.stream;
}

void main() {
  testWidgets('guard sees an offline strip with Retry, and lists refresh when the network is back', (tester) async {
    final connectivity = _FakeConnectivity();
    addTearDown(connectivity.changes.close);
    final container = await pumpApp(
      tester,
      storage: storageSignedInAs(guardId),
      extraOverrides: [connectivitySourceProvider.overrideWithValue(connectivity)],
    );
    final banner = find.byKey(const ValueKey('network-status-banner'));
    expect(banner, findsNothing);

    connectivity.changes.add(false);
    await tester.pumpAndSettle();
    expect(banner, findsOneWidget);
    expect(find.text(englishStrings.offlineNoSaved), findsOneWidget);

    final before = container.read(liveRefreshProvider);
    await tester.tap(find.byKey(const ValueKey('network-status-retry')));
    await tester.pumpAndSettle();
    expect(container.read(liveRefreshProvider), before + 1);

    container.read(networkStatusProvider.notifier).servedFromCache(DateTime.now().subtract(const Duration(minutes: 5)));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline. Showing data saved at"), findsOneWidget);

    connectivity.changes.add(true);
    await tester.pumpAndSettle();
    expect(find.textContaining("Can't reach the server. Showing data saved at"), findsOneWidget,
        reason: 'the phone is online but saved data is still on screen');

    final beforeBack = container.read(liveRefreshProvider);
    container.read(networkStatusProvider.notifier).reachedServer();
    await tester.pumpAndSettle();
    expect(banner, findsNothing);
    expect(container.read(liveRefreshProvider), beforeBack + 1, reason: 'saved lists are replaced with live data');
  });

  testWidgets('guard switches the app to Hindi from Profile and back to English', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    expect(find.text('New Entry'), findsOneWidget);

    await container.read(localeProvider.notifier).setLocale(const Locale('hi'));
    await tester.pumpAndSettle();
    expect(find.text('नई एंट्री'), findsOneWidget);
    expect(find.text('आज गेट पर'), findsOneWidget);
    expect(container.read(appPreferencesProvider).languageCode, 'hi');

    await tester.tap(find.text('प्रोफ़ाइल'));
    await tester.pumpAndSettle();
    final english = find.descendant(of: find.byKey(const ValueKey('language-setting')), matching: find.text('English'));
    await tester.scrollUntilVisible(
      english,
      300,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(english);
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(container.read(appPreferencesProvider).languageCode, 'en');
  });

  testWidgets('resident stays in English with Hindi chosen, and has no language setting', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    await container.read(localeProvider.notifier).setLocale(const Locale('hi'));
    await tester.pumpAndSettle();
    expect(Localizations.localeOf(tester.element(find.byType(Scaffold).first)).languageCode, 'en');
    expect(CurrentStrings.dateLocale, isNull, reason: 'dates and validation messages stay English too');
    expect(container.read(appPreferencesProvider).languageCode, 'hi', reason: 'a guard on this phone keeps Hindi');

    container.read(routerProvider).go(AppRoutes.residentProfile);
    await tester.pumpAndSettle();
    // The language choice would sit in the Settings card, between the
    // notification preferences and the theme.
    await tester.scrollUntilVisible(
      find.text('Settings'),
      150,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(Icons.palette_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byKey(const ValueKey('language-setting')), findsNothing);
  });
}
