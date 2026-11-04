import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';
import 'package:society_app/shared/services/live_refresh.dart';

import '../helpers/test_harness.dart';

/// Pumps frames without waiting for indefinite animations (progress spinners).
Future<void> settle(WidgetTester tester, {int frames = 10}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('resident approves a waiting visitor from the dashboard', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    expect(find.text('Waiting for you'), findsOneWidget);

    final approve = find.byKey(const ValueKey('approve-vis_1001')).first;
    await tester.ensureVisible(approve);
    await tester.pumpAndSettle();
    await tester.tap(approve);
    await tester.pumpAndSettle();

    expect(container.backend.visitorById('vis_1001').status, VisitorStatus.approved);
    expect(find.text('Vikram Iyer approved. Security has been notified.'), findsOneWidget);
    // The dashboard re-fetched from the backend, so the request left the waiting list.
    expect(find.byKey(const ValueKey('approve-vis_1001')), findsNothing);
  });

  testWidgets('resident rejects a visitor with a reason', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));

    final reject = find.byKey(const ValueKey('reject-vis_1002')).first;
    await tester.ensureVisible(reject);
    await tester.pumpAndSettle();
    await tester.tap(reject);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not at home'));
    await tester.pump();
    await tester.tap(find.text('Reject visitor'));
    await tester.pumpAndSettle();

    final visitor = container.backend.visitorById('vis_1002');
    expect(visitor.status, VisitorStatus.rejected);
    expect(visitor.rejectionReason, 'Not at home');
  });

  testWidgets('guard visitor entry validates required fields', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    container.read(routerProvider).push(AppRoutes.guardNewVisitor).ignore();
    await tester.pumpAndSettle();
    final visitorsBefore = container.backend.visitors.length;

    final submit = find.byKey(const ValueKey('submit-visitor'));
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Visitor name is required'), findsOneWidget);
    expect(find.text('Enter a mobile number'), findsOneWidget);
    expect(find.text('Select the destination flat'), findsOneWidget);
    expect(container.backend.visitors, hasLength(visitorsBefore), reason: 'nothing is sent while the form is invalid');
  });

  testWidgets('guard registers a visitor, sees the approval and marks entry', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    container.read(routerProvider).push(AppRoutes.guardNewVisitor).ignore();
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('visitor-name')), 'Kunal Shah');
    await tester.enterText(find.byKey(const ValueKey('visitor-mobile')), '9812345678');
    await tester.enterText(find.byKey(const ValueKey('visitor-purpose')), 'Meeting');

    // Pick Tower A, flat 1204 from the searchable sheet.
    final flatField = find.text('Select flat');
    await tester.ensureVisible(flatField);
    await tester.pumpAndSettle();
    await tester.tap(flatField);
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), '1204');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flat 1204  ·  A-1204'));
    await tester.pumpAndSettle();

    final submit = find.byKey(const ValueKey('submit-visitor'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await settle(tester);

    final created = container.backend.visitors.firstWhere((v) => v.name == 'Kunal Shah');
    expect(created.status, VisitorStatus.pending);
    expect(created.flat.label, 'A-1204');
    expect(find.text('Waiting for A-1204'), findsOneWidget);

    // The resident approves on their phone; the guard's screen refreshes.
    container.backend.decideVisitor(created.id, approve: true, actor: 'Aarav Mehta');
    container.read(liveRefreshProvider.notifier).bump();
    await settle(tester);

    final markEntry = find.byKey(ValueKey('entry-${created.id}'));
    expect(markEntry, findsOneWidget);
    await tester.tap(markEntry);
    await settle(tester);

    expect(container.backend.visitorById(created.id).status, VisitorStatus.checkedIn);
    expect(find.byKey(ValueKey('exit-${created.id}')), findsOneWidget);
  });
}
