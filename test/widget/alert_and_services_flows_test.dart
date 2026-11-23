import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/features/alerts/domain/emergency_alert.dart';
import 'package:society_app/mock/mock_emergency_alerts.dart';

import '../helpers/test_harness.dart';

/// Pumps frames without waiting for indefinite animations (progress spinners).
Future<void> settle(WidgetTester tester, {int frames = 10}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  testWidgets('resident raises an SOS from the dashboard after confirming', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));

    await tester.tap(find.byKey(const ValueKey('resident-sos')));
    await tester.pumpAndSettle();
    expect(find.text('What is happening?'), findsOneWidget);

    // A category is required.
    await tester.tap(find.byKey(const ValueKey('send-alert')));
    await tester.pumpAndSettle();
    expect(find.text('Choose what is happening'), findsOneWidget);
    expect(find.text('Send emergency alert?'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('alert-category-medical')));
    await tester.enterText(find.byKey(const ValueKey('alert-note')), 'Grandmother fainted');
    await tester.tap(find.byKey(const ValueKey('send-alert')));
    await tester.pumpAndSettle();

    // Nothing is sent until the resident confirms.
    expect(find.text('Send emergency alert?'), findsOneWidget);
    expect(container.backend.openAlertForFlat(container.backend.flatById('flat_A_1204')), isNull);
    await tester.tap(find.text('Send alert'));
    await settle(tester);

    final alert = container.backend.openAlertForFlat(container.backend.flatById('flat_A_1204'));
    expect(alert, isNotNull);
    expect(alert!.category, AlertCategory.medical);
    expect(alert.note, 'Grandmother fainted');
    expect(find.text('Emergency alert'), findsOneWidget, reason: 'lands on the live status screen');
    expect(find.text('Alerting security…'), findsOneWidget);
    expect(find.text('Priya Mehta, Lata Mehta'), findsOneWidget);
  });

  testWidgets('resident cancels an active alert as a false alarm', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    final backend = container.backend;
    final alert = backend.raiseAlert(
      flat: backend.flatById('flat_A_1204'),
      category: AlertCategory.fire,
      raisedById: residentId,
      raisedByName: 'Aarav Mehta',
    );
    container.read(routerProvider).go(AppRoutes.residentHome);
    await settle(tester);
    container.read(routerProvider).push(AppRoutes.residentAlert(alert.id)).ignore();
    await settle(tester);

    // The "Alerting security…" spinner never settles, so pump fixed frames.
    await tester.tap(find.byKey(const ValueKey('cancel-alert')));
    await settle(tester);
    await tester.tap(find.text('False alarm'));
    await tester.pump();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Cancel alert')));
    await settle(tester);

    expect(backend.alertById(alert.id).status, AlertStatus.cancelled);
    expect(backend.alertById(alert.id).closingNote, 'False alarm');
    expect(find.byKey(const ValueKey('cancel-alert')), findsNothing, reason: 'closed alerts have no actions');
  });

  testWidgets('guard sees the live alert on the dashboard and acknowledges it full screen', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    expect(find.text('Active emergency'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('active-alert-alr_2001')));
    await settle(tester);
    expect(find.text('EMERGENCY ALERT'), findsOneWidget);
    expect(find.text('LIFT STUCK'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('acknowledge-alert')));
    await settle(tester);
    expect(container.backend.alertById('alr_2001').status, AlertStatus.acknowledged);
    expect(find.text('EMERGENCY ALERT'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('respond-alert')));
    await settle(tester);
    expect(container.backend.alertById('alr_2001').status, AlertStatus.responding);

    await tester.tap(find.byKey(const ValueKey('resolve-alert')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lift technician called'));
    await tester.pump();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Mark resolved')));
    await settle(tester);
    final resolved = container.backend.alertById('alr_2001');
    expect(resolved.status, AlertStatus.resolved);
    expect(resolved.closingNote, 'Lift technician called');
  });

  testWidgets('a new alert takes over the guard screen as soon as it arrives', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    expect(find.text('EMERGENCY ALERT'), findsNothing);

    container.backend.simulateEmergencyAlert();
    await settle(tester);

    expect(find.text('EMERGENCY ALERT'), findsOneWidget);
    expect(find.byKey(const ValueKey('acknowledge-alert')), findsOneWidget);
  });

  testWidgets('All services groups features, searches and marks planned ones as Soon', (tester) async {
    await pumpApp(tester, storage: storageSignedInAs(residentId));

    await tapVisible(tester, find.byKey(const ValueKey('quick-view-more')));
    await tester.pumpAndSettle();
    expect(find.text('All services'), findsOneWidget);
    expect(find.text('Visitors & security'), findsOneWidget);
    expect(find.byKey(const ValueKey('services-raise-alert')), findsOneWidget);

    // Planned features explain themselves instead of doing nothing.
    await tester.tap(find.byKey(const ValueKey('service-Gate Pass')));
    await tester.pump();
    expect(find.text('Gate Pass is coming soon.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.enterText(find.byKey(const ValueKey('services-search')), 'parcel');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('service-Deliveries')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-Invite Visitor')), findsNothing);
    expect(find.byKey(const ValueKey('services-raise-alert')), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('services-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No services match "zzz"'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('services-search')), 'complaint');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('service-Complaints')));
    await tester.pumpAndSettle();
    expect(find.text('My complaints'), findsOneWidget);
  });
}
