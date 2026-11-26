import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_family.dart';
import '../../../mock/mock_kid_passes.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/domain/app_user.dart';
import '../domain/kid_exit_pass.dart';

/// DEVELOPMENT ONLY.
class MockKidPassRepository implements KidPassRepository {
  MockKidPassRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<KidExitPass>> getPasses({required KidPassScope scope, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    return Paginated.slice(_backend.kidPassesVisibleTo(user, scope), page: page, pageSize: size);
  }

  @override
  Future<KidExitPass> getPass(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final pass = _backend.kidPassById(id);
    if (!_backend.canSeeKidPass(user, pass)) throw const ForbiddenException('This pass belongs to another flat.');
    return pass;
  }

  @override
  Future<KidExitPass> create(NewKidExitPass pass) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final flat = _backend.anyFlatById(pass.flatId);
    if (!user.resident!.flats.contains(flat)) {
      throw const ForbiddenException('You can only create passes for children of your own flat.');
    }
    return _backend.createKidPass(flat, pass, createdBy: user);
  }

  @override
  Future<KidExitPass> cancel(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final pass = _backend.kidPassById(id);
    if (!user.resident!.flats.contains(pass.flat)) throw const ForbiddenException('This pass belongs to another flat.');
    return _backend.cancelKidPass(id, actor: user.displayName);
  }

  @override
  Future<KidExitPass> markExit(String id) async {
    await _backend.simulateLatency();
    return _backend.markKidExit(id, guard: _backend.requireGuard(permission: GuardPermission.visitorEntry));
  }

  @override
  Future<KidExitPass> markReturn(String id) async {
    await _backend.simulateLatency();
    return _backend.markKidReturn(id, guard: _backend.requireGuard(permission: GuardPermission.visitorEntry));
  }
}
