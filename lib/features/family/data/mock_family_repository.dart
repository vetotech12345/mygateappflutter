import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_family.dart';
import '../../../shared/models/society_refs.dart';
import '../../auth/domain/app_user.dart';
import '../domain/household_member.dart';

/// DEVELOPMENT ONLY.
class MockFamilyRepository implements FamilyRepository {
  MockFamilyRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<List<HouseholdMember>> getMembers(String flatId) async {
    await _backend.simulateLatency();
    return _backend.householdOf(_ownFlat(_backend.requireResident(), flatId));
  }

  @override
  Future<HouseholdMember> add(String flatId, FamilyMemberDraft draft) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    return _backend.addFamilyMember(_ownFlat(user, flatId), draft, addedBy: user);
  }

  @override
  Future<HouseholdMember> update(String flatId, String memberId, FamilyMemberDraft draft) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    return _backend.updateFamilyMember(_ownFlat(user, flatId), memberId, draft, updatedBy: user);
  }

  @override
  Future<void> remove(String flatId, String memberId) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    _backend.removeFamilyMember(_ownFlat(user, flatId), memberId, removedBy: user);
  }

  FlatRef _ownFlat(AppUser user, String flatId) {
    final flat = _backend.anyFlatById(flatId);
    if (!user.resident!.flats.contains(flat)) {
      throw const ForbiddenException('You can only manage the family of your own flat.');
    }
    return flat;
  }
}
