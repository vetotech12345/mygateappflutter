import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';

@immutable
class DomesticStaff {
  const DomesticStaff({
    required this.id,
    required this.name,
    required this.mobile,
    required this.categoryCode,
    required this.assignedFlats,
    required this.isInside,
    this.photoUrl,
    this.lastCheckInAt,
    this.lastCheckOutAt,
    this.workingSince,
    this.passNumber,
  });

  final String id;
  final String name;
  final String mobile;

  /// Configurable category code (e.g. `MAID`, `DRIVER`, `COOK`).
  final String categoryCode;
  final List<FlatRef> assignedFlats;

  /// Current attendance status.
  final bool isInside;
  final String? photoUrl;
  final DateTime? lastCheckInAt;
  final DateTime? lastCheckOutAt;
  final DateTime? workingSince;

  /// Society-issued staff pass number.
  final String? passNumber;

  DomesticStaff copyWith({bool? isInside, DateTime? lastCheckInAt, DateTime? lastCheckOutAt}) {
    return DomesticStaff(
      id: id,
      name: name,
      mobile: mobile,
      categoryCode: categoryCode,
      assignedFlats: assignedFlats,
      isInside: isInside ?? this.isInside,
      photoUrl: photoUrl,
      lastCheckInAt: lastCheckInAt ?? this.lastCheckInAt,
      lastCheckOutAt: lastCheckOutAt ?? this.lastCheckOutAt,
      workingSince: workingSince,
      passNumber: passNumber,
    );
  }
}

@immutable
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.categoryCode,
    required this.checkInAt,
    this.checkOutAt,
    this.gate,
    this.recordedBy,
  });

  final String id;
  final String staffId;
  final String staffName;
  final String categoryCode;
  final DateTime checkInAt;
  final DateTime? checkOutAt;
  final GateRef? gate;
  final String? recordedBy;

  bool get isOpen => checkOutAt == null;

  Duration get duration => (checkOutAt ?? DateTime.now()).difference(checkInAt);

  AttendanceRecord copyWith({DateTime? checkOutAt}) => AttendanceRecord(
        id: id,
        staffId: staffId,
        staffName: staffName,
        categoryCode: categoryCode,
        checkInAt: checkInAt,
        checkOutAt: checkOutAt ?? this.checkOutAt,
        gate: gate,
        recordedBy: recordedBy,
      );
}

enum StaffPresence { all, inside, outside }

@immutable
class StaffQuery {
  const StaffQuery({this.search, this.presence = StaffPresence.all, this.categoryCode, this.page = 0, this.size = 20});

  final String? search;
  final StaffPresence presence;
  final String? categoryCode;
  final int page;
  final int size;
}

abstract interface class DomesticHelpRepository {
  /// Residents get staff assigned to their flats; guards get the society list.
  Future<Paginated<DomesticStaff>> getStaff(StaffQuery query);
  Future<DomesticStaff> getStaffMember(String id);

  /// Attendance history, optionally for a single staff member.
  Future<Paginated<AttendanceRecord>> getAttendance({String? staffId, DateTime? from, int page = 0, int size = 20});

  /// Guard only; requires the staff-attendance permission.
  Future<DomesticStaff> checkIn(String staffId);
  Future<DomesticStaff> checkOut(String staffId);
}
