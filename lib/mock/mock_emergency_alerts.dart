// DEVELOPMENT ONLY. Emergency alert rules of the mock backend: who is
// alerted, the status state machine and simulated security responses.

import 'dart:math';

import '../core/errors/app_exception.dart';
import '../core/utils/json_reader.dart';
import '../features/alerts/domain/emergency_alert.dart';
import '../features/auth/domain/app_user.dart';
import '../features/notifications/domain/app_notification.dart';
import '../shared/models/society_refs.dart';
import '../shared/models/timeline_event.dart';
import 'mock_backend.dart';
import 'mock_family.dart';

void seedEmergencyAlerts(MockBackend b) {
  final now = b.now;
  FlatRef flat(String tower, String number) => b.flats.firstWhere((f) => f.tower == tower && f.number == number);
  TimelineEvent ev(String title, DateTime at, {String? actor, String? description, AlertStatus? status}) => TimelineEvent(
        title: title,
        at: at,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );

  // Waiting at the gate right now, so the guard demo opens on a live alert.
  final liveAt = now.subtract(const Duration(minutes: 2));
  final c201 = flat('C', '201');
  b.emergencyAlerts.add(EmergencyAlert(
    id: 'alr_2001',
    category: AlertCategory.liftStuck,
    flat: c201,
    raisedByName: 'Neha Kulkarni',
    raisedByMobile: '9822001144',
    raisedAt: liveAt,
    status: AlertStatus.raised,
    note: 'Lift stuck between floors 5 and 6, two people inside.',
    history: [
      ev('Alert raised', liveAt, actor: 'Neha Kulkarni', status: AlertStatus.raised),
      ev('Security alerted', liveAt, description: 'All gates'),
    ],
  ));

  // A closed alert in the resident's history.
  final pastAt = now.subtract(const Duration(days: 6, hours: 3));
  final a1204 = flat('A', '1204');
  b.emergencyAlerts.add(EmergencyAlert(
    id: 'alr_1001',
    category: AlertCategory.medical,
    flat: a1204,
    raisedByName: 'Aarav Mehta',
    raisedByMobile: '9876543210',
    raisedAt: pastAt,
    status: AlertStatus.resolved,
    note: 'Mother feeling dizzy, need help to get her to the car.',
    acknowledgedBy: 'Ramesh Yadav',
    acknowledgedByMobile: '9876500001',
    acknowledgedAt: pastAt.add(const Duration(seconds: 40)),
    closedAt: pastAt.add(const Duration(minutes: 12)),
    closingNote: 'Helped the family to the car. Ambulance not needed.',
    notifiedFamily: const ['Priya Mehta', 'Lata Mehta'],
    history: [
      ev('Alert raised', pastAt, actor: 'Aarav Mehta', status: AlertStatus.raised),
      ev('Security alerted', pastAt, description: 'All gates'),
      ev('Family alerted', pastAt, description: 'Priya Mehta, Lata Mehta'),
      ev('Seen by security', pastAt.add(const Duration(seconds: 40)), actor: 'Ramesh Yadav', status: AlertStatus.acknowledged),
      ev('Security on the way', pastAt.add(const Duration(minutes: 1)), actor: 'Ramesh Yadav', status: AlertStatus.responding),
      ev(
        'Resolved',
        pastAt.add(const Duration(minutes: 12)),
        actor: 'Ramesh Yadav',
        description: 'Helped the family to the car. Ambulance not needed.',
        status: AlertStatus.resolved,
      ),
    ],
  ));
}

extension MockEmergencyAlerts on MockBackend {
  static final _random = Random();

  EmergencyAlert alertById(String id) {
    for (final alert in emergencyAlerts) {
      if (alert.id == id) return alert;
    }
    throw const NotFoundException('This alert no longer exists.');
  }

  /// Security sees every alert in the society; residents see their flats'.
  bool canSeeAlert(AppUser user, EmergencyAlert alert) =>
      user.role == UserRole.guard || (user.resident?.flats.contains(alert.flat) ?? false);

  List<EmergencyAlert> alertsVisibleTo(AppUser user, {bool activeOnly = false}) {
    return emergencyAlerts.where((a) => canSeeAlert(user, a) && (!activeOnly || a.isOpen)).toList()
      ..sort((a, b) => b.raisedAt.compareTo(a.raisedAt));
  }

  EmergencyAlert? openAlertForFlat(FlatRef flat) => emergencyAlerts.where((a) => a.flat == flat && a.isOpen).firstOrNull;

