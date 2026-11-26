import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';

/// Most item lines one pass can list.
const gatePassMaxItems = 20;

/// Largest quantity of one item line.
const gatePassMaxQuantity = 99;

/// Longest time window a single pass can cover (a full shifting day).
const gatePassMaxWindow = Duration(hours: 24);

/// Security may let the items out this long before the pass starts.
const gatePassEarlyGrace = Duration(minutes: 30);

/// Why items are leaving the flat (`purpose`).
enum GatePassPurpose {
  shifting('Shifting out'),
  repair('Repair / service'),
  sale('Sold'),
  donation('Donation'),
  other('Other');

  const GatePassPurpose(this.label);

  final String label;
}

/// `active` covers "starts later" and "valid now". A pass is used once:
/// security either lets the items out (`exited`) or stops them (`rejected`).
enum GatePassStatus { active, exited, rejected, cancelled, expired }

@immutable
class GatePassItem {
  const GatePassItem({required this.name, this.quantity = 1});

  final String name;
  final int quantity;

  /// "2 × Carton box"
  String get label => quantity == 1 ? name : '$quantity × $name';
}

/// A resident's permission to take items out of the society. The person
/// carrying them shows the [code] at the gate.
@immutable
class GatePass {
  const GatePass({
    required this.id,
    required this.code,
    required this.flat,
    required this.purpose,
    required this.items,
    required this.carrierName,
    required this.validFrom,
    required this.validUntil,
    required this.status,
    required this.createdByName,
    required this.createdAt,
    this.carrierMobile,
    this.vehicleNumber,
    this.createdByMobile,
    this.checkedAt,
    this.checkedBy,
    this.gate,
    this.rejectionReason,
    this.history = const [],
  });

  final String id;

  /// 6 digits, unique among open passes.
  final String code;
  final FlatRef flat;
  final GatePassPurpose purpose;
  final List<GatePassItem> items;
  final String carrierName;
  final String? carrierMobile;
  final String? vehicleNumber;
  final DateTime validFrom;
  final DateTime validUntil;
  final GatePassStatus status;
  final String createdByName;
  final String? createdByMobile;
  final DateTime createdAt;

  /// When and by whom the items were let out or stopped.
  final DateTime? checkedAt;
  final String? checkedBy;
  final GateRef? gate;
  final String? rejectionReason;
  final List<TimelineEvent> history;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  bool canExitAt(DateTime time) =>
      status == GatePassStatus.active &&
      !time.isBefore(validFrom.subtract(gatePassEarlyGrace)) &&
      !time.isAfter(validUntil);

  bool startsLaterThan(DateTime time) => status == GatePassStatus.active && time.isBefore(validFrom.subtract(gatePassEarlyGrace));

  bool get isCurrent => status == GatePassStatus.active;

  GatePass copyWith({
    GatePassStatus? status,
    DateTime? checkedAt,
    String? checkedBy,
    GateRef? gate,
    String? rejectionReason,
    List<TimelineEvent>? history,
  }) {
    return GatePass(
      id: id,
      code: code,
      flat: flat,
      purpose: purpose,
      items: items,
      carrierName: carrierName,
      carrierMobile: carrierMobile,
      vehicleNumber: vehicleNumber,
      validFrom: validFrom,
      validUntil: validUntil,
      status: status ?? this.status,
      createdByName: createdByName,
      createdByMobile: createdByMobile,
      createdAt: createdAt,
      checkedAt: checkedAt ?? this.checkedAt,
      checkedBy: checkedBy ?? this.checkedBy,
      gate: gate ?? this.gate,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      history: history ?? this.history,
    );
  }
}

@immutable
class NewGatePass {
  const NewGatePass({
    required this.flatId,
    required this.purpose,
    required this.items,
    required this.carrierName,
    required this.validFrom,
    required this.validUntil,
    this.carrierMobile,
    this.vehicleNumber,
  });

  final String flatId;
  final GatePassPurpose purpose;
  final List<GatePassItem> items;
  final String carrierName;
  final String? carrierMobile;
  final String? vehicleNumber;
  final DateTime validFrom;
  final DateTime validUntil;
}

/// `current`: not used yet. `past`: let out, stopped, cancelled or expired.
enum GatePassScope { current, past }

abstract interface class GatePassRepository {
  /// Residents see their flats' passes; security sees the society's.
  Future<Paginated<GatePass>> getPasses({required GatePassScope scope, int page = 0, int size = 20});
  Future<GatePass> getPass(String id);

  /// Security: looks up a pass by the code the carrier shows.
  Future<GatePass> findByCode(String code);

  /// Resident.
  Future<GatePass> create(NewGatePass pass);
  Future<GatePass> cancel(String id);

  /// Security.
  Future<GatePass> allowExit(String id);
  Future<GatePass> reject(String id, {required String reason});
}
