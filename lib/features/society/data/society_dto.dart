import '../../../core/utils/json_reader.dart';
import '../domain/society.dart';

abstract final class SocietyDto {
  /// `GET /societies/my` (proposed).
  static SocietyProfile profile(Map<String, dynamic> json) => SocietyProfile(
        id: json.reqString('id'),
        code: json.optString('code'),
        name: json.reqString('name'),
        addressLine1: json.optString('addressLine1'),
        addressLine2: json.optString('addressLine2'),
        city: json.optString('city'),
        state: json.optString('state'),
        pinCode: json.optString('pinCode'),
        country: json.optString('country'),
        contactPhone: json.optString('contactPhone'),
        contactEmail: json.optString('contactEmail'),
        officeHours: json.optString('officeHours'),
        towers: json
            .objectList('towers')
            .map((t) => TowerSummary(
                  id: t.reqString('id'),
                  code: t.optString('code') ?? '',
                  name: t.optString('name') ?? 'Tower ${t.optString('code') ?? ''}',
                  floorCount: t.optInt('floorCount'),
                  wings: t
                      .objectList('wings')
                      .map((w) => w.optString('name'))
                      .whereType<String>()
                      .followedBy(t.stringList('wingNames'))
                      .toList(),
                ))
            .toList(),
      );

  /// `GET /flats/{id}` — exists on the backend (`FlatDtos.FlatResponse`).
  static FlatDetails flat(Map<String, dynamic> json) {
    final towerCode = json.optString('towerCode') ?? json.optString('tower') ?? '';
    final number = json.optString('flatNumber') ?? json.optString('number') ?? '';
    return FlatDetails(
      id: json.reqString('id'),
      towerCode: towerCode,
      towerName: json.optString('towerName'),
      wing: json.optString('wingName') ?? json.optString('wing'),
      floor: json.optInt('floorNumber'),
      number: number,
      label: json.optString('label') ?? '$towerCode-$number',
      flatType: json.optString('flatType'),
      areaSqft: json.optInt('areaSqft'),
      isActive: (json.optString('status') ?? 'ACTIVE').toUpperCase() == 'ACTIVE',
    );
  }
}
