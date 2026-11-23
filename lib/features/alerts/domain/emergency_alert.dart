import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';

/// Longest note a resident can attach to an alert.
const alertNoteMaxLength = 200;

/// Kind of emergency a resident reports (`category` on the wire).
enum AlertCategory {
  medical('Medical'),
  fire('Fire'),
  security('Security threat'),
  liftStuck('Lift stuck'),
  animal('Animal / pest'),
  other('Other emergency');

  const AlertCategory(this.label);

  final String label;
}

/// Lifecycle of an alert. Only security staff move it forward; the resident
/// who raised it (or anyone in the flat) can cancel it while it is open.
enum AlertStatus {
  raised,
  acknowledged,
  responding,
  resolved,
  cancelled;

  bool get isOpen => this == raised || this == acknowledged || this == responding;
}

@immutable
class EmergencyAlert {
  const EmergencyAlert({
    required this.id,
    required this.category,
    required this.flat,
    required this.raisedByName,
    required this.raisedAt,
    required this.status,
    this.raisedByMobile,
    this.note,
    this.acknowledgedBy,
    this.acknowledgedByMobile,
    this.acknowledgedAt,
    this.closedAt,
    this.closingNote,
    this.notifiedFamily = const [],
    this.history = const [],
  });

  final String id;
  final AlertCategory category;
  final FlatRef flat;
  final String raisedByName;
  final String? raisedByMobile;
  final DateTime raisedAt;
  final AlertStatus status;

  /// Optional details typed by the resident ("Papa fainted").
  final String? note;

  /// Guard who took responsibility, once acknowledged.
  final String? acknowledgedBy;
  final String? acknowledgedByMobile;
  final DateTime? acknowledgedAt;

  /// When it was resolved or cancelled.
  final DateTime? closedAt;

  /// Resolution note (guard) or cancellation reason (resident).
  final String? closingNote;

  /// Names of family members the backend alerted besides the gate.
  final List<String> notifiedFamily;
  final List<TimelineEvent> history;

  bool get isOpen => status.isOpen;

  EmergencyAlert copyWith({
    AlertStatus? status,
    String? acknowledgedBy,
    String? acknowledgedByMobile,
    DateTime? acknowledgedAt,
    DateTime? closedAt,
    String? closingNote,
    List<TimelineEvent>? history,
  }) {
    return EmergencyAlert(
      id: id,
      category: category,
      flat: flat,
      raisedByName: raisedByName,
      raisedByMobile: raisedByMobile,
      raisedAt: raisedAt,
      status: status ?? this.status,
      note: note,
      acknowledgedBy: acknowledgedBy ?? this.acknowledgedBy,
      acknowledgedByMobile: acknowledgedByMobile ?? this.acknowledgedByMobile,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      closedAt: closedAt ?? this.closedAt,
      closingNote: closingNote ?? this.closingNote,
      notifiedFamily: notifiedFamily,
      history: history ?? this.history,
    );
  }
}

@immutable
class NewEmergencyAlert {
  const NewEmergencyAlert({required this.category, required this.flatId, this.note});

  final AlertCategory category;
  final String flatId;
  final String? note;
}

abstract interface class EmergencyAlertRepository {
  /// Residents see alerts of their own flats; security sees the society's.
  Future<Paginated<EmergencyAlert>> getAlerts({bool activeOnly = false, int page = 0, int size = 20});
  Future<EmergencyAlert> getAlert(String id);

  /// Resident: raises an alert for one of their flats.
  Future<EmergencyAlert> raise(NewEmergencyAlert alert);

  /// Resident: withdraws an open alert (false alarm).
  Future<EmergencyAlert> cancel(String id, {String? reason});

  /// Security: "I have seen it".
  Future<EmergencyAlert> acknowledge(String id);

  /// Security: "I am on my way".
  Future<EmergencyAlert> markResponding(String id);

  /// Security: closes the alert.
  Future<EmergencyAlert> resolve(String id, {String? note});
}
