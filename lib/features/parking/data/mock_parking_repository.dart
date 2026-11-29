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

part 'mock_parking_resident_ops.dart';
part 'mock_parking_guard_ops.dart';

/// DEVELOPMENT ONLY. Simulates the parking backend described in
/// docs/PARKING_API_REQUIREMENTS.md, including its authorisation rules:
/// society scoping, flat ownership for residents, duty and `VEHICLE_ENTRY` for
/// guards, server-side verification before entry, server-priced quotes and
/// payment before exit.
///
/// Split for size: access rules and the endpoints both roles use live in
/// [_MockParkingBase]; resident and guard endpoints are mixins in
/// mock_parking_resident_ops.dart and mock_parking_guard_ops.dart.
class MockParkingRepository extends _MockParkingBase with _ResidentParkingOps, _GuardParkingOps {
  MockParkingRepository(super.backend);
}

abstract class _MockParkingBase implements ParkingRepository {
  _MockParkingBase(this._backend);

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

}