  /// Raises an alert for [flat]: security at every gate and the flat's other
  /// residents are alerted. With [simulateSecurity] (and auto responses
  /// enabled) a guard acknowledges and heads over a few seconds later.
  EmergencyAlert raiseAlert({
    required FlatRef flat,
    required AlertCategory category,
    required String raisedByName,
    String? raisedById,
    String? raisedByMobile,
    String? note,
    bool simulateSecurity = true,
  }) {
    final existing = openAlertForFlat(flat);
    if (existing != null) {
      throw const ConflictException('An alert from your flat is already active. Security is handling it.');
    }
    final trimmedNote = note?.trim();
    if (trimmedNote != null && trimmedNote.length > alertNoteMaxLength) {
      throw const ValidationException('Please check the highlighted fields.', {'note': 'Keep the note under $alertNoteMaxLength characters'});
    }

    final otherResidents = residentsOfFlat(flat).where((a) => a.user.id != raisedById).toList();
    // Members with app access are among otherResidents and also get a push.
    final familyNames = emergencyContactsOf(flat, exceptUserId: raisedById);

    final at = now;
    final alert = EmergencyAlert(
      id: nextId('alr'),
      category: category,
      flat: flat,
      raisedByName: raisedByName,
      raisedByMobile: raisedByMobile,
      raisedAt: at,
      status: AlertStatus.raised,
      note: (trimmedNote?.isEmpty ?? true) ? null : trimmedNote,
      notifiedFamily: familyNames,
      history: [
        TimelineEvent(title: 'Alert raised', at: at, actor: raisedByName, status: enumToWire(AlertStatus.raised)),
        TimelineEvent(title: 'Security alerted', at: at, description: 'All gates'),
        if (familyNames.isNotEmpty) TimelineEvent(title: 'Family alerted', at: at, description: familyNames.join(', ')),
      ],
    );
    emergencyAlerts.insert(0, alert);

    final title = '${category.label} emergency at ${flat.label}';
    final body = '$raisedByName: ${alert.note ?? 'Needs help right now.'}';
    for (final guard in guardsAtGate(null)) {
      notify(guard.user.id, type: NotificationType.emergencyAlert, title: title, body: body, referenceId: alert.id);
    }
    for (final resident in otherResidents) {
      notify(resident.user.id, type: NotificationType.emergencyAlert, title: title, body: body, referenceId: alert.id);
    }

    final delay = autoResponseDelay;
    if (simulateSecurity && delay != null) {
      final responder = _dutyGuard();
      if (responder != null) {
        schedule(delay ~/ 2, () {
          if (alertById(alert.id).status == AlertStatus.raised) acknowledgeAlert(alert.id, guard: responder);
        });
        schedule(delay, () {
          if (alertById(alert.id).status == AlertStatus.acknowledged) respondToAlert(alert.id, guard: responder);
        });
      }
    }
    return alert;
  }

  EmergencyAlert acknowledgeAlert(String id, {required AppUser guard}) {
    final alert = alertById(id);
    if (!alert.isOpen) throw const ConflictException('This alert is already closed.');
    if (alert.status != AlertStatus.raised) {
      throw ConflictException('${alert.acknowledgedBy ?? 'Another guard'} has already taken this alert.');
    }
    return _update(
      alert.copyWith(
        status: AlertStatus.acknowledged,
        acknowledgedBy: guard.displayName,
        acknowledgedByMobile: guard.mobile,
        acknowledgedAt: now,
      ),
      event: 'Seen by security',
      actor: guard.displayName,
      notifyTitle: '${guard.displayName} has seen your alert',
      notifyBody: 'Security is responding to the ${alert.category.label.toLowerCase()} alert at ${alert.flat.label}.',
    );
  }

  /// Marks security as on the way. A raised alert is acknowledged first.
  EmergencyAlert respondToAlert(String id, {required AppUser guard}) {
    var alert = alertById(id);
    if (!alert.isOpen) throw const ConflictException('This alert is already closed.');
    if (alert.status == AlertStatus.responding) throw const ConflictException('Security is already on the way.');
    if (alert.status == AlertStatus.raised) alert = acknowledgeAlert(id, guard: guard);
    return _update(
      alert.copyWith(status: AlertStatus.responding),
      event: 'Security on the way',
      actor: guard.displayName,
      notifyTitle: 'Security is on the way to ${alert.flat.label}',
      notifyBody: '${guard.displayName} is heading to your flat.',
    );
  }

