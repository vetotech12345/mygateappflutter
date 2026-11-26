import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import 'visitor.dart';

/// Which slice of visitors to load. The backend scopes results to the caller:
/// residents only get visitors for their flats, guards get their gate/society.
enum VisitorScope {
  /// Awaiting a resident decision.
  pending,

  /// Approved or pre-approved and not yet inside.
  expected,

  /// Currently inside the premises.
  inside,

  /// Everything, newest first.
  history,
}

@immutable
class VisitorQuery {
  const VisitorQuery({
    required this.scope,
    this.search,
    this.status,
    this.from,
    this.typeCode,
    this.page = 0,
    this.size = 20,
  });

  final VisitorScope scope;
  final String? search;
  final VisitorStatus? status;
  final DateTime? from;

  /// Only visitors of this type (e.g. `SERVICE`), or all when `null`.
  final String? typeCode;
  final int page;
  final int size;
}

/// Gate request created by a guard.
@immutable
class NewVisitorRequest {
  const NewVisitorRequest({
    required this.name,
    required this.mobile,
    required this.typeCode,
    required this.flatId,
    required this.purpose,
    this.photoPath,
    this.vehicleNumber,
  });

  final String name;
  final String mobile;
  final String typeCode;
  final String flatId;
  final String purpose;
  final String? photoPath;
  final String? vehicleNumber;
}

/// Invitation / pre-approval created by a resident.
@immutable
class VisitorInvite {
  const VisitorInvite({
    required this.name,
    required this.mobile,
    required this.typeCode,
    required this.flatId,
    required this.purpose,
    required this.validFrom,
    required this.validUntil,
    this.guestCount = 1,
    this.vehicleNumber,
  });

  final String name;
  final String mobile;
  final String typeCode;
  final String flatId;
  final String purpose;
  final DateTime validFrom;
  final DateTime validUntil;
  final int guestCount;
  final String? vehicleNumber;
}

abstract interface class VisitorRepository {
  Future<Paginated<Visitor>> getVisitors(VisitorQuery query);
  Future<Visitor> getVisitor(String id);

  /// Guard: registers a visitor at the gate. Backend validates the guard's
  /// society and gate and notifies the resident.
  Future<Visitor> createRequest(NewVisitorRequest request);

  /// Resident: pre-approves a visitor. Validity rules are enforced server-side.
  Future<Visitor> invite(VisitorInvite invite);

  Future<Visitor> approve(String id);
  Future<Visitor> reject(String id, {String? reason});

  /// Guard cancels a pending request, or resident cancels an invite.
  Future<Visitor> cancel(String id);

  Future<Visitor> markEntry(String id);
  Future<Visitor> markExit(String id);

  /// Guard: looks up a pre-approved visitor by invite code.
  Future<Visitor> verifyPassCode(String code);
}
