import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../domain/home_setup.dart';

/// Wire format of `/api/v1/onboarding` (docs/HOME_SETUP_API.md).
///
/// Flat request (one of the user's flats):
/// ```json
/// { "id": "…", "society": { "id": "…", "name": "Greenwood Residency", "city": "Pune" },
///   "flat": { "id": "…", "tower": "A", "wing": null, "number": "1204", "label": "A-1204" },
///   "building": "Tower A", "relation": "TENANT", "occupancy": "TENANT", "occupancyStatus": "MOVING_IN",
///   "status": "PENDING", "rejectionReason": null, "ownerName": "Suresh Rao", "ownerMobile": "9876543210",
///   "selfRequested": true, "primary": false, "cancellable": true,
///   "documents": [ { "id": "…", "kind": "RENTAL_AGREEMENT", "name": "agreement.pdf",
///                    "contentType": "application/pdf", "sizeBytes": 12345, "url": "https://…" } ],
///   "createdAt": "2026-12-01T10:00:00Z", "approvedAt": null }
/// ```
abstract final class HomeSetupDto {
  static CountryOption country(Map<String, dynamic> json) =>
      CountryOption(name: json.reqString('name'), societies: json.intOr('societies', 0));

  static CityOption city(Map<String, dynamic> json) => CityOption(
        name: json.reqString('name'),
        state: json.optString('state'),
        societies: json.intOr('societies', 0),
        popular: json.boolOr('popular', false),
      );

  static SocietyOption society(Map<String, dynamic> json) => SocietyOption(
        id: json.reqString('id'),
        name: json.reqString('name'),
        address: json.optString('address'),
        city: json.optString('city'),
        state: json.optString('state'),
        pinCode: json.optString('pinCode'),
      );

  static BuildingOption building(Map<String, dynamic> json) => BuildingOption(
        id: json.reqString('id'),
        code: json.optString('code') ?? json.reqString('name'),
        name: json.optString('name') ?? json.reqString('code'),
      );

  static FlatOption flat(Map<String, dynamic> json) {
    final number = json.reqString('number');
    return FlatOption(
      id: json.reqString('id'),
      number: number,
      wing: json.optString('wing'),
      floor: json.intOr('floor', 0),
      label: json.optString('label') ?? number,
    );
  }

  static HomeRequest request(Map<String, dynamic> json) {
    final occupancy = json.optString('occupancy')?.toUpperCase();
    return HomeRequest(
      id: json.reqString('id'),
      society: SocietyRef.fromJson(json.reqObject('society')),
      flat: FlatRef.fromJson(json.reqObject('flat')),
      building: json.optString('building'),
      relation: enumFromWireOrNull(HomeRelation.values, json.optString('relation')),
      occupancyStatus: enumFromWireOrNull(HomeOccupancyStatus.values, json.optString('occupancyStatus')),
      isOwner: occupancy == 'OWNER',
      status: enumFromWire(HomeRequestStatus.values, json.optString('status'), HomeRequestStatus.pending),
      rejectionReason: json.optString('rejectionReason'),
      ownerName: json.optString('ownerName'),
      ownerMobile: json.optString('ownerMobile'),
      selfRequested: json.boolOr('selfRequested', false),
      primary: json.boolOr('primary', false),
      cancellable: json.boolOr('cancellable', false),
      documents: json
          .objectList('documents')
          .map((d) => HomeDocument(
                id: d.reqString('id'),
                name: d.optString('name') ?? 'Document',
                url: d.optString('url'),
                contentType: d.optString('contentType'),
              ))
          .toList(),
      createdAt: json.reqDate('createdAt'),
      approvedAt: json.optDate('approvedAt'),
    );
  }

  static Map<String, dynamic> requestToJson(NewHomeRequest request) => {
        'flatId': request.flatId,
        'relation': enumToWire(request.relation),
        'occupancyStatus': enumToWire(request.occupancyStatus),
        if (request.relation == HomeRelation.tenant && (request.ownerName?.trim().isNotEmpty ?? false))
          'ownerName': request.ownerName!.trim(),
        if (request.relation == HomeRelation.tenant && (request.ownerMobile?.trim().isNotEmpty ?? false))
          'ownerMobile': request.ownerMobile!.trim(),
      };
}

class HomeSetupRepositoryImpl implements HomeSetupRepository {
  HomeSetupRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<CountryOption>> getCountries() async =>
      (await _api.getList(ApiEndpoints.onboardingCountries)).map(HomeSetupDto.country).toList();

  @override
  Future<List<CityOption>> getCities({String? country, String? query}) async =>
      (await _api.getList(ApiEndpoints.onboardingCities, query: {'country': country, 'q': query}))
          .map(HomeSetupDto.city)
          .toList();

  @override
  Future<List<SocietyOption>> getSocieties({String? country, String? city, String? query}) async =>
      (await _api.getList(ApiEndpoints.onboardingSocieties, query: {'country': country, 'city': city, 'q': query}))
          .map(HomeSetupDto.society)
          .toList();

  @override
  Future<List<BuildingOption>> getBuildings(String societyId) async =>
      (await _api.getList(ApiEndpoints.onboardingBuildings(societyId))).map(HomeSetupDto.building).toList();

  @override
  Future<List<FlatOption>> getFlats(String buildingId, {String? query}) async =>
      (await _api.getList(ApiEndpoints.onboardingFlats(buildingId), query: {'q': query}))
          .map(HomeSetupDto.flat)
          .toList();

  @override
  Future<List<HomeRequest>> getMyHomes() async =>
      (await _api.getList(ApiEndpoints.flatRequests)).map(HomeSetupDto.request).toList();

  @override
  Future<HomeRequest> requestHome(NewHomeRequest request) async {
    final body = HomeSetupDto.requestToJson(request);
    final json = request.documents.isEmpty
        ? await _api.postJson(ApiEndpoints.flatRequests, body: body)
        : await _api.postMultipart(
            ApiEndpoints.flatRequests,
            data: body,
            fileList: ('documents', [for (final d in request.documents) (name: d.name, bytes: d.bytes)]),
          );
    return HomeSetupDto.request(json);
  }

  @override
  Future<void> cancelRequest(String id) => _api.delete(ApiEndpoints.flatRequest(id));

  @override
  Future<void> sendTestNotification() async {
    await _api.postJson(ApiEndpoints.testNotification);
  }
}
