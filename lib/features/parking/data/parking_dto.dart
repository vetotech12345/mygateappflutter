import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/domain/vehicle_number.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../../visitors/domain/visitor.dart';
import '../domain/guard_parking.dart';
import '../domain/parking_common.dart';
import '../domain/parking_models.dart';
import 'parking_json.dart';

/// JSON mapping for the proposed parking API. Field names and enum values are
/// specified in docs/PARKING_API_REQUIREMENTS.md; adjust here if the backend
/// contract changes.
abstract final class ParkingDto {
  // ------------------------------------------------------------- config

  static ParkingConfig config(Map<String, dynamic> json) => ParkingConfig(
        areas: json.objectList('areas').map(area).toList(),
        rules: json.stringList('rules'),
        visitorParkingEnabled: json.boolOr('visitorParkingEnabled', true),
        paidParkingEnabled: json.boolOr('paidParkingEnabled', false),
        onlinePaymentEnabled: json.boolOr('onlinePaymentEnabled', false),
        visitorParkingAutoApprove: json.boolOr('visitorParkingAutoApprove', false),
        maxVisitorParkingHours: json.intOr('maxVisitorParkingHours', 12),
        maxVehiclesPerFlat: json.intOr('maxVehiclesPerFlat', 4),
        maxTemporaryPermitDays: json.intOr('maxTemporaryPermitDays', 30),
        vehicleNumberFormat:
            enumFromWire(VehicleNumberFormat.values, json.optString('vehicleNumberFormat'), VehicleNumberFormat.india),
      );

  static ParkingArea area(Map<String, dynamic> json) => ParkingArea(
        id: json.reqString('id'),
        code: json.optString('code'),
        name: json.reqString('name'),
        level: json.optString('level'),
        usage: enumFromWire(ParkingUsage.values, json.optString('usage'), ParkingUsage.common),
        vehicleTypes: json.vehicleTypes('vehicleTypes'),
        totalSlots: json.intOr('totalSlots', 0),
        availableSlots: json.intOr('availableSlots', 0),
        isReserved: json.boolOr('reserved', false),
        notes: json.optString('notes'),
      );

  static ParkingSlot slot(Map<String, dynamic> json) => ParkingSlot(
        id: json.reqString('id'),
        number: json.reqString('number'),
        area: json.optAreaRef('area') ?? const ParkingAreaRef(id: '', name: 'Parking'),
        usage: enumFromWire(ParkingUsage.values, json.optString('usage'), ParkingUsage.common),
        status: enumFromWire(ParkingSlotStatus.values, json.optString('status'), ParkingSlotStatus.blocked),
        vehicleTypes: json.vehicleTypes('vehicleTypes'),
        occupiedBy: json.optString('occupiedBy'),
      );

  // ------------------------------------------------- allocations / permits

  static ParkingAllocation allocation(Map<String, dynamic> json) => ParkingAllocation(
        id: json.reqString('id'),
        slot: ParkingJson.slotRef(json.reqObject('slot')),
        type: enumFromWire(AllocationType.values, json.optString('allocationType'), AllocationType.permanent),
        status: enumFromWire(AllocationStatus.values, json.optString('status'), AllocationStatus.pending),
        flat: json.optFlat('flat'),
        vehicle: json.optVehicleRef('vehicle'),
        validFrom: json.optDate('validFrom'),
        validUntil: json.optDate('validUntil'),
      );

  static ParkingPermit permit(Map<String, dynamic> json) => ParkingPermit(
        id: json.reqString('id'),
        permitNumber: json.reqString('permitNumber'),
        type: enumFromWire(PermitType.values, json.optString('type'), PermitType.temporary),
        status: enumFromWire(PermitStatus.values, json.optString('status'), PermitStatus.suspended),
        holderName: json.optString('holderName') ?? '',
        vehicleNumber: VehicleNumber.normalize(json.reqString('vehicleNumber')),
        vehicleType: json.optVehicleType('vehicleType'),
        flat: json.optFlat('flat'),
        slot: json.optSlotRef('slot'),
        area: json.optAreaRef('area'),
        validFrom: json.reqDate('validFrom'),
        validUntil: json.optDate('validUntil'),
        issuedBy: json.optString('issuedBy'),
        conditions: json.stringList('conditions'),
      );

