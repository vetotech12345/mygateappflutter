import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/household_member.dart';
import 'family_dto.dart';

class FamilyRepositoryImpl implements FamilyRepository {
  FamilyRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<HouseholdMember>> getMembers(String flatId) async {
    final list = await _api.getList(ApiEndpoints.familyMembers(flatId));
    return list.map(FamilyDto.fromJson).toList();
  }

  @override
  Future<HouseholdMember> add(String flatId, FamilyMemberDraft draft) async =>
      FamilyDto.fromJson(await _api.postJson(ApiEndpoints.familyMembers(flatId), body: FamilyDto.toJson(draft)));

  @override
  Future<HouseholdMember> update(String flatId, String memberId, FamilyMemberDraft draft) async =>
      FamilyDto.fromJson(await _api.putJson(ApiEndpoints.familyMember(flatId, memberId), body: FamilyDto.toJson(draft)));

  @override
  Future<void> remove(String flatId, String memberId) => _api.delete(ApiEndpoints.familyMember(flatId, memberId));
}
