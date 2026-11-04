import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/storage/token_storage.dart';

import '../helpers/test_harness.dart';

void main() {
  testWidgets('first launch shows onboarding, then login', (tester) async {
    await pumpApp(tester, onboardingSeen: false);
    expect(find.text("Know who's at your gate"), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });

  testWidgets('guard signs in with OTP and lands on the guard dashboard', (tester) async {
    final storage = InMemoryTokenStorage();
    await pumpApp(tester, storage: storage);
    expect(find.text('Welcome'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('continue-with-mobile')));
    await tester.pumpAndSettle();

    // Client-side validation.
    await tester.enterText(find.byKey(const ValueKey('mobile-field')), '12345');
    await tester.tap(find.byKey(const ValueKey('send-otp')));
    await tester.pumpAndSettle();
    expect(find.text('Mobile number must be 10 digits'), findsOneWidget);

    // Backend rejects unknown numbers.
    await tester.enterText(find.byKey(const ValueKey('mobile-field')), '9000000000');
    await tester.tap(find.byKey(const ValueKey('send-otp')));
    await tester.pumpAndSettle();
    expect(find.textContaining('not registered'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('mobile-field')), '9876500001');
    await tester.tap(find.byKey(const ValueKey('send-otp')));
    await tester.pumpAndSettle();
    expect(find.text('Verify your number'), findsOneWidget);

    // Wrong code stays on the OTP screen with an error.
    await tester.enterText(find.byKey(const ValueKey('code-field')), '111111');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('otp-error')), findsOneWidget);
    expect(storage.tokens, isNull);

    await tester.enterText(find.byKey(const ValueKey('code-field')), '123456');
    await tester.pumpAndSettle();

    expect(find.text('Today at the gate'), findsOneWidget);
    expect(find.text('Ramesh Yadav'), findsWidgets);
    expect(storage.tokens, isNotNull);
  });

  testWidgets('resident with a stored session opens the resident dashboard', (tester) async {
    await pumpApp(tester, storage: storageSignedInAs(residentId));
    expect(find.text('Aarav Mehta'), findsOneWidget);
    expect(find.text('Greenwood Residency'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Approve Visitor'), findsOneWidget);
  });

  testWidgets('a resident is kept out of guard screens', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).go(AppRoutes.guardNewVisitor);
    await tester.pumpAndSettle();
    expect(find.text('New visitor entry'), findsNothing);
    expect(find.text('Quick actions'), findsOneWidget);
  });

  testWidgets('a guard is kept out of resident screens', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
    container.read(routerProvider).go(AppRoutes.residentComplaints);
    await tester.pumpAndSettle();
    expect(find.text('My complaints'), findsNothing);
    expect(find.text('Today at the gate'), findsOneWidget);
  });

  testWidgets('first-time resident must complete profile setup', (tester) async {
    await pumpApp(tester, storage: storageSignedInAs(newResidentId));
    expect(find.text('Complete your profile'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('save-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('name-field')), 'Neha Kapoor');
    await tester.tap(find.byKey(const ValueKey('save-profile')));
    await tester.pumpAndSettle();

    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Neha Kapoor'), findsOneWidget);
  });

  testWidgets('logout returns to login and clears credentials', (tester) async {
    final storage = storageSignedInAs(residentId);
    final container = await pumpApp(tester, storage: storage);
    container.read(routerProvider).go(AppRoutes.residentProfile);
    await tester.pumpAndSettle();

    // The profile list is built lazily, so scroll until the button exists.
    final logout = find.byKey(const ValueKey('logout'));
    await tester.scrollUntilVisible(logout, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(logout);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Log out')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(storage.tokens, isNull);
  });
}
