import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/utils/json_reader.dart';
import 'package:society_app/features/alerts/data/emergency_alert_dto.dart';
import 'package:society_app/features/alerts/data/mock_emergency_alert_repository.dart';
import 'package:society_app/features/alerts/domain/emergency_alert.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/mock/mock_backend.dart';
import 'package:society_app/mock/mock_emergency_alerts.dart';

import '../helpers/test_harness.dart';

const _residentFlatId = 'flat_A_1204';

void main() {
  late MockBackend backend;
  late MockEmergencyAlertRepository alerts;

  setUp(() {
    backend = MockBackend(latency: Duration.zero);
    alerts = MockEmergencyAlertRepository(backend);
  });
  tearDown(() => backend.dispose());

  void signInAs(String userId) => backend.sessionUserId = userId;

  Future<EmergencyAlert> residentRaises({AlertCategory category = AlertCategory.medical, String? note}) {
    signInAs(residentId);
    return alerts.raise(NewEmergencyAlert(category: category, flatId: _residentFlatId, note: note));
  }

  test('raising an alert pages every guard and records the family that was alerted', () async {
    final alert = await residentRaises(note: '  Father fainted  ');

    expect(alert.status, AlertStatus.raised);
    expect(alert.note, 'Father fainted');
    expect(alert.raisedByName, 'Aarav Mehta');
    // Only family members with a phone number can be reached.
    expect(alert.notifiedFamily, ['Priya Mehta', 'Lata Mehta']);
    expect(alert.history.map((e) => e.title), ['Alert raised', 'Security alerted', 'Family alerted']);

    for (final guard in [guardId, 'usr_grd_suresh']) {
      final latest = backend.notificationsFor(guard).first;
      expect(latest.type, NotificationType.emergencyAlert, reason: 'guard $guard');
      expect(latest.referenceId, alert.id);
      expect(latest.title, 'Medical emergency at A-1204');
    }
  });

  test('a flat can have only one open alert at a time', () async {
    await residentRaises();
    await expectLater(residentRaises(category: AlertCategory.fire), throwsA(isA<ConflictException>()));
  });

  test('notes longer than the limit are rejected', () async {
    await expectLater(
      residentRaises(note: 'x' * (alertNoteMaxLength + 1)),
      throwsA(isA<ValidationException>().having((e) => e.fieldErrors.keys, 'fields', contains('note'))),
    );
  });

  test('security acknowledges, responds and resolves; the flat hears about each step', () async {
    final raised = await residentRaises();
    signInAs(guardId);

    final acknowledged = await alerts.acknowledge(raised.id);
    expect(acknowledged.status, AlertStatus.acknowledged);
    expect(acknowledged.acknowledgedBy, 'Ramesh Yadav');
    expect(acknowledged.acknowledgedByMobile, '9876500001');
    await expectLater(alerts.acknowledge(raised.id), throwsA(isA<ConflictException>()));

    expect((await alerts.markResponding(raised.id)).status, AlertStatus.responding);
    final resolved = await alerts.resolve(raised.id, note: 'Ambulance called');
    expect(resolved.status, AlertStatus.resolved);
    expect(resolved.closingNote, 'Ambulance called');
    expect(resolved.closedAt, isNotNull);

    final updates = backend.notificationsFor(residentId).where((n) => n.referenceId == raised.id).map((n) => n.type).toSet();
    expect(updates, {NotificationType.emergencyAlertUpdate});
    expect(backend.notificationsFor(residentId).where((n) => n.referenceId == raised.id), hasLength(3));

    signInAs(residentId);
    await expectLater(alerts.cancel(raised.id), throwsA(isA<ConflictException>()), reason: 'closed alerts stay closed');
  });

  test('responding to a raised alert acknowledges it first', () async {
    final raised = await residentRaises();
    signInAs(guardId);
    final responding = await alerts.markResponding(raised.id);
    expect(responding.status, AlertStatus.responding);
    expect(responding.acknowledgedBy, 'Ramesh Yadav');
    expect(responding.history.map((e) => e.title), containsAllInOrder(['Seen by security', 'Security on the way']));
  });

  test('the resident can cancel an open alert and security is told to stand down', () async {
    final raised = await residentRaises();
    final cancelled = await alerts.cancel(raised.id, reason: 'False alarm');
    expect(cancelled.status, AlertStatus.cancelled);
    expect(cancelled.closingNote, 'False alarm');
    final latest = backend.notificationsFor(guardId).first;
    expect(latest.type, NotificationType.emergencyAlertUpdate);
    expect(latest.title, 'Alert at A-1204 cancelled');
  });

  test('roles and flats are enforced', () async {
    signInAs(guardId);
    await expectLater(
      alerts.raise(const NewEmergencyAlert(category: AlertCategory.fire, flatId: _residentFlatId)),
      throwsA(isA<ForbiddenException>()),
    );

    // Residents cannot see another flat's alert or act as security.
    signInAs(residentId);
    await expectLater(alerts.getAlert('alr_2001'), throwsA(isA<ForbiddenException>()));
    await expectLater(alerts.acknowledge('alr_2001'), throwsA(isA<ForbiddenException>()));
    await expectLater(
      alerts.raise(const NewEmergencyAlert(category: AlertCategory.fire, flatId: 'flat_C_201')),
      throwsA(isA<ForbiddenException>()),
    );
  });

  test('residents list only their flat; security lists the whole society', () async {
    signInAs(residentId);
    final mine = await alerts.getAlerts();
    expect(mine.items.map((a) => a.flat.id).toSet(), {_residentFlatId});
    expect(await alerts.getAlerts(activeOnly: true).then((p) => p.items), isEmpty);

    signInAs(guardId);
    final active = await alerts.getAlerts(activeOnly: true);
    expect(active.items.map((a) => a.id), ['alr_2001']);
  });

  test('with auto responses on, security acknowledges and heads over by itself', () async {
    final auto = MockBackend(latency: Duration.zero, autoResponseDelay: const Duration(milliseconds: 40));
    addTearDown(auto.dispose);
    auto.sessionUserId = residentId;
    final alert = await MockEmergencyAlertRepository(auto)
        .raise(const NewEmergencyAlert(category: AlertCategory.security, flatId: _residentFlatId));

    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(auto.alertById(alert.id).status, AlertStatus.acknowledged);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(auto.alertById(alert.id).status, AlertStatus.responding);
  });

  test('alert JSON from the backend is parsed', () {
    final alert = EmergencyAlertDto.fromJson({
      'id': 'alr_9',
      'category': 'LIFT_STUCK',
      'status': 'RESPONDING',
      'flat': {'id': 'flat_A_1204', 'tower': 'A', 'number': '1204'},
      'raisedBy': {'name': 'Aarav Mehta', 'mobile': '9876543210'},
      'raisedAt': '2026-11-21T10:15:00Z',
      'acknowledgedBy': {'name': 'Ramesh Yadav', 'mobile': '9876500001'},
      'notifiedFamily': ['Priya Mehta'],
    });
    expect(alert.category, AlertCategory.liftStuck);
    expect(alert.status, AlertStatus.responding);
    expect(alert.acknowledgedBy, 'Ramesh Yadav');
    expect(alert.notifiedFamily, ['Priya Mehta']);

    final body = EmergencyAlertDto.toJson(const NewEmergencyAlert(category: AlertCategory.liftStuck, flatId: 'f1', note: ' '));
    expect(body, {'category': 'LIFT_STUCK', 'flatId': 'f1'});
    expect(enumToWire(AlertCategory.liftStuck), 'LIFT_STUCK');
  });

  test('alert notifications open the role-specific alert screen and cannot be muted', () {
    expect(routeForNotification(NotificationType.emergencyAlert, 'a1', UserRole.guard), AppRoutes.guardAlert('a1'));
    expect(routeForNotification(NotificationType.emergencyAlertUpdate, 'a1', UserRole.resident), AppRoutes.residentAlert('a1'));
    final prefs = NotificationPreferences.defaults().toggle(NotificationType.emergencyAlert, false);
    expect(prefs.isEnabled(NotificationType.emergencyAlert), isTrue);
  });
}