  EmergencyAlert resolveAlert(String id, {required AppUser guard, String? note}) {
    final alert = alertById(id);
    if (!alert.isOpen) throw const ConflictException('This alert is already closed.');
    final trimmed = note?.trim();
    final closingNote = (trimmed?.isEmpty ?? true) ? null : trimmed;
    return _update(
      alert.copyWith(
        status: AlertStatus.resolved,
        acknowledgedBy: alert.acknowledgedBy ?? guard.displayName,
        acknowledgedByMobile: alert.acknowledgedByMobile ?? guard.mobile,
        acknowledgedAt: alert.acknowledgedAt ?? now,
        closedAt: now,
        closingNote: closingNote,
      ),
      event: 'Resolved',
      actor: guard.displayName,
      description: closingNote,
      notifyTitle: 'Alert at ${alert.flat.label} resolved',
      notifyBody: closingNote ?? '${guard.displayName} closed the ${alert.category.label.toLowerCase()} alert.',
    );
  }

  /// The resident withdraws the alert (false alarm). Security is told to
  /// stand down.
  EmergencyAlert cancelAlert(String id, {required String actor, String? reason}) {
    final alert = alertById(id);
    if (!alert.isOpen) throw const ConflictException('This alert is already closed.');
    final trimmed = reason?.trim();
    final closingNote = (trimmed?.isEmpty ?? true) ? null : trimmed;
    final updated = _update(
      alert.copyWith(status: AlertStatus.cancelled, closedAt: now, closingNote: closingNote),
      event: 'Cancelled by resident',
      actor: actor,
      description: closingNote,
    );
    for (final guard in guardsAtGate(null)) {
      notify(
        guard.user.id,
        type: NotificationType.emergencyAlertUpdate,
        title: 'Alert at ${alert.flat.label} cancelled',
        body: closingNote ?? 'The resident says it was a false alarm. No action needed.',
        referenceId: alert.id,
      );
    }
    return updated;
  }

  // ------------------------------------------------------------- simulators

  /// A resident of a flat without a demo account raises an alert, so the
  /// guard can try the full-screen alert on one device.
  EmergencyAlert simulateEmergencyAlert() {
    const names = ['Kiran Desai', 'Meera Nair', 'Sameer Joshi', 'Pooja Iyer'];
    const notes = <AlertCategory, String>{
      AlertCategory.medical: 'Elderly parent has fallen, please send help.',
      AlertCategory.fire: 'Smoke coming from the kitchen of the flat below.',
      AlertCategory.security: 'Unknown person trying the door handles on our floor.',
      AlertCategory.liftStuck: 'Lift stopped between floors with my child inside.',
    };
    final candidates = flats.where((f) => residentsOfFlat(f).isEmpty && openAlertForFlat(f) == null).toList();
    if (candidates.isEmpty) throw const ConflictException('Every flat already has an active alert.');
    final flat = candidates[_random.nextInt(candidates.length)];
    final category = notes.keys.elementAt(_random.nextInt(notes.length));
    return raiseAlert(
      flat: flat,
      category: category,
      raisedByName: names[_random.nextInt(names.length)],
      raisedByMobile: '98${10000000 + _random.nextInt(89999999)}',
      note: notes[category],
      simulateSecurity: false,
    );
  }

  /// Security closes the open alert of [flat].
  EmergencyAlert simulateSecurityResolves(FlatRef flat) {
    final alert = openAlertForFlat(flat);
    if (alert == null) throw const ConflictException('Your flat has no active alert. Raise one first.');
    final guard = _dutyGuard();
    if (guard == null) throw const ConflictException('No security staff account is available.');
    return resolveAlert(alert.id, guard: guard, note: 'Checked on the family. Everything is under control.');
  }

  // ---------------------------------------------------------------- helpers

  AppUser? _dutyGuard() {
    final guards = accounts.where((a) => a.user.role == UserRole.guard && a.user.isActive).map((a) => a.user).toList();
    return guards.where((g) => g.guard?.isOnDuty ?? false).firstOrNull ?? guards.firstOrNull;
  }

  /// Saves [updated] with a timeline event and tells the flat's residents.
  EmergencyAlert _update(
    EmergencyAlert updated, {
    required String event,
    required String actor,
    String? description,
    String? notifyTitle,
    String? notifyBody,
  }) {
    final saved = updated.copyWith(
      history: [
        ...updated.history,
        TimelineEvent(title: event, at: now, actor: actor, description: description, status: enumToWire(updated.status)),
      ],
    );
    emergencyAlerts[emergencyAlerts.indexWhere((a) => a.id == saved.id)] = saved;
    if (notifyTitle != null) {
      for (final resident in residentsOfFlat(saved.flat)) {
        notify(
          resident.user.id,
          type: NotificationType.emergencyAlertUpdate,
          title: notifyTitle,
          body: notifyBody ?? '',
          referenceId: saved.id,
        );
      }
    }
    return saved;
  }
}
