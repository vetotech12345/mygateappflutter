import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../domain/guard_parking.dart';
import '../domain/parking_common.dart';
import '../domain/parking_models.dart';
import '../domain/parking_repository.dart';
import 'parking_dto.dart';
import 'parking_json.dart';
import 'parking_remote_data_source.dart';

/// Real backend implementation. Only wired in when the app is built with
/// `--dart-define=PARKING_API=true` (see docs/PARKING_API_REQUIREMENTS.md).
class ParkingRepositoryImpl implements ParkingRepository {
  ParkingRepositoryImpl(this._remote);

  final ParkingRemoteDataSource _remote;

  @override
  Future<ParkingConfig> getConfig() async => ParkingDto.config(await _remote.config());

  @override
  Future<List<ParkingRate>> getRates({VehicleType? vehicleType}) async {
    final rows = await _remote.rates({'vehicleType': vehicleType == null ? null : enumToWire(vehicleType)});
    return rows.map(ParkingDto.rate).toList();
  }

  @override
  Future<ParkingQuote> createQuote(QuoteRequest request) async =>
      ParkingDto.quote(await _remote.quote(ParkingDto.quoteRequestToJson(request)));

  @override
  Future<ParkingAvailability> checkAvailability({
    required ParkingUsage usage,
    required VehicleType vehicleType,
    required DateTime from,
    required DateTime until,
  }) async {
    final json = await _remote.availability({
      'usage': enumToWire(usage),
      'vehicleType': enumToWire(vehicleType),
      'from': ParkingJson.date(from),
      'until': ParkingJson.date(until),
    });
    return ParkingDto.availability(json);
  }

  @override
  Future<Paginated<ParkingSession>> getSessions(ParkingSessionQuery query) async =>
      Paginated.fromSpringPage(await _remote.sessions(ParkingDto.sessionQuery(query)), ParkingDto.session);

  @override
  Future<ParkingSession> getSession(String id) async => ParkingDto.session(await _remote.session(id));

  @override
  Future<ParkingPayment> getPayment(String id) async => ParkingDto.payment(await _remote.payment(id));

  @override
  Future<ParkingSummary> getSummary() async => ParkingDto.summary(await _remote.summary());

  @override
  Future<List<ParkingAllocation>> getMyAllocations() async =>
      (await _remote.myAllocations()).map(ParkingDto.allocation).toList();

  @override
  Future<List<ParkingPermit>> getMyPermits() async => (await _remote.myPermits()).map(ParkingDto.permit).toList();

  @override
  Future<Paginated<ParkingRequest>> getMyRequests(ParkingRequestQuery query) async =>
      Paginated.fromSpringPage(await _remote.myRequests(ParkingDto.requestQuery(query)), ParkingDto.request);

  @override
  Future<ParkingRequest> createRequest(NewParkingRequest request) async =>
      ParkingDto.request(await _remote.createRequest(ParkingDto.newRequestToJson(request)));

  @override
  Future<ParkingRequest> cancelRequest(String id) async => ParkingDto.request(await _remote.cancelRequest(id));

  @override
  Future<ParkingRequest> createVisitorRequest(NewVisitorParkingRequest request) async =>
      ParkingDto.request(await _remote.createVisitorRequest(ParkingDto.visitorRequestToJson(request)));

  @override
  Future<Paginated<ParkingPayment>> getPayments({int page = 0, int size = 20}) async =>
      Paginated.fromSpringPage(await _remote.payments({'page': page, 'size': size}), ParkingDto.payment);

  @override
  Future<GuardParkingDashboard> getGuardDashboard() async => ParkingDto.guardDashboard(await _remote.guardDashboard());

  @override
  Future<List<VehicleSearchResult>> searchVehicles({
    required String query,
    VehicleSearchField by = VehicleSearchField.vehicle,
    VehicleCategory? category,
  }) async {
    final rows = await _remote.searchVehicles(ParkingDto.searchQuery(query, by, category));
    return rows.map(ParkingDto.searchResult).toList();
  }

  @override
  Future<List<ParkingSlot>> getSlots({required String areaId}) async =>
      (await _remote.slots(areaId)).map(ParkingDto.slot).toList();

  @override
  Future<VehicleVerification> verifyVehicle(String vehicleNumber) async =>
      ParkingDto.verification(await _remote.verify(vehicleNumber));

  @override
  Future<ParkingSession> recordEntry(VehicleEntryRequest request, {required String idempotencyKey}) async =>
      ParkingDto.session(await _remote.recordEntry(ParkingDto.entryToJson(request), idempotencyKey));

  @override
  Future<ParkingPayment> recordGatePayment(
    String sessionId,
    GatePaymentRequest request, {
    required String idempotencyKey,
  }) async =>
      ParkingDto.payment(await _remote.recordPayment(sessionId, ParkingDto.gatePaymentToJson(request), idempotencyKey));

  @override
  Future<ParkingSession> closeSession(String sessionId, {required String idempotencyKey}) async =>
      ParkingDto.session(await _remote.close(sessionId, idempotencyKey));
}
