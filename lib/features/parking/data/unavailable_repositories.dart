import '../../../core/errors/app_exception.dart';
import '../../../shared/models/paginated.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../domain/guard_parking.dart';
import '../domain/parking_common.dart';
import '../domain/parking_models.dart';
import '../domain/parking_repository.dart';

/// Shown when a real-API build runs against a backend without the parking
/// APIs (`PARKING_API` not enabled). Nothing is requested from the server and
/// nothing is simulated.
const parkingUnavailable = FeatureUnavailableException(
  "Parking and vehicle management isn't enabled on your society's server yet. "
  'Please contact your society office.',
);

Never _unavailable() => throw parkingUnavailable;

class UnavailableParkingRepository implements ParkingRepository {
  const UnavailableParkingRepository();

  @override
  Future<ParkingConfig> getConfig() async => _unavailable();

  @override
  Future<List<ParkingRate>> getRates({VehicleType? vehicleType}) async => _unavailable();

  @override
  Future<ParkingQuote> createQuote(QuoteRequest request) async => _unavailable();

  @override
  Future<ParkingAvailability> checkAvailability({
    required ParkingUsage usage,
    required VehicleType vehicleType,
    required DateTime from,
    required DateTime until,
  }) async =>
      _unavailable();

  @override
  Future<Paginated<ParkingSession>> getSessions(ParkingSessionQuery query) async => _unavailable();

  @override
  Future<ParkingSession> getSession(String id) async => _unavailable();

  @override
  Future<ParkingPayment> getPayment(String id) async => _unavailable();

  @override
  Future<ParkingSummary> getSummary() async => _unavailable();

  @override
  Future<List<ParkingAllocation>> getMyAllocations() async => _unavailable();

  @override
  Future<List<ParkingPermit>> getMyPermits() async => _unavailable();

  @override
  Future<Paginated<ParkingRequest>> getMyRequests(ParkingRequestQuery query) async => _unavailable();

  @override
  Future<ParkingRequest> createRequest(NewParkingRequest request) async => _unavailable();

  @override
  Future<ParkingRequest> cancelRequest(String id) async => _unavailable();

  @override
  Future<ParkingRequest> createVisitorRequest(NewVisitorParkingRequest request) async => _unavailable();

  @override
  Future<Paginated<ParkingPayment>> getPayments({int page = 0, int size = 20}) async => _unavailable();

  @override
  Future<GuardParkingDashboard> getGuardDashboard() async => _unavailable();

  @override
  Future<List<VehicleSearchResult>> searchVehicles({
    required String query,
    VehicleSearchField by = VehicleSearchField.vehicle,
    VehicleCategory? category,
  }) async =>
      _unavailable();

  @override
  Future<List<ParkingSlot>> getSlots({required String areaId}) async => _unavailable();

  @override
  Future<VehicleVerification> verifyVehicle(String vehicleNumber) async => _unavailable();

  @override
  Future<ParkingSession> recordEntry(VehicleEntryRequest request, {required String idempotencyKey}) async =>
      _unavailable();

  @override
  Future<ParkingPayment> recordGatePayment(
    String sessionId,
    GatePaymentRequest request, {
    required String idempotencyKey,
  }) async =>
      _unavailable();

  @override
  Future<ParkingSession> closeSession(String sessionId, {required String idempotencyKey}) async => _unavailable();
}

class UnavailableVehicleRepository implements VehicleRepository {
  const UnavailableVehicleRepository();

  @override
  Future<Paginated<Vehicle>> getVehicles({String? search, int page = 0, int size = 20}) async => _unavailable();

  @override
  Future<Vehicle> getVehicle(String id) async => _unavailable();

  @override
  Future<Vehicle> create(VehicleDraft draft) async => _unavailable();

  @override
  Future<Vehicle> update(String id, VehicleUpdate update) async => _unavailable();

  @override
  Future<Vehicle> submitForApproval(String id) async => _unavailable();
}
