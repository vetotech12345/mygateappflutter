import '../../../core/errors/app_exception.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../domain/app_user.dart';

/// Maps `/users/me` JSON. Adjust here once the backend contract is final.
///
/// ```json
/// {
///   "id": "u_1", "name": "Aarav Mehta", "mobile": "9876543210", "email": null,
///   "role": "RESIDENT", "status": "ACTIVE", "profileComplete": true,
///   "resident": { "society": {...}, "flats": [...], "primaryFlatId": "f_1",
///                 "occupancy": "OWNER", "familyMembers": [...] },
///   "guard": { "society": {...}, "gate": {...}, "shift": "...", "onDuty": true,
///              "permissions": ["VISITOR_ENTRY", "DELIVERY_ENTRY", "STAFF_ATTENDANCE"] }
/// }
/// ```
abstract final class AppUserDto {
  static AppUser fromJson(Map<String, dynamic> json) {
    final role = enumFromWire(UserRole.values, json.optString('role'), UserRole.unknown);
    final status = json.optString('status');
    final residentJson = json.optObject('resident');
    final guardJson = json.optObject('guard');
    return AppUser(
      id: json.reqString('id'),
      name: json.optString('name') ?? '',
      mobile: json.reqString('mobile'),
      email: json.optString('email'),
      role: role,
      isActive: status == null ? json.boolOr('active', true) : status.toUpperCase() == 'ACTIVE',
      isProfileComplete: json.boolOr('profileComplete', true),
      avatarUrl: json.optString('avatarUrl'),
      resident: residentJson == null ? null : _resident(residentJson),
      guard: guardJson == null ? null : _guard(guardJson),
      memberships: json.objectList('memberships').map(SocietyMembership.fromJson).toList(),
      activeSocietyId: json.optString('activeSocietyId'),
    );
  }

  static ResidentProfile _resident(Map<String, dynamic> json) {
    final flats = json.objectList('flats').map(FlatRef.fromJson).toList();
    final primaryId = json.optString('primaryFlatId');
    if (flats.isEmpty) {
      throw const ForbiddenException('No flat is linked to your account yet. Please contact your society office.');
    }
    return ResidentProfile(
      society: SocietyRef.fromJson(json.reqObject('society')),
      flats: flats,
      primaryFlat: flats.firstWhere((f) => f.id == primaryId, orElse: () => flats.first),
      occupancy: enumFromWire(OccupancyType.values, json.optString('occupancy'), OccupancyType.owner),
      familyMembers: json
          .objectList('familyMembers')
          .map((m) => FamilyMember(
                id: m.reqString('id'),
                name: m.reqString('name'),
                relation: m.optString('relation') ?? 'Family',
                mobile: m.optString('mobile'),
              ))
          .toList(),
    );
  }

  static GuardProfile _guard(Map<String, dynamic> json) {
    return GuardProfile(
      society: SocietyRef.fromJson(json.reqObject('society')),
      gate: GateRef.fromJson(json.reqObject('gate')),
      isOnDuty: json.boolOr('onDuty', false),
      shiftLabel: json.optString('shift'),
      permissions: json
          .stringList('permissions')
          .map((p) => enumFromWireOrNull(GuardPermission.values, p))
          .whereType<GuardPermission>()
          .toSet(),
    );
  }

  static Map<String, dynamic> toJson(AppUser user) {
    final resident = user.resident;
    final guard = user.guard;
    return {
      'id': user.id,
      'name': user.name,
      'mobile': user.mobile,
      'email': user.email,
      'role': enumToWire(user.role),
      'status': user.isActive ? 'ACTIVE' : 'INACTIVE',
      'profileComplete': user.isProfileComplete,
      'avatarUrl': user.avatarUrl,
      'activeSocietyId': user.activeSocietyId,
      'memberships': user.memberships.map((m) => m.toJson()).toList(),
      if (resident != null)
        'resident': {
          'society': resident.society.toJson(),
          'flats': resident.flats.map((f) => f.toJson()).toList(),
          'primaryFlatId': resident.primaryFlat.id,
          'occupancy': enumToWire(resident.occupancy),
          'familyMembers': resident.familyMembers
              .map((m) => {'id': m.id, 'name': m.name, 'relation': m.relation, 'mobile': m.mobile})
              .toList(),
        },
      if (guard != null)
        'guard': {
          'society': guard.society.toJson(),
          'gate': guard.gate.toJson(),
          'onDuty': guard.isOnDuty,
          'shift': guard.shiftLabel,
          'permissions': guard.permissions.map(enumToWire).toList(),
        },
    };
  }
}
