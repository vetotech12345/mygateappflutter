import '../../../shared/models/paginated.dart';
import '../domain/emergency_alert.dart';
import 'emergency_alert_dto.dart';
import 'emergency_alert_remote_data_source.dart';

class EmergencyAlertRepositoryImpl implements EmergencyAlertRepository {
  EmergencyAlertRepositoryImpl(this._remote);

  final EmergencyAlertRemoteDataSource _remote;

  @override
  Future<Paginated<EmergencyAlert>> getAlerts({bool activeOnly = false, int page = 0, int size = 20}) async {
    final json = await _remote.list({if (activeOnly) 'active': true, 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, EmergencyAlertDto.fromJson);
  }

  @override
  Future<EmergencyAlert> getAlert(String id) async => EmergencyAlertDto.fromJson(await _remote.get(id));

  @override
  Future<EmergencyAlert> raise(NewEmergencyAlert alert) async =>
      EmergencyAlertDto.fromJson(await _remote.raise(EmergencyAlertDto.toJson(alert)));

  @override
  Future<EmergencyAlert> cancel(String id, {String? reason}) async => EmergencyAlertDto.fromJson(await _remote.cancel(id, reason));

  @override
  Future<EmergencyAlert> acknowledge(String id) async => EmergencyAlertDto.fromJson(await _remote.acknowledge(id));

  @override
  Future<EmergencyAlert> markResponding(String id) async => EmergencyAlertDto.fromJson(await _remote.respond(id));

  @override
  Future<EmergencyAlert> resolve(String id, {String? note}) async => EmergencyAlertDto.fromJson(await _remote.resolve(id, note));
}