  // ------------------------------------------------------------ requests

  static ParkingRequest request(Map<String, dynamic> json) {
    final visitor = json.optObject('visitor');
    final rateJson = json.optObject('rate');
    final quoteJson = json.optObject('quote');
    final number = json.optString('vehicleNumber');
    return ParkingRequest(
      id: json.reqString('id'),
      referenceNumber: json.optString('referenceNumber') ?? json.reqString('id'),
      type: enumFromWire(ParkingRequestType.values, json.optString('type'), ParkingRequestType.additionalSlot),
      status: enumFromWire(ParkingRequestStatus.values, json.optString('status'), ParkingRequestStatus.pending),
      flat: FlatRef.fromJson(json.reqObject('flat')),
      createdAt: json.reqDate('createdAt'),
      vehicle: json.optVehicleRef('vehicle'),
      vehicleNumber: number == null ? null : VehicleNumber.normalize(number),
      vehicleType: json.optVehicleType('vehicleType'),
      preferredArea: json.optAreaRef('preferredArea'),
      rate: rateJson == null ? null : rate(rateJson),
      validFrom: json.optDate('validFrom'),
      validUntil: json.optDate('validUntil'),
      reason: json.optString('reason'),
      decidedAt: json.optDate('decidedAt'),
      decidedBy: json.optString('decidedBy'),
      decisionRemarks: json.optString('decisionRemarks'),
      assignedSlot: json.optSlotRef('assignedSlot'),
      permit: json.optPermitRef('permit'),
      visitor: visitor == null
          ? null
          : VisitorParkingDetails(
              visitorId: visitor.optString('visitorId'),
              name: visitor.optString('name') ?? 'Visitor',
              mobile: visitor.optString('mobile'),
              purpose: visitor.optString('purpose'),
              expectedArrival: visitor.reqDate('expectedArrival'),
              expectedDeparture: visitor.reqDate('expectedDeparture'),
            ),
      quote: quoteJson == null ? null : quote(quoteJson),
    );
  }

  static Map<String, dynamic> newRequestToJson(NewParkingRequest request) => {
        'type': enumToWire(request.type),
        'flatId': request.flatId,
        'vehicleId': request.vehicleId,
        'vehicleNumber': request.vehicleNumber == null ? null : VehicleNumber.normalize(request.vehicleNumber),
        'vehicleType': request.vehicleType == null ? null : enumToWire(request.vehicleType!),
        'preferredAreaId': request.preferredAreaId,
        'rateId': request.rateId,
        'validFrom': ParkingJson.date(request.validFrom),
        'validUntil': ParkingJson.date(request.validUntil),
        'reason': request.reason.trim(),
      };

  static Map<String, dynamic> visitorRequestToJson(NewVisitorParkingRequest request) => {
        'flatId': request.flatId,
        'visitorId': request.visitorId,
        'visitorName': request.visitorName.trim(),
        'visitorMobile': request.visitorMobile,
        'vehicleNumber': VehicleNumber.normalize(request.vehicleNumber),
        'vehicleType': enumToWire(request.vehicleType),
        'expectedArrival': ParkingJson.date(request.expectedArrival),
        'expectedDeparture': ParkingJson.date(request.expectedDeparture),
        'purpose': request.purpose.trim(),
        'parkingType': enumToWire(request.parkingType),
        'rateId': request.rateId,
      };

  static Map<String, dynamic> requestQuery(ParkingRequestQuery query) => {
        'status': query.status == null ? null : enumToWire(query.status!),
        'type': query.type == null ? null : enumToWire(query.type!),
        'page': query.page,
        'size': query.size,
      };

  // -------------------------------------------------------- availability

