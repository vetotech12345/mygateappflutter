import '../../../shared/models/paginated.dart';
import '../domain/vehicle.dart';
import 'vehicle_dto.dart';
import 'vehicle_remote_data_source.dart';

/// Real backend implementation, wired in with `--dart-define=PARKING_API=true`.
class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._remote);

  final VehicleRemoteDataSource _remote;

  @override
  Future<Paginated<Vehicle>> getVehicles({String? search, int page = 0, int size = 20}) async =>
      Paginated.fromSpringPage(await _remote.list({'q': search, 'page': page, 'size': size}), VehicleDto.fromJson);

  @override
  Future<Vehicle> getVehicle(String id) async => VehicleDto.fromJson(await _remote.get(id));

  @override
  Future<Vehicle> create(VehicleDraft draft) async => VehicleDto.fromJson(await _remote.create(VehicleDto.draftToJson(draft)));

  @override
  Future<Vehicle> update(String id, VehicleUpdate update) async =>
      VehicleDto.fromJson(await _remote.update(id, VehicleDto.updateToJson(update)));

  @override
  Future<Vehicle> submitForApproval(String id) async => VehicleDto.fromJson(await _remote.submit(id));
}
