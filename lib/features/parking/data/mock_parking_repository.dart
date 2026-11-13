import 'dart:math';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_parking_office.dart';
import '../../../mock/mock_parking_state.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../auth/domain/app_user.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/domain/vehicle_number.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../../visitors/domain/visitor.dart';
import '../domain/guard_parking.dart';
import '../domain/parking_common.dart';
import '../domain/parking_models.dart';
import '../domain/parking_repository.dart';

/// DEVELOPMENT ONLY. Simulates the parking backend described in
/// docs/PARKING_API_REQUIREMENTS.md, including its authorisation rules:
/// society scoping, flat ownership for residents, duty and `VEHICLE_ENTRY` for
/// guards, server-side verification before entry, server-priced quotes and
/// payment before exit.
class MockParkingRepository implements ParkingRepository {
  MockParkingRepository(this._backend);

  final MockBackend _backend;

  DateTime get _now => _backend.now;

  // ------------------------------------------------------------- access

  MockParkingSociety _societyOf(AppUser user) {
    final society = _backend.parking.forSociety(user.currentSocietyId);
    if (society == null) throw const FeatureUnavailableException('Parking is not set up for your society yet.');
    _backend.runParkingJobs(society);
    return society;
  }

  (AppUser, MockParkingSociety) _member() {
    final user = _backend.requireUser();
    return (user, _societyOf(user));
  }

  (AppUser, MockParkingSociety) _resident() {
    final user = _backend.requireResident();
    return (user, _societyOf(user));
  }

  (AppUser, MockParkingSociety) _guard({bool onDuty = false}) {
    final user = _backend.requireGuard(permission: GuardPermission.vehicleEntry);
    if (onDuty && !user.guard!.isOnDuty) {
      throw const ForbiddenException('Start your shift before recording vehicle entries.', 'GUARD_OFF_DUTY');
    }
    return (user, _societyOf(user));
  }

  bool _isResident(AppUser user) => user.role == UserRole.resident;

  List<FlatRef> _flats(AppUser user) => user.resident?.flats ?? const [];

  bool _sessionVisible(AppUser user, ParkingSession session) =>
      !_isResident(user) || (session.flat != null && _flats(user).contains(session.flat));

  ParkingSession _session(MockParkingSociety society, String id) {
    final session = society.sessions.where((s) => s.id == id).firstOrNull;
    if (session == null) throw const NotFoundException('This parking session no longer exists.');
    return session;
  }

  // -------------------------------------------------------------- shared

  @override
  Future<ParkingConfig> getConfig() async {
    await _backend.simulateLatency();
    final (_, society) = _member();
    return society.liveConfig(_now);
  }

  @override
  Future<List<ParkingRate>> getRates({VehicleType? vehicleType}) async {
    await _backend.simulateLatency();
    final (_, society) = _member();
    return society.rates.where((r) => vehicleType == null || r.appliesToVehicle(vehicleType)).toList();
  }

  @override
  Future<ParkingQuote> createQuote(QuoteRequest request) async {
    await _backend.simulateLatency();
    final (user, society) = _member();
    final quoteId = _backend.nextId('qt');
    final sessionId = request.sessionId;
    if (sessionId != null) {
      final session = _session(society, sessionId);
      if (!_sessionVisible(user, session)) throw const ForbiddenException('This vehicle is not linked to your flat.');
      final due = society.outstandingFor(session, _now, quoteId: quoteId) ?? _nothingDue(quoteId, session);
      society.quotes[due.id] = due;
      return due;
    }
    final rate = society.rateById(request.rateId ?? '');
    if (rate == null) throw const NotFoundException('This parking rate is no longer offered.');
    final from = request.from!;
    final until = request.until!;
    final type = request.vehicleType ?? VehicleType.car;
    if (!until.isAfter(from)) throw const ValidationException('The end time must be after the start time.');
    if (!rate.appliesToVehicle(type)) {
      throw ValidationException('${rate.name} does not apply to this vehicle type.');
    }
    if (until.difference(from) > const Duration(days: 93)) {
      throw const ValidationException('Estimates are limited to three months.');
    }
    final quote = society.quote(id: quoteId, rate: rate, from: from, until: until, now: _now);
    society.quotes[quote.id] = quote;
    return quote;
  }