  static ParkingAvailability availability(Map<String, dynamic> json) => ParkingAvailability(
        usage: enumFromWire(ParkingUsage.values, json.optString('usage'), ParkingUsage.visitor),
        vehicleType: json.optVehicleType('vehicleType') ?? VehicleType.car,
        from: json.reqDate('from'),
        until: json.reqDate('until'),
        availableSlots: json.intOr('availableSlots', 0),
        totalSlots: json.intOr('totalSlots', 0),
        areas: json
            .objectList('areas')
            .map((a) => AreaAvailability(
                  area: ParkingJson.areaRef(a.reqObject('area')),
                  available: a.intOr('available', 0),
                  total: a.intOr('total', 0),
                ))
            .toList(),
        nextAvailableAt: json.optDate('nextAvailableAt'),
        paidAlternativeAvailable: json.boolOr('paidAlternativeAvailable', false),
      );

  // ------------------------------------------------------ rates & quotes

  static ParkingRate rate(Map<String, dynamic> json) => ParkingRate(
        id: json.reqString('id'),
        code: json.optString('code'),
        name: json.reqString('name'),
        billingUnit: enumFromWire(BillingUnit.values, json.optString('billingUnit'), BillingUnit.hourly),
        vehicleType: json.optVehicleType('vehicleType'),
        appliesTo: enumFromWire(RateAppliesTo.values, json.optString('appliesTo'), RateAppliesTo.all),
        amount: json.moneyOrZero('amount'),
        freeMinutes: json.intOr('freeMinutes', 0),
        gracePeriodMinutes: json.intOr('gracePeriodMinutes', 0),
        maxPerDay: json.optMoney('maxPerDay'),
        description: json.optString('description'),
      );

  static List<QuoteLine> _lines(Map<String, dynamic> json) => json
      .objectList('lines')
      .map((l) => QuoteLine(label: l.optString('label') ?? '', amount: l.moneyOrZero('amount')))
      .toList();

  static ParkingQuote quote(Map<String, dynamic> json) {
    final rateJson = json.optObject('rate');
    final total = json.moneyOrZero('total');
    return ParkingQuote(
      id: json.reqString('id'),
      rate: rateJson == null ? null : rate(rateJson),
      sessionId: json.optString('sessionId'),
      from: json.reqDate('from'),
      until: json.reqDate('until'),
      billableMinutes: json.intOr('billableMinutes', 0),
      lines: _lines(json),
      subtotal: json.optMoney('subtotal') ?? total,
      tax: json.moneyOrZero('tax'),
      taxLabel: json.optString('taxLabel'),
      total: total,
      calculatedAt: json.optDate('calculatedAt') ?? DateTime.now(),
      expiresAt: json.optDate('expiresAt'),
    );
  }

  static Map<String, dynamic> quoteRequestToJson(QuoteRequest request) => request.sessionId != null
      ? {'sessionId': request.sessionId}
      : {
          'rateId': request.rateId,
          'vehicleType': request.vehicleType == null ? null : enumToWire(request.vehicleType!),
          'from': ParkingJson.date(request.from),
          'until': ParkingJson.date(request.until),
        };

  // ------------------------------------------------------------ sessions

  static ParkingSession session(Map<String, dynamic> json) {
    final charges = json.optObject('charges');
    final chargeRate = charges?.optObject('rate');
    return ParkingSession(
      id: json.reqString('id'),
      vehicleNumber: VehicleNumber.normalize(json.reqString('vehicleNumber')),
      vehicleType: json.optVehicleType('vehicleType'),
      category: enumFromWire(VehicleCategory.values, json.optString('category'), VehicleCategory.visitor),
      vehicle: json.optVehicleRef('vehicle'),
      visitorId: json.optString('visitorId'),
      visitorName: json.optString('visitorName'),
      flat: json.optFlat('flat'),
      slot: json.optSlotRef('slot'),
      permit: json.optPermitRef('permit'),
      entryGate: json.optGate('entryGate'),
      entryAt: json.reqDate('entryAt'),
      exitGate: json.optGate('exitGate'),
      exitAt: json.optDate('exitAt'),
      validUntil: json.optDate('validUntil'),
      status: enumFromWire(ParkingSessionStatus.values, json.optString('status'), ParkingSessionStatus.active),
      charges: charges == null
          ? ParkingCharges.none
          : ParkingCharges(
              rate: chargeRate == null ? null : rate(chargeRate),
              estimated: charges.optMoney('estimated'),
              finalAmount: charges.optMoney('final'),
              paymentStatus: enumFromWire(
                ParkingPaymentStatus.values,
                charges.optString('paymentStatus'),
                ParkingPaymentStatus.notApplicable,
              ),
              paymentId: charges.optString('paymentId'),
              paidUntil: charges.optDate('paidUntil'),
            ),
      exitAllowed: json.boolOr('exitAllowed', true),
      exitBlockedReason: json.optString('exitBlockedReason'),
      recordedBy: json.optString('recordedBy'),
    );
  }

