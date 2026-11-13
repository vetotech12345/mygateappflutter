import '../../../shared/models/paginated.dart';
import '../../vehicles/domain/vehicle_type.dart';
import 'guard_parking.dart';
import 'parking_common.dart';
import 'parking_models.dart';

/// Society parking. Every call is scoped by the backend to the caller's active
/// society, flats (residents) or duty and permissions (guards).
abstract interface class ParkingRepository {
  // ------------------------------------------------------------ shared

  Future<ParkingConfig> getConfig();

  Future<List<ParkingRate>> getRates({VehicleType? vehicleType});

  /// Fee estimate or exit charge calculated by the server.
  Future<ParkingQuote> createQuote(QuoteRequest request);

  Future<ParkingAvailability> checkAvailability({
    required ParkingUsage usage,
    required VehicleType vehicleType,
    required DateTime from,
    required DateTime until,
  });

  Future<Paginated<ParkingSession>> getSessions(ParkingSessionQuery query);

  Future<ParkingSession> getSession(String id);

  Future<ParkingPayment> getPayment(String id);

  // ---------------------------------------------------------- resident

  Future<ParkingSummary> getSummary();

  Future<List<ParkingAllocation>> getMyAllocations();

  Future<List<ParkingPermit>> getMyPermits();

  Future<Paginated<ParkingRequest>> getMyRequests(ParkingRequestQuery query);

  Future<ParkingRequest> createRequest(NewParkingRequest request);

  Future<ParkingRequest> cancelRequest(String id);

  /// Books visitor parking. Fails with `PARKING_UNAVAILABLE` when no slot is
  /// free in the requested window.
  Future<ParkingRequest> createVisitorRequest(NewVisitorParkingRequest request);

  Future<Paginated<ParkingPayment>> getPayments({int page = 0, int size = 20});

  // ------------------------------------------------------------- guard

  Future<GuardParkingDashboard> getGuardDashboard();

  Future<List<VehicleSearchResult>> searchVehicles({
    required String query,
    VehicleSearchField by = VehicleSearchField.vehicle,
    VehicleCategory? category,
  });

  Future<List<ParkingSlot>> getSlots({required String areaId});

  /// Server check of a vehicle at the gate. Never records anything.
  Future<VehicleVerification> verifyVehicle(String vehicleNumber);

  /// Records an entry for a verified vehicle. The idempotency key makes a
  /// retried request return the first result instead of a second entry.
  Future<ParkingSession> recordEntry(VehicleEntryRequest request, {required String idempotencyKey});

  /// Records cash / UPI collected at the gate against a server quote.
  Future<ParkingPayment> recordGatePayment(
    String sessionId,
    GatePaymentRequest request, {
    required String idempotencyKey,
  });

  /// Records the exit with the server's timestamp.
  Future<ParkingSession> closeSession(String sessionId, {required String idempotencyKey});
}
