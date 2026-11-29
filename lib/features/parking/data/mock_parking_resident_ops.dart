part of 'mock_parking_repository.dart';

/// Resident parking endpoints of [MockParkingRepository].
mixin _ResidentParkingOps on _MockParkingBase {
  // ------------------------------------------------------------ resident

  @override
  Future<ParkingSummary> getSummary() async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flats = _flats(user);
    final vehicles = society.vehicles.where((v) => flats.contains(v.flat)).toList();
    final permits = society.permits.where((p) => p.flat != null && flats.contains(p.flat)).toList();
    final requests = society.requests.where((r) => flats.contains(r.flat)).toList();
    final sessions = society.sessions
        .where((s) => s.flat != null && flats.contains(s.flat))
        .map((s) => society.decorate(s, _now))
        .toList();
    final unpaid = society.payments
        .where((p) => p.status == ParkingPaymentStatus.pending && _paymentVisible(user, society, p))
        .fold<int>(0, (sum, p) => sum + p.amount.minorUnits);
    final overstayDue = sessions
        .where((s) => s.status == ParkingSessionStatus.overstay)
        .fold<int>(0, (sum, s) => sum + (s.charges.estimated?.minorUnits ?? 0));

    final alerts = <ParkingAlert>[
      for (final s in sessions.where((s) => s.status == ParkingSessionStatus.overstay))
        ParkingAlert(
          id: 'alr_os_${s.id}',
          type: ParkingAlertType.overstay,
          severity: AlertSeverity.critical,
          title: '${s.displayVehicleNumber} has overstayed',
          message: [
            if (s.visitorName != null) 'Visitor ${s.visitorName}',
            if (s.slot != null) 'slot ${s.slot!.number}',
            if (s.validUntil != null) 'booked until ${Formatters.time(s.validUntil!)}',
            if (s.charges.estimated?.isPositive ?? false) '${s.charges.estimated!.format()} due at the gate',
          ].join(' · '),
          referenceId: s.id,
          at: s.validUntil ?? _now,
        ),
      for (final p in permits)
        if (p.status == PermitStatus.active &&
            p.validUntil != null &&
            p.validUntil!.difference(_now) <= const Duration(days: 7))
          ParkingAlert(
            id: 'alr_px_${p.id}',
            type: ParkingAlertType.permitExpiring,
            severity: AlertSeverity.warning,
            title: 'Permit ${p.permitNumber} expires on ${Formatters.date(p.validUntil!)}',
            message: '${p.displayVehicleNumber} · ${p.holderName}',
            referenceId: p.id,
            at: _now,
          ),
      if (unpaid > 0)
        ParkingAlert(
          id: 'alr_due',
          type: ParkingAlertType.paymentDue,
          severity: AlertSeverity.warning,
          title: '${Money(unpaid).format()} parking dues',
          message: 'Pay at the society office or the security desk.',
          at: _now,
        ),
      for (final v in vehicles.where((v) => v.status == VehicleRegistrationStatus.rejected))
        ParkingAlert(
          id: 'alr_vr_${v.id}',
          type: ParkingAlertType.vehicleUpdate,
          severity: AlertSeverity.warning,
          title: '${v.displayNumber} registration rejected',
          message: v.registration.remarks ?? 'Update the details and send it again.',
          referenceId: v.id,
          at: v.registration.reviewedAt ?? _now,
        ),
      for (final r in requests)
        if (r.decidedAt != null &&
            _now.difference(r.decidedAt!) <= const Duration(days: 3) &&
            r.status != ParkingRequestStatus.cancelled)
          ParkingAlert(
            id: 'alr_rq_${r.id}',
            type: ParkingAlertType.requestUpdate,
            severity: AlertSeverity.info,
            title: 'Request ${r.referenceNumber} ${r.status == ParkingRequestStatus.approved ? 'approved' : r.status.name}',
            message: r.decisionRemarks ?? (r.assignedSlot == null ? 'Tap to see the details.' : 'Slot ${r.assignedSlot!.label}'),
            referenceId: r.id,
            at: r.decidedAt!,
          ),
    ];

    return ParkingSummary(
      vehicleCount: vehicles.where((v) => v.isActive).length,
      approvedVehicleCount: vehicles.where((v) => v.isApproved).length,
      pendingVehicleCount: vehicles.where((v) => v.status == VehicleRegistrationStatus.pending).length,
      activeAllocationCount: society.allocations
          .where((a) => a.flat != null && flats.contains(a.flat) && a.status == AllocationStatus.active)
          .length,
      pendingRequestCount: requests.where((r) => r.status == ParkingRequestStatus.pending).length,
      activePermitCount: permits.where((p) => p.isValidAt(_now)).length,
      visitorVehiclesInside: sessions.where((s) => s.category == VehicleCategory.visitor && s.isInside).length,
      unpaidAmount: Money(unpaid + overstayDue),
      alerts: alerts,
    );
  }

  @override
  Future<List<ParkingAllocation>> getMyAllocations() async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flats = _flats(user);
    return society.allocations.where((a) => a.flat != null && flats.contains(a.flat)).toList()
      ..sort((a, b) => a.status.index.compareTo(b.status.index));
  }

  @override
  Future<List<ParkingPermit>> getMyPermits() async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flats = _flats(user);
    return society.permits.where((p) => p.flat != null && flats.contains(p.flat)).toList()
      ..sort((a, b) {
        final status = a.status.index.compareTo(b.status.index);
        return status != 0 ? status : b.validFrom.compareTo(a.validFrom);
      });
  }

  @override
  Future<Paginated<ParkingRequest>> getMyRequests(ParkingRequestQuery query) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flats = _flats(user);
    final requests = society.requests
        .where((r) =>
            flats.contains(r.flat) &&
            (query.status == null || r.status == query.status) &&
            (query.type == null || r.type == query.type))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Paginated.slice(requests, page: query.page, pageSize: query.size);
  }

  FlatRef _ownFlat(AppUser user, String flatId) {
    final flat = _flats(user).where((f) => f.id == flatId).firstOrNull;
    if (flat == null) throw const ForbiddenException('You can only request parking for your own flat.');
    return flat;
  }

  @override
  Future<ParkingRequest> createRequest(NewParkingRequest request) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flat = _ownFlat(user, request.flatId);
    final reason = request.reason.trim();
    if (reason.length < 3) {
      throw const ValidationException('Tell the society office why you need it.', {'reason': 'Add a short reason'});
    }
    if (request.validFrom.isBefore(Formatters.startOfDay(_now))) {
      throw const ValidationException('The start date cannot be in the past.');
    }

    Vehicle? vehicle;
    String? number;
    VehicleType? type;
    ParkingRate? rate;
    ParkingQuote? quote;
    DateTime? validUntil = request.validUntil;

    switch (request.type) {
      case ParkingRequestType.visitorSlot:
        throw const ValidationException('Use the visitor parking form to book visitor parking.');
      case ParkingRequestType.additionalSlot:
      case ParkingRequestType.paidPermit:
        vehicle = society.vehicles.where((v) => v.id == request.vehicleId).firstOrNull;
        if (vehicle == null || !_flats(user).contains(vehicle.flat)) {
          throw const ValidationException('Choose one of your registered vehicles.', {'vehicleId': 'Choose a vehicle'});
        }
        if (!vehicle.isApproved) {
          throw ValidationException('${vehicle.displayNumber} must be approved by the society office first.');
        }
        number = vehicle.registrationNumber;
        type = vehicle.vehicleType;
        if (request.type == ParkingRequestType.additionalSlot && vehicle.assignedSlot != null) {
          throw ValidationException('${vehicle.displayNumber} already has slot ${vehicle.assignedSlot!.number}.');
        }
        if (request.type == ParkingRequestType.paidPermit) {
          if (!society.policy.paidParkingEnabled) {
            throw const ForbiddenException('Your society does not offer paid parking.');
          }
          rate = society.rateById(request.rateId ?? '');
          if (rate == null || rate.billingUnit != BillingUnit.monthly || !rate.appliesToVehicle(vehicle.vehicleType)) {
            throw const ValidationException('Choose a monthly permit rate for this vehicle.', {'rateId': 'Choose a rate'});
          }
          validUntil = request.validFrom.add(const Duration(days: 30));
          quote = society.quote(id: _backend.nextId('qt'), rate: rate, from: request.validFrom, until: validUntil, now: _now);
        }
      case ParkingRequestType.temporaryPermit:
        number = VehicleNumber.normalize(request.vehicleNumber);
        if (!VehicleNumber.isValid(number, VehicleNumberFormat.generic)) {
          throw const ValidationException('Enter a valid vehicle number.', {'vehicleNumber': 'Enter a valid vehicle number'});
        }
        type = request.vehicleType ?? VehicleType.car;
        final until = validUntil;
        if (until == null || !until.isAfter(request.validFrom)) {
          throw const ValidationException('The end date must be after the start date.');
        }
        final maxDays = society.policy.maxTemporaryPermitDays;
        if (until.difference(request.validFrom) > Duration(days: maxDays)) {
          throw ValidationException('Temporary permits can be at most ${Formatters.plural(maxDays, 'day')}.');
        }
        final registered = society.vehicleByNumber(number);
        if (registered != null && registered.isApproved) {
          throw ValidationException('${registered.displayNumber} is already a registered vehicle.');
        }
    }

    final duplicate = society.requests.any((r) =>
        r.status == ParkingRequestStatus.pending &&
        r.type == request.type &&
        _flats(user).contains(r.flat) &&
        (r.vehicle?.registrationNumber ?? r.vehicleNumber) == number);
    if (duplicate) {
      throw const ConflictException('A similar request is already waiting for the society office.', 'REQUEST_ALREADY_PENDING');
    }

    final created = ParkingRequest(
      id: _backend.nextId('prq'),
      referenceNumber: society.nextRequestNumber(),
      type: request.type,
      status: ParkingRequestStatus.pending,
      flat: flat,
      vehicle: vehicle?.toRef(),
      vehicleNumber: number,
      vehicleType: type,
      preferredArea: request.preferredAreaId == null ? null : society.areaById(request.preferredAreaId!)?.toRef(),
      rate: rate,
      validFrom: request.validFrom,
      validUntil: validUntil,
      reason: reason,
      createdAt: _now,
      quote: quote,
    );
    society.requests.insert(0, created);
    _scheduleDecision(society, created.id);
    return created;
  }

  @override
  Future<ParkingRequest> cancelRequest(String id) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final request = society.requests.where((r) => r.id == id).firstOrNull;
    if (request == null) throw const NotFoundException('This request no longer exists.');
    if (!_flats(user).contains(request.flat)) throw const ForbiddenException('This request is not from your flat.');
    final upcomingBooking = request.status == ParkingRequestStatus.approved &&
        request.type == ParkingRequestType.visitorSlot &&
        (request.visitor?.expectedArrival.isAfter(_now) ?? false);
    if (request.status != ParkingRequestStatus.pending && !upcomingBooking) {
      throw const ConflictException('Only pending requests and upcoming visitor bookings can be cancelled.');
    }
    final cancelled = request.copyWith(status: ParkingRequestStatus.cancelled, decidedAt: _now, decidedBy: user.displayName);
    society.replaceRequest(cancelled);
    return cancelled;
  }

  @override
  Future<ParkingRequest> createVisitorRequest(NewVisitorParkingRequest request) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flat = _ownFlat(user, request.flatId);
    final policy = society.policy;
    if (!policy.visitorParkingEnabled) throw const ForbiddenException('Your society does not offer visitor parking.');

    var name = request.visitorName.trim();
    var mobile = Validators.normalizeMobile(request.visitorMobile);
    final number = VehicleNumber.normalize(request.vehicleNumber);
    final errors = <String, String>{
      if (Validators.personName(name, field: 'Visitor name') != null) 'visitorName': 'Enter the visitor’s name',
      if (Validators.mobile(mobile) != null) 'visitorMobile': 'Enter a valid mobile number',
      if (!VehicleNumber.isValid(number, VehicleNumberFormat.generic)) 'vehicleNumber': 'Enter a valid vehicle number',
    };
    if (errors.isNotEmpty) throw ValidationException('Please check the visitor details.', errors);

    final arrival = request.expectedArrival;
    final departure = request.expectedDeparture;
    if (arrival.isBefore(_now.subtract(const Duration(minutes: 15)))) {
      throw const ValidationException('The arrival time has already passed.');
    }
    if (!departure.isAfter(arrival)) throw const ValidationException('The departure must be after the arrival.');
    final maxHours = request.parkingType == VisitorParkingType.paid ? 24 : policy.maxVisitorParkingHours;
    if (departure.difference(arrival) > Duration(hours: maxHours)) {
      throw ValidationException('Visitor parking can be booked for at most ${Formatters.plural(maxHours, 'hour')}.');
    }

    // Link the existing visitor record instead of creating a second identity.
    final visitorId = request.visitorId;
    if (visitorId != null) {
      final visitor = _backend.visitors.where((v) => v.id == visitorId).firstOrNull;
      if (visitor == null || visitor.flat != flat) {
        throw const ForbiddenException('This visitor is not linked to your flat.');
      }
      if (visitor.status.isFinal) throw const ValidationException('This visit is already closed. Invite the visitor again.');
      name = visitor.name;
      mobile = visitor.mobile;
    }

    final overlapping = society.requests.any((r) =>
        r.type == ParkingRequestType.visitorSlot &&
        (r.status == ParkingRequestStatus.pending || r.status == ParkingRequestStatus.approved) &&
        r.vehicleNumber == number &&
        r.visitor != null &&
        r.visitor!.expectedArrival.isBefore(departure) &&
        r.visitor!.expectedDeparture.isAfter(arrival));
    if (overlapping) {
      throw const ConflictException('This vehicle already has a parking booking for that time.', 'REQUEST_ALREADY_PENDING');
    }

    ParkingRate? rate;
    ParkingQuote? quote;
    final usage = request.parkingType == VisitorParkingType.paid ? ParkingUsage.paid : ParkingUsage.visitor;
    if (request.parkingType == VisitorParkingType.paid) {
      if (!policy.paidParkingEnabled) throw const ForbiddenException('Your society does not offer paid parking.');
      rate = society.rateById(request.rateId ?? '') ??
          society.rates
              .where((r) =>
                  r.billingUnit == BillingUnit.hourly &&
                  r.appliesTo != RateAppliesTo.resident &&
                  r.appliesToVehicle(request.vehicleType))
              .firstOrNull;
      if (rate == null) throw const ValidationException('No paid parking rate applies to this vehicle.');
      quote = society.quote(id: _backend.nextId('qt'), rate: rate, from: arrival, until: departure, now: _now);
    }

    final free = society.freeSlots(usage: usage, type: request.vehicleType, from: arrival, until: departure, now: _now);
    if (free.isEmpty) {
      final next = society.availability(usage: usage, type: request.vehicleType, from: arrival, until: departure, now: _now);
      throw ConflictException(
        'No ${usage == ParkingUsage.paid ? 'paid' : 'visitor'} parking is free from '
        '${Formatters.smartDateTime(arrival, now: _now)} to ${Formatters.time(departure)}.'
        '${next.nextAvailableAt == null ? '' : ' A slot frees up around ${Formatters.time(next.nextAvailableAt!)}.'}'
        '${next.paidAlternativeAvailable ? ' Paid parking is available instead.' : ''}',
        'PARKING_UNAVAILABLE',
      );
    }

    final autoApprove = policy.visitorParkingAutoApprove;
    final created = ParkingRequest(
      id: _backend.nextId('prq'),
      referenceNumber: society.nextRequestNumber(),
      type: ParkingRequestType.visitorSlot,
      status: autoApprove ? ParkingRequestStatus.approved : ParkingRequestStatus.pending,
      flat: flat,
      vehicleNumber: number,
      vehicleType: request.vehicleType,
      rate: rate,
      validFrom: arrival,
      validUntil: departure,
      reason: request.purpose.trim(),
      createdAt: _now,
      decidedAt: autoApprove ? _now : null,
      decidedBy: autoApprove ? 'Auto-approved' : null,
      assignedSlot: autoApprove ? free.first.toRef() : null,
      visitor: VisitorParkingDetails(
        visitorId: visitorId,
        name: name,
        mobile: mobile,
        purpose: request.purpose.trim(),
        expectedArrival: arrival,
        expectedDeparture: departure,
      ),
      quote: quote,
    );
    society.requests.insert(0, created);
    if (autoApprove) {
      _backend.notifyGuardsParking(
        title: 'Visitor vehicle expected for ${flat.label}',
        body: '${VehicleNumber.display(number)} · ${Formatters.smartDateTime(arrival, now: _now)} · '
            'slot ${created.assignedSlot!.number}',
        referenceId: created.id,
      );
    } else {
      _scheduleDecision(society, created.id);
    }
    return created;
  }

  void _scheduleDecision(MockParkingSociety society, String requestId) {
    final delay = _backend.autoResponseDelay;
    if (delay == null) return;
    _backend.schedule(delay * 2, () {
      final current = society.requests.where((r) => r.id == requestId).firstOrNull;
      if (current?.status == ParkingRequestStatus.pending) _backend.approveParkingRequest(society, requestId);
    });
  }

  @override
  Future<Paginated<ParkingPayment>> getPayments({int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final payments = society.payments.where((p) => _paymentVisible(user, society, p)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Paginated.slice(payments, page: page, pageSize: size);
  }

}
