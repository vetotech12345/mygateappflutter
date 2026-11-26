import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/pet.dart';
import 'pet_dto.dart';

class PetRepositoryImpl implements PetRepository {
  PetRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Pet>> getPets(String flatId) async =>
      (await _api.getList(ApiEndpoints.pets(flatId))).map(PetDto.fromJson).toList();

  @override
  Future<Pet> add(String flatId, PetDraft draft) async =>
      PetDto.fromJson(await _api.postJson(ApiEndpoints.pets(flatId), body: PetDto.toJson(draft)));

  @override
  Future<Pet> update(String flatId, String petId, PetDraft draft) async =>
      PetDto.fromJson(await _api.putJson(ApiEndpoints.pet(flatId, petId), body: PetDto.toJson(draft)));

  @override
  Future<void> remove(String flatId, String petId) => _api.delete(ApiEndpoints.pet(flatId, petId));
}
