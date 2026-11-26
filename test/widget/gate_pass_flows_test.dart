import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/widgets/layout.dart';
import 'package:society_app/features/gate_pass/domain/gate_pass.dart';
import 'package:society_app/mock/mock_gate_passes.dart';

import '../helpers/test_harness.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the form until a field below the fold is built.
Future<void> scrollFormTo(WidgetTester tester, Finder finder) async {
  final form = find.descendant(of: find.byType(FormScaffoldBody), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(finder, 150, scrollable: form);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('resident creates a gate pass with several items and gets a code to share', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));

    await tapVisible(tester, find.byKey(const ValueKey('quick-view-more')));
    await tapVisible(tester, find.byKey(const ValueKey('service-Gate Pass')));
    expect(find.text('No active gate passes'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('new-gate-pass')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Repair / service'));
    await tester.enterText(find.byKey(const ValueKey('gate-item-name-0')), 'Microwave oven');
    await tapVisible(tester, find.byKey(const ValueKey('add-gate-item')));
    await tester.enterText(find.byKey(const ValueKey('gate-item-name-1')), 'Carton box');
    await tapVisible(tester, find.byKey(const ValueKey('gate-item-more-1')));
    await tapVisible(tester, find.byKey(const ValueKey('gate-item-more-1')));
    expect(find.text('3'), findsOneWidget);

    await scrollFormTo(tester, find.byKey(const ValueKey('gate-carrier')));
    await tester.enterText(find.byKey(const ValueKey('gate-carrier')), 'Imran (ServiceFix)');
    await tapVisible(tester, find.byKey(const ValueKey('create-gate-pass')));

    final pass = container.backend.gatePasses.first;
    expect(pass.purpose, GatePassPurpose.repair);
    expect(pass.items.map((i) => i.label), ['Microwave oven', '3 × Carton box']);
    expect(pass.carrierName, 'Imran (ServiceFix)');
    expect(find.text('Gate pass code'), findsOneWidget);
    expect(find.text(pass.code.split('').join(' ')), findsOneWidget);
    expect(find.text('Gate pass created. Share code ${pass.code} with Imran (ServiceFix).'), findsOneWidget);
  });

  testWidgets('the form asks for an item and the person carrying it', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentNewGatePass).ignore();
    await tester.pumpAndSettle();
    final before = container.backend.gatePasses.length;

    await tapVisible(tester, find.byKey(const ValueKey('create-gate-pass')));
    expect(find.text('Add at least one item'), findsOneWidget);
    await scrollFormTo(tester, find.byKey(const ValueKey('gate-carrier')));
    expect(find.text('Name is required'), findsOneWidget);
    expect(container.backend.gatePasses, hasLength(before));
  });

  testWidgets('guard checks a code and lets the items out', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));

    await tapVisible(tester, find.byKey(const ValueKey('guard-gate-passes')));
    expect(find.text('Shifting out · B-402'), findsOneWidget);
    expect(find.text('Repair / service · C-1101'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '482913');
    await tester.pumpAndSettle();
    expect(find.text('Gate pass'), findsWidgets);
    expect(find.text('Carton box'), findsOneWidget);
    expect(find.text('Valid now'), findsWidgets);

    await tapVisible(tester, find.byKey(const ValueKey('allow-gate-pass')));
    expect(container.backend.gatePassById('gp_2001').status, GatePassStatus.exited);
    expect(find.text('Items let out. The resident has been notified.'), findsOneWidget);
    expect(find.byKey(const ValueKey('allow-gate-pass')), findsNothing);
  });

  testWidgets('guard sees why a code does not work and can stop items with a reason', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    container.read(routerProvider).push(AppRoutes.guardGatePasses).ignore();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText).first, '000000');
    await tester.pumpAndSettle();
    expect(find.text('No gate pass matches this code. Check it with the person carrying the items.'), findsOneWidget);

    container.read(routerProvider).push(AppRoutes.guardGatePass('gp_2001')).ignore();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reject-gate-pass')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More items than listed'));
    await tester.pump();
    await tester.tap(find.text('Stop at gate'));
    await tester.pumpAndSettle();

    final pass = container.backend.gatePassById('gp_2001');
    expect(pass.status, GatePassStatus.rejected);
    expect(pass.rejectionReason, 'More items than listed');
    expect(find.text('Stopped at the gate'), findsOneWidget);
  });
}
