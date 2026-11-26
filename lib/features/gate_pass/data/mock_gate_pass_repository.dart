import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_family.dart';
import '../../../mock/mock_gate_passes.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/domain/app_user.dart';
import '../domain/gate_pass.dart';

/// DEVELOPMENT ONLY.
class MockGatePassRepository implements GatePassRepository {
  MockGatePassRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<GatePass>> getPasses({required GatePassScope scope, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    return Paginated.slice(_backend.gatePassesVisibleTo(user, scope), page: page, pageSize: size);
  }

  @override
  Future<GatePass> getPass(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final pass = _backend.gatePassById(id);
    if (!_backend.canSeeGatePass(user, pass)) throw const ForbiddenException('This gate pass belongs to another flat.');
    return pass;
  }

  @override
  Future<GatePass> findByCode(String code) async {
    await _backend.simulateLatency();
    _backend.requireGuard(permission: GuardPermission.visitorEntry);
    return _backend.findGatePassByCode(code);
  }

  @override
  Future<GatePass> create(NewGatePass pass) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final flat = _backend.anyFlatById(pass.flatId);
    if (!user.resident!.flats.contains(flat)) {
      throw const ForbiddenException('You can only create gate passes for your own flat.');
    }
    return _backend.createGatePass(flat, pass, createdBy: user);
  }

  @override
  Future<GatePass> cancel(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final pass = _backend.gatePassById(id);
    if (!user.resident!.flats.contains(pass.flat)) throw const ForbiddenException('This gate pass belongs to another flat.');
    return _backend.cancelGatePass(id, actor: user.displayName);
  }

  @override
  Future<GatePass> allowExit(String id) async {
    await _backend.simulateLatency();
    return _backend.allowGatePassExit(id, guard: _backend.requireGuard(permission: GuardPermission.visitorEntry));
  }

  @override
  Future<GatePass> reject(String id, {required String reason}) async {
    await _backend.simulateLatency();
    return _backend.rejectGatePass(id, guard: _backend.requireGuard(permission: GuardPermission.visitorEntry), reason: reason);
  }
}
