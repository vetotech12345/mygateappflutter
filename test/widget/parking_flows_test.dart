import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:society_app/app/app.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/app/theme/app_theme.dart';
import 'package:society_app/core/config/app_config.dart';
import 'package:society_app/core/constants/app_constants.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/storage/storage_providers.dart';
import 'package:society_app/core/widgets/app_button.dart';
import 'package:society_app/features/auth/application/auth_providers.dart';
import 'package:society_app/features/parking/application/parking_providers.dart';
import 'package:society_app/features/parking/data/unavailable_repositories.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';
import 'package:society_app/features/parking/domain/parking_models.dart';
import 'package:society_app/features/parking/domain/parking_repository.dart';
import 'package:society_app/features/parking/presentation/shared/parking_widgets.dart';
import 'package:society_app/features/vehicles/domain/vehicle_type.dart';

import '../helpers/test_harness.dart';

/// Offline backend for the parking hub.
class _OfflineParkingRepository extends UnavailableParkingRepository {
  const _OfflineParkingRepository();

  @override
  Future<ParkingSummary> getSummary() async => throw const NetworkException();
}

Future<ProviderContainer> _pumpResidentWith(WidgetTester tester, ParkingRepository repository) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({PreferenceKeys.onboardingSeen: true});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      appConfigProvider.overrideWithValue(testConfig),
      sharedPreferencesProvider.overrideWithValue(prefs),
      tokenStorageProvider.overrideWithValue(storageSignedInAs(residentId)),
      parkingRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SocietyApp()));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _open(WidgetTester tester, ProviderContainer container, String route) async {
  container.read(routerProvider).push(route).ignore();
  await tester.pumpAndSettle();
}

/// Brings a (possibly not yet built) list item on screen.
Future<void> _scrollTo(WidgetTester tester, Finder finder, {double delta = 200}) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, delta, scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await _scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inDialog(String text) => find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

Widget _host(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: ListView(padding: const EdgeInsets.all(16), children: [child])),
    );

