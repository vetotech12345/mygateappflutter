part of 'mock_parking_repository.dart';

/// Guard parking endpoints of [MockParkingRepository].
mixin _GuardParkingOps on _MockParkingBase {
  // --------------------------------------------------------------- guard

  @override
  Future<GuardParkingDashboard> getGuardDashboard() async {
    await _backend.simulateLatency();
    final (_, society) = _guard();
    final now = _now;
    bool today(DateTime? value) => value != null && Formatters.isSameDay(value, now);
    final inside = society.sessions.where((s) => s.status.isInside).toList();
    final waiting = society.requests.where((r) {
      final visitor = r.visitor;
      if (r.status != ParkingRequestStatus.approved || visitor == null) return false;
      final dueSoon = visitor.expectedArrival.isBefore(now.add(const Duration(hours: 2))) &&
          visitor.expectedDeparture.isAfter(now);
      final entered = society.sessions.any((s) => s.vehicleNumber == r.vehicleNumber && s.entryAt.isAfter(r.createdAt));
      return dueSoon && !entered;
    }).length;
    final recent = [...society.sessions]..sort((a, b) => (b.exitAt ?? b.entryAt).compareTo(a.exitAt ?? a.entryAt));
    return GuardParkingDashboard(
      vehiclesInside: inside.length,
      todayEntries: society.sessions.where((s) => today(s.entryAt)).length,
      todayExits: society.sessions.where((s) => today(s.exitAt)).length,
      visitorVehiclesWaiting: waiting,
      pendingRequests: society.requests.where((r) => r.status == ParkingRequestStatus.pending).length,
      activePaidSessions: inside.where((s) => s.category == VehicleCategory.paid).length,
      overstayCount: inside.where((s) => s.status == ParkingSessionStatus.overstay).length,
      areas: society.liveAreas(now),
      recentSessions: recent.take(6).map((s) => society.decorate(s, now)).toList(),
    );
  }

  @override
  Future<List<VehicleSearchResult>> searchVehicles({
    required String query,
    VehicleSearchField by = VehicleSearchField.vehicle,
    VehicleCategory? category,
  }) async {
    await _backend.simulateLatency();
    final (_, society) = _guard();
    if (query.trim().length < 2) throw const ValidationException('Type at least 2 characters to search.');
    return society.search(query: query, by: by, category: category, now: _now);
  }

  @override
  Future<List<ParkingSlot>> getSlots({required String areaId}) async {
    await _backend.simulateLatency();
    final (_, society) = _guard();
    if (society.areaById(areaId) == null) throw const NotFoundException('This parking area does not exist.');
    return society.slots.where((s) => s.area.id == areaId).map((s) => society.liveSlot(s, _now)).toList();
  }

  @override
  Future<VehicleVerification> verifyVehicle(String vehicleNumber) async {
    await _backend.simulateLatency();
    final (user, society) = _guard(onDuty: true);
    final number = VehicleNumber.normalize(vehicleNumber);
    if (!VehicleNumber.isValid(number, VehicleNumberFormat.generic)) {
      throw const ValidationException('Enter a valid vehicle number.', {'vehicleNumber': 'Enter a valid vehicle number'});
    }
    final result = _verify(society, number);
    society.verifications[result.verificationId] = MockVerification(result: result, guardId: user.id, issuedAt: _now);
    return result;
  }

  VehicleVerification _verify(MockParkingSociety society, String number) {
    final now = _now;
    final id = _backend.nextId('vrf');
    final expiresAt = now.add(const Duration(minutes: 5));
    final policy = society.policy;
    final paidRates = society.rates
        .where((r) => r.billingUnit != BillingUnit.monthly && r.appliesTo != RateAppliesTo.resident)
        .where((r) => r.appliesTo != RateAppliesTo.visitor)
        .toList();
    bool paidAvailable(VehicleType type) =>
        policy.paidParkingEnabled &&
        society.freeSlots(usage: ParkingUsage.paid, type: type, from: now, until: now.add(const Duration(hours: 1)), now: now).isNotEmpty;

    VehicleVerification result(
      VerificationDecision decision,
      String summary, {
      VehicleCategory? category,
      VehicleType? type,
      VehicleRef? vehicle,
      FlatRef? flat,
      PermitRef? permit,
      ParkingSlotRef? slot,
      DateTime? validUntil,
      VerificationVisitor? visitor,
      String? requestId,
      ParkingSession? active,
      bool offerPaid = false,
      List<String> reasons = const [],
      List<String> warnings = const [],
    }) {
      final rates = offerPaid ? paidRates : const <ParkingRate>[];
      return VehicleVerification(
        verificationId: id,
        vehicleNumber: number,
        vehicleType: type,
        decision: decision,
        category: category,
        summary: summary,
        vehicle: vehicle,
        flat: flat,
        permit: permit,
        slot: slot,
        validUntil: validUntil,
        visitor: visitor,
        parkingRequestId: requestId,
        activeSession: active,
        paidParkingOffered: offerPaid && rates.isNotEmpty,
        rates: rates,
        reasons: reasons,
        warnings: warnings,
        expiresAt: expiresAt,
      );
    }

    // 1. Already inside: never a second entry.
    final active = society.activeSessionFor(number);
    if (active != null) {
      return result(
        VerificationDecision.alreadyInside,
        'Inside since ${Formatters.smartDateTime(active.entryAt, now: now)}'
        '${active.slot == null ? '' : ' · slot ${active.slot!.number}'}',
        category: active.category,
        type: active.vehicleType,
        vehicle: active.vehicle,
        flat: active.flat,
        permit: active.permit,
        slot: active.slot,
        active: society.decorate(active, now),
        reasons: const ['An entry is already recorded for this vehicle. Record its exit first if it left.'],
      );
    }

    // 2. Society, staff, service and emergency vehicles: the permit decides.
    final societyVehicle = society.societyVehicles.where((v) => v.vehicleNumber == number).firstOrNull;
    if (societyVehicle != null) {
      final permit = society.permitById(societyVehicle.permitId);
      final label = societyVehicle.ownerLabel;
      if (permit == null || !permit.isValidAt(now)) {
        return result(
          VerificationDecision.denied,
          label,
          category: societyVehicle.category,
          type: societyVehicle.vehicleType,
          permit: permit?.toRef(),
          reasons: [
            if (permit?.validUntil != null && now.isAfter(permit!.validUntil!))
              'Permit ${permit.permitNumber} expired on ${Formatters.date(permit.validUntil!)}.'
            else
              'No valid permit for this vehicle.',
          ],
        );
      }
      final area = permit.area;
      return result(
        VerificationDecision.allowed,
        '${permit.holderName} · ${permit.permitNumber}',
        category: societyVehicle.category,
        type: societyVehicle.vehicleType,
        permit: permit.toRef(),
        slot: permit.slot ?? _firstFree(society, area?.id, societyVehicle.vehicleType),
        validUntil: permit.validUntil,
        warnings: [
          if (societyVehicle.category == VehicleCategory.emergency)
            'Emergency vehicle: allow immediately and inform the supervisor.',
          if (area != null) 'Park only in ${area.name}.',
          if (permit.validUntil != null && permit.validUntil!.difference(now) < const Duration(hours: 12))
            'Permit valid until ${Formatters.time(permit.validUntil!)}.',
          ...permit.conditions,
        ],
      );
    }

    // 3. Registered resident vehicles.
    final vehicle = society.vehicleByNumber(number);
    if (vehicle != null) {
      final summary = 'Registered resident vehicle · ${vehicle.flat.label}';
      final permit = society.permits
          .where((p) => p.vehicleNumber == number && p.isValidAt(now))
          .firstOrNull
          ?.toRef();
      if (!vehicle.isActive || vehicle.status == VehicleRegistrationStatus.suspended) {
        return result(VerificationDecision.denied, summary,
            category: VehicleCategory.resident, type: vehicle.vehicleType, vehicle: vehicle.toRef(), flat: vehicle.flat,
            reasons: ['Parking privileges suspended. ${vehicle.registration.remarks ?? ''}'.trim()]);
      }
      if (vehicle.status != VehicleRegistrationStatus.approved) {
        return result(VerificationDecision.denied, summary,
            category: VehicleCategory.resident, type: vehicle.vehicleType, vehicle: vehicle.toRef(), flat: vehicle.flat,
            offerPaid: paidAvailable(vehicle.vehicleType),
            reasons: [
              vehicle.status == VehicleRegistrationStatus.pending
                  ? 'Registration is still waiting for society-office approval.'
                  : 'This vehicle is not approved for parking.',
            ],
            warnings: const ['If the resident confirms, register the driver as a visitor instead.']);
      }
      final allocation = society.allocations
          .where((a) => a.vehicle?.id == vehicle.id && a.status != AllocationStatus.expired)
          .firstOrNull;
      if (allocation != null && allocation.status == AllocationStatus.suspended) {
        return result(VerificationDecision.denied, summary,
            category: VehicleCategory.resident, type: vehicle.vehicleType, vehicle: vehicle.toRef(), flat: vehicle.flat,
            reasons: const ['The slot allocation for this vehicle is suspended until it is re-approved.']);
      }
      final slot = vehicle.assignedSlot;
      if (slot != null) {
        return result(VerificationDecision.allowed, summary,
            category: VehicleCategory.resident, type: vehicle.vehicleType, vehicle: vehicle.toRef(), flat: vehicle.flat,
            permit: permit, slot: slot);
      }
      final overflow = _firstFree(society, null, vehicle.vehicleType, usage: ParkingUsage.common);
      if (overflow == null) {
        return result(VerificationDecision.denied, summary,
            category: VehicleCategory.resident, type: vehicle.vehicleType, vehicle: vehicle.toRef(), flat: vehicle.flat,
            offerPaid: paidAvailable(vehicle.vehicleType),
            reasons: const ['No slot is allotted to this vehicle and the common parking is full.']);
      }
      return result(VerificationDecision.allowed, summary,
          category: VehicleCategory.resident, type: vehicle.vehicleType, vehicle: vehicle.toRef(), flat: vehicle.flat,
          permit: permit, slot: overflow,
          warnings: ['No allotted slot: use common parking ${overflow.number}.']);
    }

    // 4. Temporary permits issued to a flat (guest cars).
    final permit = society.permits
        .where((p) => p.vehicleNumber == number && p.type != PermitType.paidMonthly)
        .firstOrNull;
    if (permit != null) {
      if (!permit.isValidAt(now)) {
        return result(VerificationDecision.denied, '${permit.holderName} · ${permit.permitNumber}',
            category: VehicleCategory.visitor, type: permit.vehicleType, flat: permit.flat, permit: permit.toRef(),
            reasons: [
              permit.validUntil != null && now.isAfter(permit.validUntil!)
                  ? 'Permit ${permit.permitNumber} expired on ${Formatters.date(permit.validUntil!)}.'
                  : 'Permit ${permit.permitNumber} is not active.',
            ]);
      }
      return result(VerificationDecision.allowed, '${permit.holderName} · ${permit.permitNumber}',
          category: VehicleCategory.visitor, type: permit.vehicleType, flat: permit.flat, permit: permit.toRef(),
          slot: permit.slot, validUntil: permit.validUntil, warnings: permit.conditions);
    }

    // 5. Visitor parking bookings made by residents.
    final booking = society.requests.where((r) {
      final visitor = r.visitor;
      return r.type == ParkingRequestType.visitorSlot &&
          r.status == ParkingRequestStatus.approved &&
          r.vehicleNumber == number &&
          visitor != null &&
          !now.isBefore(visitor.expectedArrival.subtract(const Duration(hours: 2))) &&
          now.isBefore(visitor.expectedDeparture);
    }).firstOrNull;
    if (booking != null) {
      final details = booking.visitor!;
      final linked = details.visitorId == null
          ? null
          : _backend.visitors.where((v) => v.id == details.visitorId).firstOrNull;
      final visitor = linked == null
          ? null
          : VerificationVisitor(visitorId: linked.id, name: linked.name, status: linked.status, flat: linked.flat);
      final summary = 'Visitor parking booked by ${booking.flat.label} · ${details.name}';
      if (linked != null && (linked.status == VisitorStatus.rejected || linked.status == VisitorStatus.cancelled)) {
        return result(VerificationDecision.denied, summary,
            category: VehicleCategory.visitor, type: booking.vehicleType, flat: booking.flat, visitor: visitor,
            requestId: booking.id, reasons: ['The resident ${linked.status == VisitorStatus.rejected ? 'rejected' : 'cancelled'} this visit.']);
      }
      if (linked != null && linked.status == VisitorStatus.pending) {
        return result(VerificationDecision.needsVisitorApproval, summary,
            category: VehicleCategory.visitor, type: booking.vehicleType, flat: booking.flat, visitor: visitor,
            requestId: booking.id, reasons: ['Waiting for ${booking.flat.label} to approve ${linked.name}.']);
      }
      return result(VerificationDecision.allowed, summary,
          category: booking.rate == null ? VehicleCategory.visitor : VehicleCategory.paid,
          type: booking.vehicleType,
          flat: booking.flat,
          slot: booking.assignedSlot,
          validUntil: details.expectedDeparture,
          visitor: visitor,
          requestId: booking.id,
          warnings: [
            'Parking until ${Formatters.time(details.expectedDeparture)}; overstays are charged at the gate.',
            if (booking.rate != null) 'Paid booking: charges are collected at exit.',
          ]);
    }

    // 6. Visitor records with this vehicle number (gate requests, invites).
    final visitorRecord = _backend.visitors
        .where((v) => VehicleNumber.normalize(v.vehicleNumber) == number && !v.status.isFinal)
        .firstOrNull;
    if (visitorRecord != null) {
      final visitor = VerificationVisitor(
        visitorId: visitorRecord.id,
        name: visitorRecord.name,
        status: visitorRecord.status,
        flat: visitorRecord.flat,
      );
      final summary = 'Visitor ${visitorRecord.name} · ${visitorRecord.flat.label}';
      if (visitorRecord.status == VisitorStatus.pending) {
        return result(VerificationDecision.needsVisitorApproval, summary,
            category: VehicleCategory.visitor, type: VehicleType.car, flat: visitorRecord.flat, visitor: visitor,
            reasons: ['Waiting for ${visitorRecord.flat.label} to approve ${visitorRecord.name}.']);
      }
      final defaultStay = now.add(Duration(hours: min(max(policy.maxVisitorParkingHours, 1), 4)));
      final inviteEnd = visitorRecord.validUntil;
      final until = inviteEnd != null && inviteEnd.isBefore(defaultStay) ? inviteEnd : defaultStay;
      final slot = society.freeSlots(usage: ParkingUsage.visitor, type: VehicleType.car, from: now, until: until, now: now).firstOrNull;
      if (slot == null) {
        return result(VerificationDecision.denied, summary,
            category: VehicleCategory.visitor, type: VehicleType.car, flat: visitorRecord.flat, visitor: visitor,
            offerPaid: paidAvailable(VehicleType.car), reasons: const ['Visitor parking is full right now.']);
      }
      return result(VerificationDecision.allowed, summary,
          category: VehicleCategory.visitor, type: VehicleType.car, flat: visitorRecord.flat, visitor: visitor,
          slot: slot.toRef(), validUntil: until,
          warnings: ['Visitor parking until ${Formatters.time(until)}.']);
    }

    // 7. Unknown vehicle.
    return result(
      VerificationDecision.notRegistered,
      'Not registered in ${society.society.name}',
      offerPaid: paidAvailable(VehicleType.car) || paidAvailable(VehicleType.bike),
      reasons: const ['No resident, society or visitor record matches this number.'],
      warnings: const ['Register the driver as a visitor so the resident can approve, or start paid parking.'],
    );
  }

  ParkingSlotRef? _firstFree(MockParkingSociety society, String? areaId, VehicleType type, {ParkingUsage? usage}) {
    final now = _now;
    final slot = society.slots.where((s) {
      if (areaId != null && s.area.id != areaId) return false;
      if (usage != null && s.usage != usage) return false;
      if (!MockParkingSociety.supports(s.vehicleTypes, type)) return false;
      return society.statusOf(s, now) == ParkingSlotStatus.available;
    }).firstOrNull;
    return slot?.toRef();
  }

  @override
  Future<ParkingSession> recordEntry(VehicleEntryRequest request, {required String idempotencyKey}) async {
    await _backend.simulateLatency();
    final (user, society) = _guard(onDuty: true);
    final replay = society.idempotentResults[idempotencyKey];
    if (replay is ParkingSession) return society.decorate(replay, _now);

    final verification = society.verifications[request.verificationId];
    if (verification == null || verification.used || verification.result.isExpiredAt(_now)) {
      throw const ConflictException('This check has expired. Verify the vehicle again.', 'VERIFICATION_EXPIRED');
    }
    if (verification.guardId != user.id) {
      throw const ForbiddenException('Verify the vehicle yourself before recording its entry.');
    }
    final result = verification.result;
    final number = VehicleNumber.normalize(request.vehicleNumber);
    if (number != result.vehicleNumber) throw const ValidationException('The vehicle number does not match the check.');
    if (society.activeSessionFor(number) != null) {
      throw const ConflictException('This vehicle is already inside.', 'SESSION_ALREADY_ACTIVE');
    }

    final guard = user.guard!;
    ParkingSession session;
    final allowedEntry = result.decision == VerificationDecision.allowed &&
        (request.entryType != VehicleCategory.paid || result.category == VehicleCategory.paid);
    if (allowedEntry) {
      final category = result.category ?? VehicleCategory.visitor;
      var slot = result.slot;
      final liveSlot = slot == null ? null : society.slotById(slot.id);
      if (liveSlot != null && society.statusOf(liveSlot, _now) == ParkingSlotStatus.occupied) {
        slot = _firstFree(society, liveSlot.area.id, result.vehicleType ?? VehicleType.car);
        if (slot == null) {
          throw const ConflictException('The assigned slot is occupied and the area is full.', 'PARKING_UNAVAILABLE');
        }
      }
      final visitor = result.visitor;
      if (visitor != null) {
        final record = _backend.visitors.where((v) => v.id == visitor.visitorId).firstOrNull;
        if (record != null && record.status.canMarkEntry) {
          // One gate event: the visitor's check-in is recorded with the vehicle.
          _backend.visitorEntry(record.id, actor: user.displayName);
        }
      }
      final rate = category == VehicleCategory.visitor
          ? society.visitorRateFor(result.vehicleType ?? VehicleType.car)
          : category == VehicleCategory.paid
              ? society.requests.where((r) => r.id == result.parkingRequestId).firstOrNull?.rate
              : null;
      session = ParkingSession(
        id: _backend.nextId('pss'),
        vehicleNumber: number,
        vehicleType: result.vehicleType,
        category: category,
        vehicle: result.vehicle,
        visitorId: visitor?.visitorId,
        visitorName: visitor?.name ??
            society.requests.where((r) => r.id == result.parkingRequestId).firstOrNull?.visitor?.name,
        flat: result.flat,
        slot: slot,
        permit: result.permit,
        entryGate: guard.gate,
        entryAt: _now,
        validUntil: result.validUntil,
        status: ParkingSessionStatus.active,
        charges: rate == null
            ? ParkingCharges.none
            : ParkingCharges(
                rate: rate,
                paymentStatus:
                    category == VehicleCategory.paid ? ParkingPaymentStatus.pending : ParkingPaymentStatus.notApplicable,
              ),
        recordedBy: user.displayName,
      );
    } else if (request.entryType == VehicleCategory.paid && result.paidParkingOffered) {
      final rate = result.rates.where((r) => r.id == request.rateId).firstOrNull;
      if (rate == null) throw const ValidationException('Choose one of the offered parking rates.');
      final type = rate.vehicleType ?? VehicleType.car;
      final slot = _firstFree(society, null, type, usage: ParkingUsage.paid);
      if (slot == null) throw const ConflictException('Paid parking is full.', 'PARKING_UNAVAILABLE');
      session = ParkingSession(
        id: _backend.nextId('pss'),
        vehicleNumber: number,
        vehicleType: type,
        category: VehicleCategory.paid,
        flat: result.flat,
        slot: slot,
        entryGate: guard.gate,
        entryAt: _now,
        status: ParkingSessionStatus.active,
        charges: ParkingCharges(rate: rate, paymentStatus: ParkingPaymentStatus.pending),
        recordedBy: user.displayName,
      );
    } else {
      throw const ForbiddenException('Entry is not authorised for this vehicle.', 'ENTRY_NOT_AUTHORIZED');
    }

    verification.used = true;
    society.sessions.insert(0, session);
    society.idempotentResults[idempotencyKey] = session;
    final flat = session.flat;
    if (flat != null && session.category == VehicleCategory.visitor) {
      _backend.notifyFlatParking(
        flat,
        title: 'Visitor vehicle ${session.displayVehicleNumber} entered',
        body: [
          if (session.visitorName != null) session.visitorName!,
          if (session.slot != null) 'slot ${session.slot!.number}',
          if (session.validUntil != null) 'until ${Formatters.time(session.validUntil!)}',
        ].join(' · '),
        referenceId: session.id,
      );
    }
    return society.decorate(session, _now);
  }

  @override
  Future<ParkingPayment> recordGatePayment(
    String sessionId,
    GatePaymentRequest request, {
    required String idempotencyKey,
  }) async {
    await _backend.simulateLatency();
    final (user, society) = _guard(onDuty: true);
    final replay = society.idempotentResults[idempotencyKey];
    if (replay is ParkingPayment) return replay;
    if (request.method != PaymentMethod.cash &&
        request.method != PaymentMethod.upiAtGate &&
        request.method != PaymentMethod.cardAtGate) {
      throw const ValidationException('Only payments collected at the gate can be recorded here.');
    }
    final session = _session(society, sessionId);
    if (!session.status.isInside) throw const ConflictException('This vehicle has already left.', 'SESSION_ALREADY_CLOSED');
    final quote = society.quotes[request.quoteId];
    if (quote == null || quote.sessionId != sessionId) throw const ValidationException('Get the current charge first.');
    final due = society.outstandingFor(session, _now, quoteId: 'check');
    if (due == null) throw const ConflictException('Nothing is due for this vehicle.');
    if (quote.isExpiredAt(_now) || due.total != quote.total) {
      throw const ConflictException('The charge has changed. Refresh it and collect the new amount.', 'QUOTE_EXPIRED');
    }

    final payment = ParkingPayment(
      id: _backend.nextId('pay'),
      status: ParkingPaymentStatus.paid,
      amount: quote.total,
      method: request.method,
      purpose: PaymentPurpose.session,
      sessionId: session.id,
      vehicleNumber: session.vehicleNumber,
      description: switch (session.category) {
        VehicleCategory.visitor => 'Visitor parking overstay${session.flat == null ? '' : ' · ${session.flat!.label}'}',
        _ => '${quote.rate?.name ?? 'Paid parking'}${session.slot == null ? '' : ' · ${session.slot!.number}'}',
      },
      createdAt: _now,
      paidAt: _now,
      recordedBy: user.displayName,
      receipt: ParkingReceipt(
        receiptNumber: society.nextReceiptNumber(_now),
        issuedAt: _now,
        payerName: session.visitorName == null
            ? 'Driver of ${session.displayVehicleNumber}'
            : '${session.visitorName}${session.flat == null ? '' : ' (visitor of ${session.flat!.label})'}',
        societyName: society.society.name,
        lines: quote.lines,
        subtotal: quote.subtotal,
        tax: quote.tax,
        taxLabel: quote.taxLabel,
        total: quote.total,
        issuedBy: user.displayName,
      ),
    );
    society.payments.insert(0, payment);
    final grace = Duration(minutes: max(quote.rate?.gracePeriodMinutes ?? 0, 15));
    society.replaceSession(session.copyWith(
      charges: session.charges.copyWith(
        paymentStatus: ParkingPaymentStatus.paid,
        paymentId: payment.id,
        finalAmount: Money((session.charges.finalAmount?.minorUnits ?? 0) + quote.total.minorUnits),
        paidUntil: quote.until.add(grace),
      ),
    ));
    society.idempotentResults[idempotencyKey] = payment;
    final flat = session.flat;
    if (flat != null) {
      _backend.notifyFlatParking(flat,
          title: '${quote.total.format()} paid for ${session.displayVehicleNumber}',
          body: 'Receipt ${payment.receipt!.receiptNumber}',
          referenceId: payment.id);
    }
    return payment;
  }

  @override
  Future<ParkingSession> closeSession(String sessionId, {required String idempotencyKey}) async {
    await _backend.simulateLatency();
    final (user, society) = _guard(onDuty: true);
    final replay = society.idempotentResults[idempotencyKey];
    if (replay is ParkingSession) return replay;
    final session = _session(society, sessionId);
    if (!session.status.isInside) {
      throw const ConflictException('The exit is already recorded for this vehicle.', 'SESSION_ALREADY_CLOSED');
    }
    final due = society.outstandingFor(session, _now, quoteId: 'check');
    if (due != null) {
      throw ConflictException('Collect ${due.total.format()} before recording the exit.', 'PAYMENT_PENDING');
    }
    final closed = session.copyWith(
      status: ParkingSessionStatus.completed,
      exitAt: _now,
      exitGate: user.guard!.gate,
      exitAllowed: true,
      clearExitBlock: true,
      charges: session.charges.paymentStatus == ParkingPaymentStatus.pending
          ? session.charges.copyWith(paymentStatus: ParkingPaymentStatus.waived, finalAmount: const Money.zero())
          : null,
    );
    society.replaceSession(closed);
    final visitorId = session.visitorId;
    if (visitorId != null) {
      final visitor = _backend.visitors.where((v) => v.id == visitorId).firstOrNull;
      // The visitor leaves with the vehicle: one exit event for both.
      if (visitor != null && visitor.status.isInside) _backend.visitorExit(visitorId, actor: user.displayName);
    }
    society.idempotentResults[idempotencyKey] = closed;
    return closed;
  }
}
