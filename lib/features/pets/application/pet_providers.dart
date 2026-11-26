import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/mock_pet_repository.dart';
import '../data/pet_repository_impl.dart';
import '../domain/pet.dart';

final petRepositoryProvider = Provider<PetRepository>((ref) {
  return selectRepository<PetRepository>(
    ref,
    mock: MockPetRepository.new,
    real: () => PetRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

/// Pets of the resident's primary flat.
final myPetsProvider = FutureProvider.autoDispose<List<Pet>>((ref) async {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  final flat = ref.watch(currentUserProvider)?.resident?.primaryFlat;
  if (flat == null) return const [];
  return ref.watch(petRepositoryProvider).getPets(flat.id);
});

class PetActions {
  PetActions(this._ref);

  final Ref _ref;

  PetRepository get _repository => _ref.read(petRepositoryProvider);

  Future<Pet> add(String flatId, PetDraft draft) async => _done(await _repository.add(flatId, draft));

  Future<Pet> update(String flatId, String petId, PetDraft draft) async =>
      _done(await _repository.update(flatId, petId, draft));

  Future<void> remove(String flatId, String petId) async {
    await _repository.remove(flatId, petId);
    _ref.read(liveRefreshProvider.notifier).bump();
  }

  Pet _done(Pet pet) {
    _ref.read(liveRefreshProvider.notifier).bump();
    return pet;
  }
}

final petActionsProvider = Provider<PetActions>(PetActions.new);
