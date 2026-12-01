import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/home_setup/application/home_setup_providers.dart';
import 'package:society_app/features/home_setup/domain/home_setup.dart';
import 'package:society_app/features/home_setup/presentation/screens/add_home_screen.dart';

import '../helpers/test_harness.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the screen's list (down, or up with a negative [step]) until
/// [finder] is built and on screen.
Future<void> scrollTo(WidgetTester tester, Finder finder, {double step = 200}) async {
  await tester.scrollUntilVisible(
    finder,
    step,
    scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new number signs in, adds a home as a tenant and gets in once the office approves', (tester) async {
    final container = await pumpApp(tester);

    // Sign in with a number the society office never added.
    await tapVisible(tester, find.byKey(const ValueKey('continue-with-mobile')));
    await tester.enterText(find.byKey(const ValueKey('mobile-field')), '9000000001');
    await tapVisible(tester, find.byKey(const ValueKey('send-otp')));
    await tester.enterText(find.byKey(const ValueKey('code-field')), '123456');
    await tester.pumpAndSettle();

    // Name first, then My homes.
    await tester.enterText(find.byKey(const ValueKey('name-field')), 'Ravi Kumar');
    await tapVisible(tester, find.byKey(const ValueKey('save-profile')));
    expect(find.text('Hi Ravi Kumar, add your home'), findsOneWidget);

    // Resident screens stay closed.
    container.read(routerProvider).go(AppRoutes.residentHome);
    await tester.pumpAndSettle();
    expect(find.text('Hi Ravi Kumar, add your home'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('add-home')));
    expect(find.text('Add Home'), findsOneWidget);
    expect(find.text('India'), findsOneWidget);

    // City from the popular grid.
    await tapVisible(tester, find.text('Select city'));
    expect(find.text('Select City'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('popular-city-Pune')));
    expect(find.text('Pune'), findsOneWidget);

    // Society search, then the building list and the flat search.
    await tapVisible(tester, find.byKey(const ValueKey('society-field')));
    await tapVisible(tester, find.text('Greenwood Residency'));
    expect(find.text('SELECT BUILDING'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('building-twr_gw_A')));
    await tester.enterText(find.byKey(const ValueKey('flat-search')), '101');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('flat-flat_A_101')));
    expect(find.text('Flat No.'), findsOneWidget);
    expect(find.text('Tower A'), findsOneWidget);

    // Nothing to send until the role and occupancy are chosen.
    final submit = find.byKey(const ValueKey('add-home-submit'));
    expect(tester.widget<FilledButton>(find.descendant(of: submit, matching: find.byType(FilledButton))).onPressed,
        isNull);

    await tapVisible(tester, find.byKey(const ValueKey('side-tenant')));
    expect(find.byKey(const ValueKey('occupancy-letOut')), findsNothing, reason: 'owners only');
    await tapVisible(tester, find.byKey(const ValueKey('occupancy-movingIn')));
    expect(find.text('Rental Agreement'), findsOneWidget);
    await scrollTo(tester, find.byKey(const ValueKey('owner-name')));
    expect(find.text('Owner Details'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('owner-name')), 'Suresh Rao');
    await tester.pumpAndSettle();

    await tapVisible(tester, submit);
    expect(find.text('Waiting for approval'), findsOneWidget);
    expect(find.text('A-101, Greenwood Residency'), findsOneWidget);
    expect(find.text('Pending Approval'), findsOneWidget);
    final request = container.backend.homeRequests.single.request;
    expect(request.relation, HomeRelation.tenant);
    expect(request.occupancyStatus, HomeOccupancyStatus.movingIn);
    expect(request.ownerName, 'Suresh Rao');

    // The society office approves (demo tools): the app opens the resident home.
    await scrollTo(tester, find.text('Society office approves your flat'));
    await tapVisible(tester, find.text('Society office approves your flat'));
    await tester.pumpAndSettle();
    expect(find.text('Quick actions'), findsOneWidget);
    final user = container.backend.accountByMobile('9000000001')!.user;
    expect(user.role, UserRole.resident);
    expect(user.resident!.primaryFlat.label, 'A-101');
  });

  testWidgets('a waiting request can be withdrawn', (tester) async {
    final container = await pumpApp(tester);
    await tapVisible(tester, find.byKey(const ValueKey('continue-with-mobile')));
    await tester.enterText(find.byKey(const ValueKey('mobile-field')), '9000000002');
    await tapVisible(tester, find.byKey(const ValueKey('send-otp')));
    await tester.enterText(find.byKey(const ValueKey('code-field')), '123456');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('name-field')), 'Meera Shah');
    await tapVisible(tester, find.byKey(const ValueKey('save-profile')));

    final flat = container.backend.flats.firstWhere((f) => f.id == 'flat_B_303');
    final created = await container.read(homeSetupActionsProvider).request(NewHomeRequest(
          flatId: flat.id,
          relation: HomeRelation.owner,
          occupancyStatus: HomeOccupancyStatus.vacant,
        ));
    await tester.pumpAndSettle();
    expect(find.text('B-303, Greenwood Residency'), findsOneWidget);

    await tapVisible(tester, find.byKey(ValueKey('cancel-home-${created.id}')));
    await tapVisible(tester, find.text('Withdraw'));
    expect(find.text('Request withdrawn.'), findsOneWidget);
    expect(find.text('B-303, Greenwood Residency'), findsNothing);
    expect(container.backend.homeRequests, isEmpty);
  });

  testWidgets('a resident manages flats from Settings and tests notifications', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).go(AppRoutes.residentProfile);
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const ValueKey('test-notification')));
    await tapVisible(tester, find.byKey(const ValueKey('test-notification')));
    // The test push arrives while the app is open, so its banner shows.
    expect(find.text('Notifications are working on this phone.'), findsOneWidget);
    expect(container.backend.notificationsFor(residentId).first.title, 'Test notification');
    for (final messenger in tester.stateList<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))) {
      messenger.clearSnackBars();
    }
    await tester.pumpAndSettle();
    expect(find.text('Security Alert List'), findsOneWidget);

    await scrollTo(tester, find.byKey(const ValueKey('add-flat')));
    expect(find.text('Manage Flats'), findsOneWidget);
    expect(find.textContaining('A-1204, Greenwood Residency'), findsOneWidget);
    await scrollTo(tester, find.text('Version 1.0.0'));
    expect(find.text('Account Information'), findsOneWidget);
    expect(find.text('Support & Feedback'), findsOneWidget);

    // Owners pick their exact role; only owners can say the flat is let out.
    await scrollTo(tester, find.byKey(const ValueKey('add-flat')), step: -200);
    await tapVisible(tester, find.byKey(const ValueKey('add-flat')));
    expect(find.byType(AddHomeScreen), findsOneWidget);
    final form = container.read(addHomeFormProvider.notifier);
    form
      ..selectCity('Pune')
      ..selectSociety(const SocietyOption(id: 'soc_greenwood', name: 'Greenwood Residency', city: 'Pune'))
      ..selectFlat(
        const BuildingOption(id: 'twr_gw_C', code: 'C', name: 'Tower C'),
        const FlatOption(id: 'flat_C_502', number: '502', label: 'C-502'),
      );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('side-owner')));
    expect(find.text('Flat Owner'), findsOneWidget);
    expect(find.text('Co-owner of the flat'), findsOneWidget);
    expect(find.text('Family member of the owner'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('relation-coOwner')));
    await tapVisible(tester, find.byKey(const ValueKey('occupancy-letOut')));
    expect(find.text('Sales Deed'), findsOneWidget);
    expect(find.text('Owner Details'), findsNothing);
    await tapVisible(tester, find.byKey(const ValueKey('add-home-submit')));

    // Back in Settings with the new flat waiting.
    await tester.pumpAndSettle();
    expect(find.textContaining('C-502, Greenwood Residency'), findsOneWidget);
    expect(find.text('Pending Approval'), findsOneWidget);
  });
}
