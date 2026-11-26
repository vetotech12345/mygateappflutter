import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/app.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/widgets/layout.dart';
import 'package:society_app/features/family/domain/household_member.dart';
import 'package:society_app/mock/mock_family.dart';

import '../helpers/test_harness.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the form until a field below the fold is built, then taps it.
Future<void> tapFormField(WidgetTester tester, Finder finder) async {
  final form = find.descendant(of: find.byType(FormScaffoldBody), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(finder, 120, scrollable: form);
  await tapVisible(tester, finder);
}

void main() {
  testWidgets('resident opens My Family from All services and adds a member with app access', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));

    await tapVisible(tester, find.byKey(const ValueKey('quick-view-more')));
    await tapVisible(tester, find.byKey(const ValueKey('service-My Family')));
    expect(find.text('My Family'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.byKey(const ValueKey('family-member-fm_1')), findsOneWidget);
    expect(find.text('Spouse · +91 98765 43211'), findsOneWidget);
    expect(find.text('Son · Child'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add-family-member')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('member-name')), 'Rohit Mehta');
    await tester.tap(find.text('Brother'));
    await tester.enterText(find.byKey(const ValueKey('member-mobile')), '9811122233');
    await tapFormField(tester, find.byKey(const ValueKey('member-app-access')));
    await tapVisible(tester, find.byKey(const ValueKey('save-member')));

    expect(find.text('Rohit can now sign in with +91 98111 22233.'), findsOneWidget);
    final rohit = container.backend.familyMembers['flat_A_1204']!.last;
    expect(rohit.name, 'Rohit Mehta');
    expect(rohit.relation, FamilyRelation.brother);
    expect(container.backend.accountByMobile('9811122233'), isNotNull);
    // Back on the list, with the access badge.
    final card = find.byKey(ValueKey('family-member-${rohit.id}'));
    await tester.ensureVisible(card);
    expect(find.descendant(of: card, matching: find.text('App access')), findsOneWidget);
  });

  testWidgets('the form explains what is missing and children cannot get app access', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentNewFamilyMember).ignore();
    await tester.pumpAndSettle();
    final before = container.backend.familyMembers['flat_A_1204']!.length;

    await tapFormField(tester, find.byKey(const ValueKey('member-app-access')));
    await tapVisible(tester, find.byKey(const ValueKey('save-member')));
    await tester.scrollUntilVisible(find.text('Name is required'), -120,
        scrollable: find.descendant(of: find.byType(FormScaffoldBody), matching: find.byType(Scrollable)).first);
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Choose how they are related to you'), findsOneWidget);
    expect(find.text('Add a mobile number to give app access'), findsOneWidget);

    // Marking a child switches access off and locks it.
    await tapFormField(tester, find.byKey(const ValueKey('member-minor')));
    final access = tester.widget<SwitchListTile>(find.byKey(const ValueKey('member-app-access')));
    expect(access.value, isFalse);
    expect(access.onChanged, isNull);
    expect(find.text('Not available for children.'), findsOneWidget);
    expect(container.backend.familyMembers['flat_A_1204'], hasLength(before), reason: 'nothing was saved');
  });

  testWidgets('resident gives access to an existing member, then removes another', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentFamily).ignore();
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byKey(const ValueKey('family-member-fm_1')));
    expect(find.text('Edit member'), findsOneWidget);
    await tapFormField(tester, find.byKey(const ValueKey('member-app-access')));
    await tapVisible(tester, find.byKey(const ValueKey('save-member')));
    expect(find.text('Priya can now sign in with +91 98765 43211.'), findsOneWidget);
    expect(container.backend.accountByMobile('9876543211'), isNotNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tapVisible(tester, find.byKey(const ValueKey('family-member-fm_3')));
    await tester.tap(find.byKey(const ValueKey('remove-member')));
    await tester.pumpAndSettle();
    expect(find.text('Remove Lata Mehta?'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Lata Mehta removed from your family.'), findsOneWidget);
    expect(container.backend.familyMembers['flat_A_1204']!.map((m) => m.id), isNot(contains('fm_3')));
    expect(find.byKey(const ValueKey('family-member-fm_3')), findsNothing);
  });

  testWidgets('a family member who signs in sees the owner as read-only', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Priya gets app access before the app starts, and the app opens signed in as her.
    final container = await createTestContainer(storage: storageSignedInAs('usr_fm_1'));
    final backend = container.backend;
    final priya = backend.updateFamilyMember(
      backend.flatById('flat_A_1204'),
      'fm_1',
      const FamilyMemberDraft(name: 'Priya Mehta', relation: FamilyRelation.spouse, mobile: '9876543211', hasAppAccess: true),
      updatedBy: backend.accountById(residentId)!.user,
    );
    expect(priya.userId, 'usr_fm_1');
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SocietyApp()));
    await tester.pumpAndSettle();
    expect(find.text('Priya Mehta'), findsWidgets, reason: 'her own dashboard');

    container.read(routerProvider).push(AppRoutes.residentFamily).ignore();
    await tester.pumpAndSettle();
    expect(find.text('Spouse · family member · +91 98765 43211'), findsOneWidget, reason: 'her "You" card');
    expect(find.byKey(const ValueKey('family-member-fm_1')), findsNothing, reason: 'she is not listed twice');

    final aarav = find.byKey(const ValueKey('family-member-res_$residentId'));
    expect(aarav, findsOneWidget);
    expect(find.descendant(of: aarav, matching: find.text('Owner / tenant')), findsOneWidget);
    await tester.tap(aarav);
    await tester.pumpAndSettle();
    expect(find.text('Edit member'), findsNothing, reason: 'registered residents are not editable');
  });
}
