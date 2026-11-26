import '../../../core/utils/json_reader.dart';
import '../domain/household_member.dart';

/// ```json
/// { "id": "fm_1", "name": "Priya Mehta", "relation": "SPOUSE", "mobile": "9876543211",
///   "minor": false, "appAccess": true, "userId": "u_7", "registeredResident": false }
/// ```
abstract final class FamilyDto {
  static HouseholdMember fromJson(Map<String, dynamic> json) {
    final registered = json.boolOr('registeredResident', false);
    return HouseholdMember(
      id: json.reqString('id'),
      name: json.reqString('name'),
      relation: registered ? null : enumFromWire(FamilyRelation.values, json.optString('relation'), FamilyRelation.other),
      mobile: json.optString('mobile'),
      isMinor: json.boolOr('minor', false),
      hasAppAccess: json.boolOr('appAccess', false),
      userId: json.optString('userId'),
      isRegisteredResident: registered,
    );
  }

  static Map<String, dynamic> toJson(FamilyMemberDraft draft) => {
        'name': draft.name.trim(),
        'relation': enumToWire(draft.relation),
        'mobile': (draft.mobile?.isEmpty ?? true) ? null : draft.mobile,
        'minor': draft.isMinor,
        'appAccess': draft.hasAppAccess,
      };
}
