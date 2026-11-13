import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';

import '../helpers/test_harness.dart';

final _residentRoutes = [
  AppRoutes.residentSociety,
  AppRoutes.residentParking,
  AppRoutes.residentVehicles,
  AppRoutes.residentNewVehicle,
  AppRoutes.residentVehicle('veh_1001'),
  AppRoutes.residentVehicle('veh_1004'),
  AppRoutes.residentEditVehicle('veh_1001'),
  AppRoutes.residentParkingSlots,
  AppRoutes.residentParkingPermits,
  AppRoutes.residentParkingRequests,
  AppRoutes.residentNewParkingRequest,
  AppRoutes.residentVisitorParking,
  AppRoutes.residentNewVisitorParking,
  AppRoutes.residentPaidParking,
  AppRoutes.residentParkingPayment('pay_1901'),
  AppRoutes.residentParkingHistory,
  AppRoutes.residentParkingSession('pss_2004'),
];

final _guardRoutes = [
  AppRoutes.guardSociety,
  AppRoutes.guardParking,
  AppRoutes.guardVehicleEntry,
  '${AppRoutes.guardVehicleEntry}?vehicle=MH12SR8080',
  AppRoutes.guardVehicleExit,
  AppRoutes.guardParkingSessions,
  AppRoutes.guardParkingSession('pss_2005'),
  AppRoutes.guardParkingSession('pss_2004'),
  AppRoutes.guardVehicleSearch,
  Uri(path: AppRoutes.guardVehicleSearch, queryParameters: {'category': VehicleCategory.society.name}).toString(),
  AppRoutes.guardParkingAvailability,
  AppRoutes.guardParkingPayment('pay_1900'),
];

final _vertical = find.byWidgetPredicate(
  (widget) => widget is Scrollable && axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
);

/// Opens each route, scrolls to the end so every lazily built item is laid
/// out, and fails on any exception (layout overflow included).
Future<void> _visitAll(WidgetTester tester, String userId, List<String> routes) async {
  final container = await pumpApp(tester, storage: storageSignedInAs(userId));
  // Only the parking screens are checked here. The existing dashboards'
  // visitor/delivery cards overflow at large text sizes (pre-existing, outside
  // this module), so exceptions from the starting screen are discarded.
  tester.takeException();
  final router = container.read(routerProvider);
  for (final route in routes) {
    router.push(route).ignore();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'opening $route');
    for (var i = 0; i < 6 && _vertical.evaluate().isNotEmpty; i++) {
      await tester.drag(_vertical.first, const Offset(0, -700), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull, reason: 'scrolling $route');
    router.pop();
    await tester.pumpAndSettle();
    tester.takeException(); // back on the existing dashboard (see above)
  }
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('every resident parking screen renders at text scale $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _visitAll(tester, residentId, _residentRoutes);
    });

    testWidgets('every guard parking screen renders at text scale $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _visitAll(tester, guardId, _guardRoutes);
    });
  }
}
