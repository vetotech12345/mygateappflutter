import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';

/// Longest time window a single pass can cover.
const kidPassMaxWindow = Duration(hours: 12);

/// A child may leave this long before the pass starts.
const kidPassEarlyExitGrace = Duration(minutes: 15);

/// Longest companion name / note.
const kidPassTextMaxLength = 80;

/// `active` covers both "starts later" and "valid now"; the backend moves an
/// unused pass to `expired` once its window ends.
enum KidPassStatus { active, exited, returned, cancelled, expired }

/// Permission from a parent for a child of the flat to leave the premises
/// during a time window. Security records the exit and the return, and the
/// flat is told about both.
@immutable
class KidExitPass {
  const KidExitPass({
    required this.id,
    required this.flat,
    required this.childMemberId,
    required this.childName,
    required this.validFrom,
    required this.validUntil,
    required this.status,
    required this.createdByName,
    required this.createdAt,
    this.createdByMobile,
    this.companion,
    this.note,
    this.exitAt,
    this.exitGate,
    this.exitRecordedBy,
    this.returnAt,
    this.returnRecordedBy,
    this.history = const [],
  });

  final String id;
  final FlatRef flat;

  /// Family member id of the child (see `features/family`).
  final String childMemberId;
  final String childName;
  final DateTime validFrom;
  final DateTime validUntil;
  final KidPassStatus status;
  final String createdByName;
  final String? createdByMobile;
  final DateTime createdAt;

  /// Who the child leaves with, or `null` when alone.
  final String? companion;

  /// e.g. "Cricket practice".
  final String? note;

  final DateTime? exitAt;
  final GateRef? exitGate;
  final String? exitRecordedBy;
  final DateTime? returnAt;
  final String? returnRecordedBy;
  final List<TimelineEvent> history;

  /// The child may leave now.
  bool canExitAt(DateTime time) =>
      status == KidPassStatus.active &&
      !time.isBefore(validFrom.subtract(kidPassEarlyExitGrace)) &&
      !time.isAfter(validUntil);

  /// Issued for later.
  bool startsLaterThan(DateTime time) => status == KidPassStatus.active && time.isBefore(validFrom.subtract(kidPassEarlyExitGrace));

  /// Out past the time the parents expected them back.
  bool isOverdueAt(DateTime time) => status == KidPassStatus.exited && time.isAfter(validUntil);

  /// Still needs attention at the gate.
  bool get isCurrent => status == KidPassStatus.active || status == KidPassStatus.exited;

  KidExitPass copyWith({
    KidPassStatus? status,
    DateTime? exitAt,
    GateRef? exitGate,
    String? exitRecordedBy,
    DateTime? returnAt,
    String? returnRecordedBy,
    List<TimelineEvent>? history,
  }) {
    return KidExitPass(
      id: id,
      flat: flat,
      childMemberId: childMemberId,
      childName: childName,
      validFrom: validFrom,
      validUntil: validUntil,
      status: status ?? this.status,
      createdByName: createdByName,
      createdByMobile: createdByMobile,
      createdAt: createdAt,
      companion: companion,
      note: note,
      exitAt: exitAt ?? this.exitAt,
      exitGate: exitGate ?? this.exitGate,
      exitRecordedBy: exitRecordedBy ?? this.exitRecordedBy,
      returnAt: returnAt ?? this.returnAt,
      returnRecordedBy: returnRecordedBy ?? this.returnRecordedBy,
      history: history ?? this.history,
    );
  }
}

@immutable
class NewKidExitPass {
  const NewKidExitPass({
    required this.flatId,
    required this.childMemberId,
    required this.validFrom,
    required this.validUntil,
    this.companion,
    this.note,
  });

  final String flatId;
  final String childMemberId;
  final DateTime validFrom;
  final DateTime validUntil;
  final String? companion;
  final String? note;
}

/// `current`: active or out right now. `past`: returned, cancelled, expired.
enum KidPassScope { current, past }

abstract interface class KidPassRepository {
  /// Residents see their flats' passes; security sees the society's.
  Future<Paginated<KidExitPass>> getPasses({required KidPassScope scope, int page = 0, int size = 20});
  Future<KidExitPass> getPass(String id);

  /// Resident.
  Future<KidExitPass> create(NewKidExitPass pass);
  Future<KidExitPass> cancel(String id);

  /// Security.
  Future<KidExitPass> markExit(String id);
  Future<KidExitPass> markReturn(String id);
}