  ParkingQuote _nothingDue(String id, ParkingSession session) => ParkingQuote(
        id: id,
        rate: session.charges.rate,
        sessionId: session.id,
        from: session.entryAt,
        until: _now,
        billableMinutes: 0,
        lines: const [QuoteLine(label: 'Nothing to pay', amount: Money.zero())],
        subtotal: const Money.zero(),
        tax: const Money.zero(),
        total: const Money.zero(),
        calculatedAt: _now,
        expiresAt: _now.add(const Duration(minutes: 10)),
      );

  @override
  Future<ParkingAvailability> checkAvailability({
    required ParkingUsage usage,
    required VehicleType vehicleType,
    required DateTime from,
    required DateTime until,
  }) async {
    await _backend.simulateLatency();
    final (_, society) = _member();
    if (!until.isAfter(from)) throw const ValidationException('The departure must be after the arrival.');
    return society.availability(usage: usage, type: vehicleType, from: from, until: until, now: _now);
  }

  @override
  Future<Paginated<ParkingSession>> getSessions(ParkingSessionQuery query) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final society = _isResident(user) ? _societyOf(user) : _guard().$2;
    final search = (query.search ?? '').trim().toUpperCase();
    final plate = VehicleNumber.normalize(query.search);
    final toExclusive = query.to == null ? null : Formatters.startOfDay(query.to!).add(const Duration(days: 1));
    final sessions = society.sessions.where((s) {
      if (!_sessionVisible(user, s)) return false;
      final inScope = _isResident(user) ||
          switch (query.scope) {
            SessionScope.active => s.status.isInside,
            SessionScope.overstay => s.status == ParkingSessionStatus.overstay,
            SessionScope.mine || SessionScope.history => true,
          };
      if (!inScope) return false;
      if (query.vehicleId != null && s.vehicle?.id != query.vehicleId) return false;
      if (query.category != null && s.category != query.category) return false;
      if (query.paidOnly && !s.charges.isChargeable) return false;
      if (query.from != null && s.entryAt.isBefore(Formatters.startOfDay(query.from!))) return false;
      if (toExclusive != null && !s.entryAt.isBefore(toExclusive)) return false;
      if (search.isNotEmpty) {
        final matches = (plate.isNotEmpty && s.vehicleNumber.contains(plate)) ||
            (s.flat?.label.toUpperCase().contains(search) ?? false) ||
            (s.slot?.number.toUpperCase().contains(search) ?? false) ||
            (s.visitorName?.toUpperCase().contains(search) ?? false);
        if (!matches) return false;
      }
      return true;
    }).map((s) => society.decorate(s, _now)).toList()
      ..sort((a, b) => b.entryAt.compareTo(a.entryAt));
    return Paginated.slice(sessions, page: query.page, pageSize: query.size);
  }

  @override
  Future<ParkingSession> getSession(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final society = _isResident(user) ? _societyOf(user) : _guard().$2;
    final session = _session(society, id);
    if (!_sessionVisible(user, session)) throw const ForbiddenException('This vehicle is not linked to your flat.');
    return society.decorate(session, _now);
  }

  bool _paymentVisible(AppUser user, MockParkingSociety society, ParkingPayment payment) {
    if (!_isResident(user)) return true;
    final flats = _flats(user);
    final sessionFlat = society.sessions.where((s) => s.id == payment.sessionId).firstOrNull?.flat;
    final permitFlat = society.permits.where((p) => p.id == payment.permitId).firstOrNull?.flat;
    return (sessionFlat != null && flats.contains(sessionFlat)) || (permitFlat != null && flats.contains(permitFlat));
  }

  @override
  Future<ParkingPayment> getPayment(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final society = _isResident(user) ? _societyOf(user) : _guard().$2;
    final payment = society.payments.where((p) => p.id == id).firstOrNull;
    if (payment == null) throw const NotFoundException('This payment record no longer exists.');
    if (!_paymentVisible(user, society, payment)) throw const ForbiddenException('This payment is not linked to your flat.');
    return payment;
  }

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
