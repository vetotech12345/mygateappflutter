// Accessibility pass for the guard app: every guard screen at normal and
// large text (1.3x), in English and Hindi, with no layout overflow, and the
// home screen's tap targets labelled and big enough.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/locale_controller.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';

import '../helpers/test_harness.dart';

final _vertical = find.byWidgetPredicate(
  (widget) => widget is Scrollable && axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
);

/// Some screens animate forever (pending-approval spinners, SOS pulse), so
/// settle by time instead of waiting for the last frame.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  for (var i = 0; i < 6 && _vertical.evaluate().isNotEmpty; i++) {
    await tester.drag(_vertical.first, const Offset(0, -700), warnIfMissed: false);
    await _settle(tester);
  }
}

Future<void> _visitGuardScreens(WidgetTester tester, {required double scale, Locale? locale}) async {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final container = await pumpApp(tester, storage: storageSignedInAs(guardId));
  if (locale != null) {
    await container.read(localeProvider.notifier).setLocale(locale);
    await tester.pumpAndSettle();
  }
  final backend = container.backend;
  final router = container.read(routerProvider);

  expect(tester.takeException(), isNull, reason: 'guard home');
  await _scrollToEnd(tester);
  expect(tester.takeException(), isNull, reason: 'scrolling guard home');

  for (final tab in [AppRoutes.guardEntry, AppRoutes.guardHistory, AppRoutes.guardProfile, AppRoutes.guardHome]) {
    router.go(tab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'opening $tab');
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull, reason: 'scrolling $tab');
  }

  final pushed = [
    AppRoutes.guardNewVisitor,
    AppRoutes.guardVisitorsInside,
    AppRoutes.guardApprovals,
    AppRoutes.guardVerifyPass,
    AppRoutes.guardNewDelivery,
    AppRoutes.guardStaff,
    AppRoutes.guardGatePasses,
    AppRoutes.guardKidPasses,
    AppRoutes.guardAlerts,
    AppRoutes.guardVisitor(backend.visitors.first.id),
    AppRoutes.guardDelivery(backend.deliveries.first.id),
    AppRoutes.guardStaffMember(backend.staff.first.id),
    AppRoutes.guardGatePass(backend.gatePasses.first.id),
    AppRoutes.guardKidPass(backend.kidPasses.first.id),
    AppRoutes.guardAlert(backend.emergencyAlerts.first.id),
  ];
  for (final route in pushed) {
    router.push(route).ignore();
    await _settle(tester);
    expect(tester.takeException(), isNull, reason: 'opening $route');
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull, reason: 'scrolling $route');
    router.pop();
    await _settle(tester);
  }
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('every guard screen fits at text scale $scale (English)', (tester) async {
      await _visitGuardScreens(tester, scale: scale);
    });

    testWidgets('every guard screen fits at text scale $scale (Hindi)', (tester) async {
      await _visitGuardScreens(tester, scale: scale, locale: const Locale('hi'));
    });
  }

  testWidgets('guard home tap targets are labelled and at least 48 dp', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, storage: storageSignedInAs(guardId));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