  static Map<String, dynamic> sessionQuery(ParkingSessionQuery query) => {
        'scope': enumToWire(query.scope),
        'vehicleId': query.vehicleId,
        'category': query.category == null ? null : enumToWire(query.category!),
        'q': query.search,
        'paid': query.paidOnly ? true : null,
        'from': ParkingJson.date(query.from),
        'to': ParkingJson.date(query.to),
        'page': query.page,
        'size': query.size,
      };

  // ------------------------------------------------------------ payments

  static ParkingPayment payment(Map<String, dynamic> json) {
    final receipt = json.optObject('receipt');
    final number = json.optString('vehicleNumber');
    return ParkingPayment(
      id: json.reqString('id'),
      status: enumFromWire(ParkingPaymentStatus.values, json.optString('status'), ParkingPaymentStatus.pending),
      amount: json.moneyOrZero('amount'),
      method: enumFromWireOrNull(PaymentMethod.values, json.optString('method')),
      purpose: enumFromWire(PaymentPurpose.values, json.optString('purpose'), PaymentPurpose.session),
      sessionId: json.optString('sessionId'),
      permitId: json.optString('permitId'),
      vehicleNumber: number == null ? null : VehicleNumber.normalize(number),
      description: json.optString('description'),
      createdAt: json.reqDate('createdAt'),
      paidAt: json.optDate('paidAt'),
      recordedBy: json.optString('recordedBy'),
      receipt: receipt == null
          ? null
          : ParkingReceipt(
              receiptNumber: receipt.reqString('receiptNumber'),
              issuedAt: receipt.reqDate('issuedAt'),
              payerName: receipt.optString('payerName'),
              societyName: receipt.optString('societyName'),
              lines: _lines(receipt),
              subtotal: receipt.optMoney('subtotal'),
              tax: receipt.optMoney('tax'),
              taxLabel: receipt.optString('taxLabel'),
              total: receipt.moneyOrZero('total'),
              issuedBy: receipt.optString('issuedBy'),
            ),
    );
  }

  static Map<String, dynamic> gatePaymentToJson(GatePaymentRequest request) => {
        'quoteId': request.quoteId,
        'method': enumToWire(request.method),
        'reference': request.reference,
      };

  // ------------------------------------------------------------- summary

  static ParkingSummary summary(Map<String, dynamic> json) => ParkingSummary(
        vehicleCount: json.intOr('vehicleCount', 0),
        approvedVehicleCount: json.intOr('approvedVehicleCount', 0),
        pendingVehicleCount: json.intOr('pendingVehicleCount', 0),
        activeAllocationCount: json.intOr('activeAllocationCount', 0),
        pendingRequestCount: json.intOr('pendingRequestCount', 0),
        activePermitCount: json.intOr('activePermitCount', 0),
        visitorVehiclesInside: json.intOr('visitorVehiclesInside', 0),
        unpaidAmount: json.moneyOrZero('unpaidAmount'),
        alerts: json
            .objectList('alerts')
            .map((a) => ParkingAlert(
                  id: a.reqString('id'),
                  type: enumFromWire(ParkingAlertType.values, a.optString('type'), ParkingAlertType.general),
                  severity: enumFromWire(AlertSeverity.values, a.optString('severity'), AlertSeverity.info),
                  title: a.reqString('title'),
                  message: a.optString('message') ?? '',
                  referenceId: a.optString('referenceId'),
                  at: a.optDate('at') ?? DateTime.now(),
                ))
            .toList(),
      );

