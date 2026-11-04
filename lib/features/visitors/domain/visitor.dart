import 'package:flutter/foundation.dart';

import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';

enum VisitorStatus {
  /// Waiting for a resident to approve or reject.
  pending,
  approved,
  rejected,

  /// Invited in advance by a resident; valid within a time window.
  preApproved,
  checkedIn,
  checkedOut,
  cancelled,
  expired;

  bool get canMarkEntry => this == approved || this == preApproved;
  bool get isInside => this == checkedIn;
  bool get isFinal => this == rejected || this == checkedOut || this == cancelled || this == expired;
}

@immutable
class Visitor {
  const Visitor({
    required this.id,
    required this.name,
    required this.mobile,
    required this.typeCode,
    required this.flat,
    required this.purpose,
    required this.requestedAt,
    required this.status,
    this.photoUrl,
    this.gate,
    this.decidedAt,
    this.decidedBy,
    this.rejectionReason,
    this.entryAt,
    this.exitAt,
    this.vehicleNumber,
    this.createdBy,
    this.passCode,
    this.validFrom,
    this.validUntil,
    this.guestCount = 1,
    this.history = const [],
  });

  final String id;
  final String name;
  final String mobile;

  /// Configurable visitor type code (e.g. `GUEST`, `SERVICE`, `CAB`).
  final String typeCode;
  final FlatRef flat;
  final String purpose;
  final DateTime requestedAt;
  final VisitorStatus status;
  final String? photoUrl;
  final GateRef? gate;
  final DateTime? decidedAt;
  final String? decidedBy;
  final String? rejectionReason;
  final DateTime? entryAt;
  final DateTime? exitAt;
  final String? vehicleNumber;

  /// Guard or resident who created the record.
  final String? createdBy;

  /// Invite code for pre-approved visitors.
  final String? passCode;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final int guestCount;
  final List<TimelineEvent> history;

  bool get isInvite => passCode != null;

  bool isPassValidAt(DateTime time) {
    if (status != VisitorStatus.preApproved) return false;
    final from = validFrom;
    final until = validUntil;
    if (from != null && time.isBefore(from)) return false;
    if (until != null && time.isAfter(until)) return false;
    return true;
  }

  Duration? get timeInside {
    final entry = entryAt;
    if (entry == null) return null;
    return (exitAt ?? DateTime.now()).difference(entry);
  }

  Visitor copyWith({
    VisitorStatus? status,
    DateTime? decidedAt,
    String? decidedBy,
    String? rejectionReason,
    DateTime? entryAt,
    DateTime? exitAt,
    List<TimelineEvent>? history,
  }) {
    return Visitor(
      id: id,
      name: name,
      mobile: mobile,
      typeCode: typeCode,
      flat: flat,
      purpose: purpose,
      requestedAt: requestedAt,
      status: status ?? this.status,
      photoUrl: photoUrl,
      gate: gate,
      decidedAt: decidedAt ?? this.decidedAt,
      decidedBy: decidedBy ?? this.decidedBy,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      entryAt: entryAt ?? this.entryAt,
      exitAt: exitAt ?? this.exitAt,
      vehicleNumber: vehicleNumber,
      createdBy: createdBy,
      passCode: passCode,
      validFrom: validFrom,
      validUntil: validUntil,
      guestCount: guestCount,
      history: history ?? this.history,
    );
  }
}
