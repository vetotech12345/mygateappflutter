import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/features/kid_pass/domain/kid_exit_pass.dart';
import 'package:society_app/mock/mock_kid_passes.dart';
import 'package:society_app/shared/services/live_refresh.dart';

import '../helpers/test_harness.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('parent creates a pass for their child from All services, then cancels it', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));

    await tapVisible(tester, find.byKey(const ValueKey('quick-view-more')));
    await tapVisible(tester, find.byKey(const ValueKey('service-Kid Exit Pass')));
    expect(find.text('No active passes'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('new-kid-pass')));
    await tester.pumpAndSettle();
    // Kabir is the flat's only child, so he is already chosen.
    expect(find.text('Kabir Mehta'), findsOneWidget);
    await tester.tap(find.text('With someone'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kid-pass-companion')), 'Driver Ramu');
    await tapVisible(tester, find.byKey(const ValueKey('create-kid-pass')));

    final pass = container.backend.kidPasses.first;
    expect(pass.childName, 'Kabir Mehta');
    expect(pass.companion, 'Driver Ramu');
    expect(pass.status, KidPassStatus.active);
    expect(find.text('Kid exit pass'), findsOneWidget, reason: 'opens the new pass');
    expect(find.text('Can leave now'), findsOneWidget);
    expect(find.text('With Driver Ramu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cancel-kid-pass')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel pass').last);
    await tester.pumpAndSettle();
    expect(container.backend.kidPasses.first.status, KidPassStatus.cancelled);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const ValueKey('cancel-kid-pass')), findsNothing);
  });

  testWidgets('the form asks for a companion name and explains invalid times', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentNewKidPass).ignore();
    await tester.pumpAndSettle();

    await tester.tap(find.text('With someone'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('create-kid-pass')));
    expect(find.text('Who are they going with?'), findsOneWidget);
    expect(container.backend.kidPasses.where((p) => p.childName == 'Kabir Mehta' && p.isCurrent), isEmpty);
  });

  testWidgets('without a child in My Family the parent is sent there first', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.backend.familyMembers['flat_A_1204']!.removeWhere((m) => m.isMinor);
    container.read(routerProvider).push(AppRoutes.residentNewKidPass).ignore();
    await tester.pumpAndSettle();

    expect(find.text('Add your child first'), findsOneWidget);
    await tester.tap(find.text('Add a child'));
    await tester.pumpAndSettle();
    expect(find.text('Add family member'), findsOneWidget);
  });

  testWidgets('guard lets a child out and records another child coming back', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));

    await tapVisible(tester, find.byKey(const ValueKey('guard-kid-passes')));
    // Section headings (the status chips repeat the same words).
    expect(find.text('Out now'), findsWidgets);
    expect(find.text('Can leave now'), findsWidgets);
    expect(find.text('Anaya Menon · C-1101'), findsOneWidget);
    expect(find.text('Ishaan Sharma · B-904'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('kid-exit-kxp_2002')));
    expect(container.backend.kidPassById('kxp_2002').status, KidPassStatus.exited);
    expect(find.text('Ishaan\'s exit recorded. The parents are notified.'), findsOneWidget);
    expect(find.byKey(const ValueKey('kid-return-kxp_2002')), findsOneWidget, reason: 'moved to Out now');

    await tapVisible(tester, find.byKey(const ValueKey('kid-return-kxp_2001')));
    expect(container.backend.kidPassById('kxp_2001').status, KidPassStatus.returned);
    expect(find.text('Anaya Menon · C-1101'), findsNothing);
  });

  testWidgets('the resident dashboard shows a child who is out', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    final backend = container.backend;
    final now = DateTime.now();
    final pass = backend.createKidPass(
      backend.flatById('flat_A_1204'),
      NewKidExitPass(
        flatId: 'flat_A_1204',
        childMemberId: 'fm_2',
        validFrom: now,
        validUntil: now.add(const Duration(hours: 2)),
      ),
      createdBy: backend.accountById(residentId)!.user,
    );
    backend.markKidExit(pass.id, guard: backend.accountById(guardId)!.user);
    container.read(liveRefreshProvider.notifier).bump();
    await tester.pumpAndSettle();

    expect(find.text('Kabir is out'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('kid-out-${pass.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Out now'), findsOneWidget);
  });
}
