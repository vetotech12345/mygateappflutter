import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_parking_office.dart';
import '../../../mock/mock_parking_state.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/domain/app_user.dart';
import '../../parking/domain/parking_models.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_number.dart';

/// DEVELOPMENT ONLY. Enforces the vehicle rules the backend is expected to:
/// residents only see and change vehicles of their own flats, numbers are
/// unique per society, and every new or changed vehicle needs society-office
/// approval (simulated after `mockAutoResponseDelay`).
class MockVehicleRepository implements VehicleRepository {
  MockVehicleRepository(this._backend);

  final MockBackend _backend;

  DateTime get _now => _backend.now;

  (AppUser, MockParkingSociety) _resident() {
    final user = _backend.requireResident();
    final society = _backend.parking.forSociety(user.currentSocietyId);
    if (society == null) throw const FeatureUnavailableException('Parking is not set up for your society yet.');
    return (user, society);
  }

  bool _owns(AppUser user, Vehicle vehicle) => user.resident!.flats.contains(vehicle.flat);

  Vehicle _ownVehicle(AppUser user, MockParkingSociety society, String id) {
    final vehicle = society.vehicles.where((v) => v.id == id).firstOrNull;
    if (vehicle == null) throw const NotFoundException('This vehicle is not registered in your society.');
    if (!_owns(user, vehicle)) throw const ForbiddenException('This vehicle is not registered to your flat.');
    return vehicle;
  }

  @override
  Future<Paginated<Vehicle>> getVehicles({String? search, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final query = (search ?? '').trim().toLowerCase();
    final plate = VehicleNumber.normalize(search);
    final vehicles = society.vehicles.where((v) {
      if (!_owns(user, v)) return false;
      if (query.isEmpty) return true;
      return (plate.isNotEmpty && v.registrationNumber.contains(plate)) ||
          '${v.make ?? ''} ${v.model ?? ''} ${v.color ?? ''}'.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return Paginated.slice(vehicles, page: page, pageSize: size);
  }

  @override
  Future<Vehicle> getVehicle(String id) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    return _ownVehicle(user, society, id);
  }

  @override
  Future<Vehicle> create(VehicleDraft draft) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final flat = user.resident!.flats.where((f) => f.id == draft.flatId).firstOrNull;
    if (flat == null) throw const ForbiddenException('You can only register vehicles for your own flat.');
    final number = _validNumber(draft.registrationNumber);
    _ensureUnique(society, number);
    final count = society.vehicles.where((v) => v.flat == flat && v.isActive).length;
    if (count >= society.policy.maxVehiclesPerFlat) {
      throw ValidationException(
        '${flat.label} already has ${Formatters.plural(count, 'vehicle')}, the maximum your society allows.',
        const {},
        'VEHICLE_LIMIT_REACHED',
      );
    }
    final vehicle = Vehicle(
      id: _backend.nextId('veh'),
      registrationNumber: number,
      vehicleType: draft.vehicleType,
      make: _clean(draft.make),
      model: _clean(draft.model),
      color: _clean(draft.color),
      society: society.society,
      flat: flat,
      ownerName: user.displayName,
      registration: VehicleRegistration(
        status: draft.submitForApproval ? VehicleRegistrationStatus.pending : VehicleRegistrationStatus.notSubmitted,
        submittedAt: draft.submitForApproval ? _now : null,
      ),
      createdAt: _now,
    );
    society.vehicles.insert(0, vehicle);
    if (draft.submitForApproval) _scheduleReview(society, vehicle.id);
    return vehicle;
  }

  @override
  Future<Vehicle> update(String id, VehicleUpdate update) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final vehicle = _ownVehicle(user, society, id);
    String? number;
    if (update.registrationNumber != null) {
      number = _validNumber(update.registrationNumber!);
      if (number != vehicle.registrationNumber) _ensureUnique(society, number);
    }
    final identityChanged = update.changesIdentityOf(vehicle);
    final sendBack = identityChanged && vehicle.status != VehicleRegistrationStatus.notSubmitted;
    final deactivated = update.isActive == false && vehicle.isActive;
    final updated = vehicle.copyWith(
      registrationNumber: number,
      vehicleType: update.vehicleType,
      make: update.make?.trim(),
      model: update.model?.trim(),
      color: update.color?.trim(),
      isActive: update.isActive,
      registration: sendBack
          ? VehicleRegistration(status: VehicleRegistrationStatus.pending, submittedAt: _now)
          : null,
      updatedAt: _now,
    );
    society.replaceVehicle(updated);
    if (sendBack || deactivated) {
      // The slot stays reserved for the flat but cannot be used until the
      // vehicle is approved again / reactivated.
      for (var i = 0; i < society.allocations.length; i++) {
        final allocation = society.allocations[i];
        if (allocation.vehicle?.id == id && allocation.status == AllocationStatus.active) {
          society.allocations[i] = allocation.copyWith(status: AllocationStatus.suspended, vehicle: updated.toRef());
        }
      }
    }
    final reactivated = update.isActive == true && !vehicle.isActive;
    if (reactivated && !sendBack && updated.status == VehicleRegistrationStatus.approved) {
      for (var i = 0; i < society.allocations.length; i++) {
        final allocation = society.allocations[i];
        if (allocation.vehicle?.id == id && allocation.status == AllocationStatus.suspended) {
          society.allocations[i] = allocation.copyWith(status: AllocationStatus.active);
        }
      }
    }
    if (sendBack) _scheduleReview(society, id);
    return updated;
  }

  @override
  Future<Vehicle> submitForApproval(String id) async {
    await _backend.simulateLatency();
    final (user, society) = _resident();
    final vehicle = _ownVehicle(user, society, id);
    if (!vehicle.canSubmitForApproval) {
      throw const ConflictException('Only saved or rejected vehicles can be sent for approval.');
    }
    final updated = vehicle.copyWith(
      registration: VehicleRegistration(status: VehicleRegistrationStatus.pending, submittedAt: _now),
      updatedAt: _now,
    );
    society.replaceVehicle(updated);
    _scheduleReview(society, id);
    return updated;
  }

  String _validNumber(String raw) {
    final number = VehicleNumber.normalize(raw);
    // The server accepts any plausible plate; the society format is checked
    // in the form (residents can opt out for temporary/foreign plates).
    if (!VehicleNumber.isValid(number, VehicleNumberFormat.generic)) {
      throw const ValidationException(
        'Enter a valid vehicle number.',
        {'registrationNumber': 'Enter a valid vehicle number'},
      );
    }
    return number;
  }

  void _ensureUnique(MockParkingSociety society, String number) {
    if (society.vehicleByNumber(number) != null) {
      throw ConflictException(
        '${VehicleNumber.display(number)} is already registered in this society. '
        'Contact the society office if this is your vehicle.',
        'VEHICLE_ALREADY_REGISTERED',
      );
    }
  }

  void _scheduleReview(MockParkingSociety society, String vehicleId) {
    final delay = _backend.autoResponseDelay;
    if (delay == null) return;
    _backend.schedule(delay * 2, () {
      final current = society.vehicles.where((v) => v.id == vehicleId).firstOrNull;
      if (current?.status == VehicleRegistrationStatus.pending) _backend.approveVehicle(society, vehicleId);
    });
  }

  static String? _clean(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
