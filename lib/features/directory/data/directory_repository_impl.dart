import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../domain/directory.dart';

/// Contacts: `[ { "id", "name", "role", "phone", "category": "SECURITY" } ]`.
/// Residents: page of `{ "userId", "name", "flat": {...}, "mobile": null }`.
/// Listing: `{ "showMobile": false }`.
abstract final class DirectoryDto {
  static SocietyContact contactFromJson(Map<String, dynamic> json) => SocietyContact(
        id: json.reqString('id'),
        name: json.reqString('name'),
        role: json.optString('role') ?? '',
        phone: json.reqString('phone'),
        category: enumFromWire(ContactCategory.values, json.optString('category'), ContactCategory.office),
      );

  static DirectoryEntry entryFromJson(Map<String, dynamic> json) => DirectoryEntry(
        userId: json.optString('userId'),
        name: json.reqString('name'),
        flat: FlatRef.fromJson(json.reqObject('flat')),
        mobile: json.optString('mobile'),
      );
}

class DirectoryRepositoryImpl implements DirectoryRepository {
  DirectoryRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<SocietyContact>> getContacts() async =>
      (await _api.getList(ApiEndpoints.societyContacts)).map(DirectoryDto.contactFromJson).toList();

  @override
  Future<Paginated<DirectoryEntry>> getResidents({String? query, int page = 0, int size = 50}) async {
    final json = await _api.getJson(ApiEndpoints.directoryResidents, query: {'q': query, 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, DirectoryDto.entryFromJson);
  }

  @override
  Future<bool> getShowMyNumber() async => (await _api.getJson(ApiEndpoints.myDirectoryListing)).boolOr('showMobile', false);

  @override
  Future<bool> setShowMyNumber(bool show) async =>
      (await _api.putJson(ApiEndpoints.myDirectoryListing, body: {'showMobile': show})).boolOr('showMobile', show);
}