  // --------------------------------------------------------------- guard

  static GuardParkingDashboard guardDashboard(Map<String, dynamic> json) => GuardParkingDashboard(
        vehiclesInside: json.intOr('vehiclesInside', 0),
        todayEntries: json.intOr('todayEntries', 0),
        todayExits: json.intOr('todayExits', 0),
        visitorVehiclesWaiting: json.intOr('visitorVehiclesWaiting', 0),
        pendingRequests: json.intOr('pendingRequests', 0),
        activePaidSessions: json.intOr('activePaidSessions', 0),
        overstayCount: json.intOr('overstayCount', 0),
        areas: json.objectList('areas').map(area).toList(),
        recentSessions: json.objectList('recentSessions').map(session).toList(),
      );

  static VehicleSearchResult searchResult(Map<String, dynamic> json) => VehicleSearchResult(
        vehicleNumber: VehicleNumber.normalize(json.reqString('vehicleNumber')),
        vehicleType: json.optVehicleType('vehicleType'),
        category: enumFromWire(VehicleCategory.values, json.optString('category'), VehicleCategory.visitor),
        make: json.optString('make'),
        model: json.optString('model'),
        color: json.optString('color'),
        ownerLabel: json.optString('ownerLabel'),
        flat: json.optFlat('flat'),
        slot: json.optSlotRef('slot'),
        permit: json.optPermitRef('permit'),
        registrationStatus: enumFromWireOrNull(VehicleRegistrationStatus.values, json.optString('registrationStatus')),
        insideNow: json.boolOr('insideNow', false),
        activeSessionId: json.optString('activeSessionId'),
      );

  static VehicleVerification verification(Map<String, dynamic> json) {
    final visitor = json.optObject('visitor');
    final active = json.optObject('activeSession');
    return VehicleVerification(
      verificationId: json.reqString('verificationId'),
      vehicleNumber: VehicleNumber.normalize(json.reqString('vehicleNumber')),
      vehicleType: json.optVehicleType('vehicleType'),
      decision: enumFromWire(VerificationDecision.values, json.optString('decision'), VerificationDecision.denied),
      category: enumFromWireOrNull(VehicleCategory.values, json.optString('category')),
      summary: json.optString('summary') ?? '',
      vehicle: json.optVehicleRef('vehicle'),
      flat: json.optFlat('flat'),
      permit: json.optPermitRef('permit'),
      slot: json.optSlotRef('slot'),
      validUntil: json.optDate('validUntil'),
      visitor: visitor == null
          ? null
          : VerificationVisitor(
              visitorId: visitor.reqString('visitorId'),
              name: visitor.optString('name') ?? 'Visitor',
              status: enumFromWire(VisitorStatus.values, visitor.optString('status'), VisitorStatus.pending),
              flat: visitor.optFlat('flat'),
            ),
      parkingRequestId: json.optString('parkingRequestId'),
      activeSession: active == null ? null : session(active),
      paidParkingOffered: json.boolOr('paidParkingOffered', false),
      rates: json.objectList('rates').map(rate).toList(),
      reasons: json.stringList('reasons'),
      warnings: json.stringList('warnings'),
      expiresAt: json.optDate('expiresAt'),
    );
  }

  static Map<String, dynamic> entryToJson(VehicleEntryRequest request) => {
        'verificationId': request.verificationId,
        'vehicleNumber': VehicleNumber.normalize(request.vehicleNumber),
        'entryType': enumToWire(request.entryType),
        'visitorId': request.visitorId,
        'parkingRequestId': request.parkingRequestId,
        'rateId': request.rateId,
        'slotId': request.slotId,
      };

  static Map<String, dynamic> searchQuery(String query, VehicleSearchField by, VehicleCategory? category) => {
        'q': query.trim(),
        'by': enumToWire(by),
        'category': category == null ? null : enumToWire(category),
      };
}
