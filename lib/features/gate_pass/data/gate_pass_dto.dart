import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/gate_pass.dart';

/// ```json
/// { "id": "gp_1", "code": "482913", "flat": {...}, "purpose": "SHIFTING",
///   "items": [ { "name": "Carton box", "quantity": 6 } ],
///   "carrier": { "name": "Raju Movers", "mobile": "98..." }, "vehicleNumber": "MH12AB1234",
///   "validFrom": "...", "validUntil": "...", "status": "ACTIVE",
///   "createdBy": { "name": "Aarav Mehta", "mobile": "98..." }, "createdAt": "...",
///   "checkedAt": null, "checkedBy": null, "gate": null, "rejectionReason": null, "history": [...] }
/// ```
abstract final class GatePassDto {
  static GatePass fromJson(Map<String, dynamic> json) {
    final carrier = json.optObject('carrier') ?? const {};
    final createdBy = json.optObject('createdBy') ?? const {};
    final gate = json.optObject('gate');
    return GatePass(
      id: json.reqString('id'),
      code: json.optString('code') ?? '',
      flat: FlatRef.fromJson(json.reqObject('flat')),
      purpose: enumFromWire(GatePassPurpose.values, json.optString('purpose'), GatePassPurpose.other),
      items: json
          .objectList('items')
          .map((i) => GatePassItem(name: i.reqString('name'), quantity: i.intOr('quantity', 1)))
          .toList(),
      carrierName: carrier.optString('name') ?? 'Not given',
      carrierMobile: carrier.optString('mobile'),
      vehicleNumber: json.optString('vehicleNumber'),
      validFrom: json.reqDate('validFrom'),
      validUntil: json.reqDate('validUntil'),
      status: enumFromWire(GatePassStatus.values, json.optString('status'), GatePassStatus.active),
      createdByName: createdBy.optString('name') ?? 'Resident',
      createdByMobile: createdBy.optString('mobile'),
      createdAt: json.optDate('createdAt') ?? json.reqDate('validFrom'),
      checkedAt: json.optDate('checkedAt'),
      checkedBy: json.optString('checkedBy'),
      gate: gate == null ? null : GateRef.fromJson(gate),
      rejectionReason: json.optString('rejectionReason'),
      history: json.objectList('history').map(TimelineEvent.fromJson).toList(),
    );
  }

  static Map<String, dynamic> toJson(NewGatePass pass) => {
        'flatId': pass.flatId,
        'purpose': enumToWire(pass.purpose),
        'items': [
          for (final item in pass.items) {'name': item.name.trim(), 'quantity': item.quantity},
        ],
        'carrier': {
          'name': pass.carrierName.trim(),
          if (pass.carrierMobile != null && pass.carrierMobile!.isNotEmpty) 'mobile': pass.carrierMobile,
        },
        if (pass.vehicleNumber != null && pass.vehicleNumber!.trim().isNotEmpty) 'vehicleNumber': pass.vehicleNumber!.trim(),
        'validFrom': pass.validFrom.toUtc().toIso8601String(),
        'validUntil': pass.validUntil.toUtc().toIso8601String(),
      };
}
