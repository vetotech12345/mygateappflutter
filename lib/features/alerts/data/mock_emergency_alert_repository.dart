import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_emergency_alerts.dart';
import '../../../shared/models/paginated.dart';
import '../domain/emergency_alert.dart';

/// DEVELOPMENT ONLY.
class MockEmergencyAlertRepository implements EmergencyAlertRepository {
  MockEmergencyAlertRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<EmergencyAlert>> getAlerts({bool activeOnly = false, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    return Paginated.slice(_backend.alertsVisibleTo(user, activeOnly: activeOnly), page: page, pageSize: size);
  }

  @override
  Future<EmergencyAlert> getAlert(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final alert = _backend.alertById(id);
    if (!_backend.canSeeAlert(user, alert)) throw const ForbiddenException('This alert belongs to another flat.');
    return alert;
  }

  @override
  Future<EmergencyAlert> raise(NewEmergencyAlert alert) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final flat = _backend.flatById(alert.flatId);
    if (!user.resident!.flats.contains(flat)) {
      throw const ForbiddenException('You can only raise alerts for your own flat.');
    }
    return _backend.raiseAlert(
      flat: flat,
      category: alert.category,
      raisedById: user.id,
      raisedByName: user.displayName,
      raisedByMobile: user.mobile,
      note: alert.note,
    );
  }

  @override
  Future<EmergencyAlert> cancel(String id, {String? reason}) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final alert = _backend.alertById(id);
    if (!user.resident!.flats.contains(alert.flat)) {
      throw const ForbiddenException('Only residents of this flat can cancel the alert.');
    }
    return _backend.cancelAlert(id, actor: user.displayName, reason: reason);
  }

  @override
  Future<EmergencyAlert> acknowledge(String id) async {
    await _backend.simulateLatency();
    return _backend.acknowledgeAlert(id, guard: _backend.requireGuard());
  }

  @override
  Future<EmergencyAlert> markResponding(String id) async {
    await _backend.simulateLatency();
    return _backend.respondToAlert(id, guard: _backend.requireGuard());
  }

  @override
  Future<EmergencyAlert> resolve(String id, {String? note}) async {
    await _backend.simulateLatency();
    return _backend.resolveAlert(id, guard: _backend.requireGuard(), note: note);
  }
}