void main() {
  group('resident', () {
    testWidgets('the dashboard shows parking and opens the parking hub', (tester) async {
      await pumpApp(tester, storage: storageSignedInAs(residentId));
      final open = find.widgetWithText(TextButton, 'Open');
      await _scrollTo(tester, open);
      expect(find.text('Parking & vehicles'), findsOneWidget);
      expect(find.byKey(const ValueKey('resident-parking-card')), findsOneWidget);

      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.text('At a glance'), findsOneWidget);
      expect(find.text('Simulated parking data'), findsOneWidget, reason: 'mock data is labelled');
      expect(find.text('Alerts'), findsOneWidget);
    });

    testWidgets('the vehicle form validates Indian numbers before registering', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
      await _open(tester, container, AppRoutes.residentNewVehicle);
      final before = container.backend.parking.forSociety('soc_greenwood')!.vehicles.length;

      await tester.tap(find.byKey(const ValueKey('save-vehicle')));
      await tester.pumpAndSettle();
      expect(find.text('Enter the vehicle number'), findsOneWidget);
      expect(find.text('Make is required'), findsOneWidget);
      expect(find.text('Model is required'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('vehicle-number')), 'MH12AB123');
      await tester.tap(find.byKey(const ValueKey('save-vehicle')));
      await tester.pumpAndSettle();
      expect(find.textContaining('valid Indian number'), findsOneWidget);
      expect(container.backend.parking.forSociety('soc_greenwood')!.vehicles, hasLength(before));

      await tester.enterText(find.byKey(const ValueKey('vehicle-number')), 'mh 12 xy 0042');
      await tester.enterText(find.byKey(const ValueKey('vehicle-make')), 'Tata');
      await tester.enterText(find.byKey(const ValueKey('vehicle-model')), 'Punch');
      await tester.tap(find.byKey(const ValueKey('save-vehicle')));
      await tester.pumpAndSettle();

      final society = container.backend.parking.forSociety('soc_greenwood')!;
      expect(society.vehicles.where((v) => v.registrationNumber == 'MH12XY0042'), hasLength(1));
      expect(find.text('Pending approval'), findsWidgets, reason: 'the detail screen shows the registration status');
    });

    testWidgets('books visitor parking for a new visitor', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
      await _open(tester, container, AppRoutes.residentNewVisitorParking);

      await tester.enterText(find.byKey(const ValueKey('vp-name')), 'Kiran Rao');
      await tester.enterText(find.byKey(const ValueKey('vp-mobile')), '9812345678');
      await tester.enterText(find.byKey(const ValueKey('vp-vehicle')), 'MH12TT4545');
      await tester.enterText(find.byKey(const ValueKey('vp-purpose')), 'Dinner');

      await _tapKey(tester, 'check-availability');
      expect(find.byKey(const ValueKey('availability-free')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('submit-visitor-parking')));
      await tester.pumpAndSettle();
      expect(find.text('Visitor parking confirmed'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Visitor parking · Kiran Rao'), findsOneWidget);
      final booking = container.backend.parking
          .forSociety('soc_greenwood')!
          .requests
          .firstWhere((r) => r.vehicleNumber == 'MH12TT4545');
      expect(booking.status, ParkingRequestStatus.approved);
      expect(booking.assignedSlot, isNotNull);
    });

    testWidgets('switches to another society from the society overview', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
      await _open(tester, container, AppRoutes.residentSociety);
      await _scrollTo(tester, find.text('Flat A-1204'));
      expect(find.text('Flat A-1204'), findsOneWidget);

      final pending = find.byKey(const ValueKey('membership-soc_palm'));
      await _scrollTo(tester, pending);
      expect(find.descendant(of: pending, matching: find.text('Awaiting approval')), findsOneWidget);
      expect(find.byKey(const ValueKey('switch-soc_palm')), findsNothing);

      await _tapKey(tester, 'switch-soc_lakeview');
      await tester.tap(find.text('Switch society'));
      await tester.pumpAndSettle();

      expect(container.read(currentUserProvider)!.society!.name, 'Lakeview Towers');
      expect(find.text('Now using Lakeview Towers.'), findsOneWidget);
      await _scrollTo(tester, find.text('Flat T1-North-0802'), delta: -200);
      expect(find.text('Flat T1-North-0802'), findsOneWidget);
    });

    testWidgets('shows an error state with retry when the server is unreachable', (tester) async {
      final container = await _pumpResidentWith(tester, const _OfflineParkingRepository());
      await _open(tester, container, AppRoutes.residentParking);
      expect(find.text('No internet connection'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('explains when the server does not offer parking yet', (tester) async {
      final container = await _pumpResidentWith(tester, const UnavailableParkingRepository());
      await _open(tester, container, AppRoutes.residentParking);
      expect(find.text('Not available yet'), findsOneWidget);
    });
  });

  group('server results rendering', () {
    testWidgets('availability card shows free slots or the failure with alternatives', (tester) async {
      final from = DateTime.now().add(const Duration(hours: 1));
      const area = ParkingAreaRef(id: 'pa_v', name: 'Visitor parking');
      await tester.pumpWidget(_host(Column(children: [
        AvailabilityCard(
          availability: ParkingAvailability(
            usage: ParkingUsage.visitor,
            vehicleType: VehicleType.car,
            from: from,
            until: from.add(const Duration(hours: 2)),
            availableSlots: 3,
            totalSlots: 8,
            areas: const [AreaAvailability(area: area, available: 3, total: 8)],
          ),
        ),
        AvailabilityCard(
          availability: ParkingAvailability(
            usage: ParkingUsage.visitor,
            vehicleType: VehicleType.car,
            from: from,
            until: from.add(const Duration(hours: 2)),
            availableSlots: 0,
            totalSlots: 8,
            nextAvailableAt: from.add(const Duration(hours: 3)),
            paidAlternativeAvailable: true,
          ),
        ),
      ])));
      expect(find.text('3 of 8 visitor car slots free'), findsOneWidget);
      expect(find.text('3/8 free'), findsOneWidget);
      expect(find.text('No visitor parking free for this time'), findsOneWidget);
      expect(find.textContaining('Paid parking is available instead.'), findsOneWidget);
    });

    testWidgets('quote card renders the server breakdown as received', (tester) async {
      final now = DateTime.now();
      await tester.pumpWidget(_host(QuoteCard(
        quote: ParkingQuote(
          id: 'qt_1',
          from: now,
          until: now.add(const Duration(hours: 3)),
          billableMinutes: 180,
          lines: const [QuoteLine(label: '3 hours × ₹40.00', amount: Money(12000))],
          subtotal: const Money(12000),
          tax: const Money(2160),
          taxLabel: 'GST 18%',
          total: const Money(14160),
          calculatedAt: now,
        ),
      )));
      expect(find.text('3 hours × ₹40.00'), findsOneWidget);
      expect(find.text('₹120.00'), findsNWidgets(2));
      expect(find.text('GST 18%'), findsOneWidget);
      expect(find.text('₹21.60'), findsOneWidget);
      expect(find.text('₹141.60'), findsOneWidget);
      expect(find.text('From server'), findsOneWidget);
    });
  });

  group('guard', () {
    testWidgets('the guard dashboard offers vehicle entry', (tester) async {
      await pumpApp(tester, storage: storageSignedInAs(guardId));
      final tile = find.byKey(const ValueKey('guard-vehicle-entry'));
      await tester.scrollUntilVisible(tile, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('verify-vehicle')), findsOneWidget);
    });

    testWidgets('records a verified vehicle entry exactly once', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
      await _open(tester, container, AppRoutes.guardVehicleEntry);

      await tester.enterText(find.byKey(const ValueKey('entry-vehicle-number')), 'MH12JK3456');
      await tester.tap(find.byKey(const ValueKey('verify-vehicle')));
      await tester.pumpAndSettle();
      expect(find.text('Entry authorised'), findsOneWidget);

      await _tapKey(tester, 'confirm-entry');
      await tester.tap(_inDialog('Record entry'));
      await tester.pump();
      // A second tap while the first request is in flight must not create
      // another entry.
      final confirm = find.byKey(const ValueKey('confirm-entry'));
      if (confirm.evaluate().isNotEmpty) await tester.tap(confirm, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Entry recorded'), findsOneWidget);
      final society = container.backend.parking.forSociety('soc_greenwood')!;
      expect(society.sessions.where((s) => s.vehicleNumber == 'MH12JK3456' && s.isInside), hasLength(1));

      await _tapKey(tester, 'next-vehicle');
      await tester.enterText(find.byKey(const ValueKey('entry-vehicle-number')), 'MH12JK3456');
      await tester.tap(find.byKey(const ValueKey('verify-vehicle')));
      await tester.pumpAndSettle();
      expect(find.text('Already inside'), findsOneWidget);
      expect(find.byKey(const ValueKey('confirm-entry')), findsNothing);
    });

    testWidgets('a vehicle exit is only recorded after confirmation', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
      await _open(tester, container, AppRoutes.guardParkingSession('pss_2006'));
      final society = container.backend.parking.forSociety('soc_greenwood')!;
      bool inside() => society.sessions.firstWhere((s) => s.id == 'pss_2006').isInside;

      await _tapKey(tester, 'record-exit');
      expect(find.text('Record exit for MH 12 SV 0001?'), findsOneWidget);
      await tester.tap(_inDialog('Cancel'));
      await tester.pumpAndSettle();
      expect(inside(), isTrue);

      await _tapKey(tester, 'record-exit');
      await tester.tap(_inDialog('Record exit'));
      await tester.pumpAndSettle();
      expect(inside(), isFalse);
      expect(find.textContaining('Exit recorded at'), findsOneWidget);
      expect(find.byKey(const ValueKey('record-exit')), findsNothing);
    });

    testWidgets('an overstay must be paid before the exit unlocks', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
      await _open(tester, container, AppRoutes.guardParkingSession('pss_2004'));
      await _scrollTo(tester, find.byKey(const ValueKey('exit-blocked')));
      expect(find.byKey(const ValueKey('exit-blocked')), findsOneWidget);
      await _scrollTo(tester, find.byKey(const ValueKey('record-exit')));
      expect(tester.widget<AppButton>(find.byKey(const ValueKey('record-exit'))).onPressed, isNull);

      await _tapKey(tester, 'get-charge');
      expect(find.text('Charge to collect'), findsOneWidget);
      await _tapKey(tester, 'record-payment');
      expect(find.textContaining('received?'), findsOneWidget);
      await tester.tap(_inDialog('Record payment'));
      await tester.pumpAndSettle();

      final society = container.backend.parking.forSociety('soc_greenwood')!;
      expect(society.payments.first.sessionId, 'pss_2004');
      expect(find.byKey(const ValueKey('payment-recorded')), findsOneWidget);
      await _scrollTo(tester, find.byKey(const ValueKey('record-exit')));
      expect(tester.widget<AppButton>(find.byKey(const ValueKey('record-exit'))).onPressed, isNotNull);

      await _tapKey(tester, 'record-exit');
      await tester.tap(_inDialog('Record exit'));
      await tester.pumpAndSettle();
      expect(society.sessions.firstWhere((s) => s.id == 'pss_2004').isInside, isFalse);
    });

    testWidgets('a guard without the vehicle permission sees a permission-denied screen', (tester) async {
      final container = await pumpApp(tester, storage: storageSignedInAs('usr_grd_suresh'));
      await _open(tester, container, AppRoutes.guardParking);
      expect(find.byKey(const ValueKey('parking-permission-denied')), findsOneWidget);
      expect(find.text('Permission required'), findsOneWidget);
    });
  });
}
