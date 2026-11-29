import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/widgets/layout.dart';
import 'package:society_app/features/amenities/domain/amenity.dart';

import '../helpers/test_harness.dart';

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _scrollFormTo(WidgetTester tester, Finder finder) async {
  final form = find.descendant(of: find.byType(FormScaffoldBody), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(finder, 150, scrollable: form);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('resident books a badminton slot from All services and cancels it', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    await _tapVisible(tester, find.byKey(const ValueKey('quick-view-more')));
    await tester.enterText(find.byKey(const ValueKey('services-search')), 'clubhouse');
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('service-Amenities')));
    expect(find.text('Clubhouse hall'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget, reason: 'the gym is closed in the seed');

    await _tapVisible(tester, find.byKey(const ValueKey('amenity-am_badminton')));
    await _scrollFormTo(tester, find.text('Tomorrow'));
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final eightAm = DateTime(now.year, now.month, now.day + 1, 8);
    final slot = find.byKey(ValueKey('slot-${eightAm.toIso8601String()}'));
    await _scrollFormTo(tester, slot);
    await tester.tap(slot);
    await tester.pumpAndSettle();
    await _scrollFormTo(tester, find.byKey(const ValueKey('guests-plus')));
    await tester.tap(find.byKey(const ValueKey('guests-plus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('book-amenity')));
    await tester.pumpAndSettle();

    final booking = container.backend.amenityBookings.last;
    expect(booking.amenityId, 'am_badminton');
    expect(booking.startsAt, eightAm);
    expect(booking.guests, 2);
    expect(booking.status, AmenityBookingStatus.confirmed);
    expect(find.text('Confirmed'), findsOneWidget, reason: 'opens the new booking');

    await tester.tap(find.byKey(const ValueKey('cancel-amenity-booking')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Cancel booking')));
    await tester.pumpAndSettle();
    expect(container.backend.amenityBookings.last.status, AmenityBookingStatus.cancelled);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('resident sees what is due, the breakdown and past payments', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentBills).ignore();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('bill-summary')), findsOneWidget);
    expect(find.text('₹4,550.00'), findsOneWidget, reason: 'outstanding total');
    expect(find.text('₹4,550.00 to pay'), findsOneWidget);

    final now = DateTime.now();
    final current = 'bill_${now.year}-${now.month.toString().padLeft(2, '0')}';
    await _tapVisible(tester, find.byKey(ValueKey('bill-$current')));
    expect(find.text('Breakdown'), findsOneWidget);
    expect(find.text('Left to pay'), findsOneWidget);
    expect(find.text('None recorded yet'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paid'));
    await tester.pumpAndSettle();
    final last = DateTime(now.year, now.month - 1);
    final lastId = 'bill_${last.year}-${last.month.toString().padLeft(2, '0')}';
    await _tapVisible(tester, find.byKey(ValueKey('bill-$lastId')));
    expect(find.byKey(const ValueKey('payment-pay_1')), findsOneWidget);
    expect(find.text('Late fee'), findsOneWidget);
  });
}
