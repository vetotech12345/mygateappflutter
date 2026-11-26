import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_family.dart';
import '../../../mock/mock_pets.dart';
import '../../../shared/models/society_refs.dart';
import '../domain/pet.dart';

/// DEVELOPMENT ONLY.
class MockPetRepository implements PetRepository {
  MockPetRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<List<Pet>> getPets(String flatId) async {
    await _backend.simulateLatency();
    return _backend.petsOf(_ownFlat(flatId));
  }

  @override
  Future<Pet> add(String flatId, PetDraft draft) async {
    await _backend.simulateLatency();
    return _backend.addPet(_ownFlat(flatId), draft);
  }

  @override
  Future<Pet> update(String flatId, String petId, PetDraft draft) async {
    await _backend.simulateLatency();
    return _backend.updatePet(_ownFlat(flatId), petId, draft);
  }

  @override
  Future<void> remove(String flatId, String petId) async {
    await _backend.simulateLatency();
    _backend.removePet(_ownFlat(flatId), petId);
  }

  FlatRef _ownFlat(String flatId) {
    final user = _backend.requireResident();
    final flat = _backend.anyFlatById(flatId);
    if (!user.resident!.flats.contains(flat)) throw const ForbiddenException('You can only manage pets of your own flat.');
    return flat;
  }
}
