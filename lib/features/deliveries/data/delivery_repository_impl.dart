import '../../../shared/models/paginated.dart';
import '../domain/delivery.dart';
import 'delivery_dto.dart';
import 'delivery_remote_data_source.dart';

class DeliveryRepositoryImpl implements DeliveryRepository {
  DeliveryRepositoryImpl(this._remote);

  final DeliveryRemoteDataSource _remote;

  @override
  Future<Paginated<Delivery>> getDeliveries(DeliveryQuery query) async =>
      Paginated.fromSpringPage(await _remote.list(DeliveryDto.queryToParams(query)), DeliveryDto.fromJson);

  @override
  Future<Delivery> getDelivery(String id) async => DeliveryDto.fromJson(await _remote.get(id));

  @override
  Future<Delivery> create(NewDeliveryRequest request) async =>
      DeliveryDto.fromJson(await _remote.create(DeliveryDto.requestToJson(request)));

  @override
  Future<Delivery> approve(String id) async => DeliveryDto.fromJson(await _remote.approve(id));

  @override
  Future<Delivery> reject(String id) async => DeliveryDto.fromJson(await _remote.reject(id));

  @override
  Future<Delivery> leaveAtGate(String id) async => DeliveryDto.fromJson(await _remote.leaveAtGate(id));

  @override
  Future<Delivery> markEntry(String id) async => DeliveryDto.fromJson(await _remote.entry(id));

  @override
  Future<Delivery> markExit(String id) async => DeliveryDto.fromJson(await _remote.exit(id));
}
