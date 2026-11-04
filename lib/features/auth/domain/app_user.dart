import 'package:flutter/foundation.dart';

import '../../../shared/models/society_refs.dart';

/// Roles are assigned and enforced by the backend. The app only uses the role
/// it receives from `/users/me` to pick a dashboard.
enum UserRole { resident, guard, unknown }

enum OccupancyType { owner, tenant }

enum GuardPermission { visitorEntry, deliveryEntry, staffAttendance }

@immutable
class FamilyMember {
  const FamilyMember({required this.id, required this.name, required this.relation, this.mobile});

  final String id;
  final String name;
  final String relation;
  final String? mobile;
}

@immutable
class ResidentProfile {
  const ResidentProfile({
    required this.society,
    required this.flats,
    required this.primaryFlat,
    required this.occupancy,
    this.familyMembers = const [],
  });

  final SocietyRef society;

  /// All flats this resident is authorised to manage.
  final List<FlatRef> flats;
  final FlatRef primaryFlat;
  final OccupancyType occupancy;
  final List<FamilyMember> familyMembers;

  ResidentProfile copyWith({List<FamilyMember>? familyMembers}) => ResidentProfile(
        society: society,
        flats: flats,
        primaryFlat: primaryFlat,
        occupancy: occupancy,
        familyMembers: familyMembers ?? this.familyMembers,
      );
}

@immutable
class GuardProfile {
  const GuardProfile({
    required this.society,
    required this.gate,
    required this.isOnDuty,
    required this.permissions,
    this.shiftLabel,
  });

  final SocietyRef society;
  final GateRef gate;
  final bool isOnDuty;
  final Set<GuardPermission> permissions;

  /// e.g. "Day shift · 8:00 AM – 8:00 PM"
  final String? shiftLabel;

  bool can(GuardPermission permission) => permissions.contains(permission);

  GuardProfile copyWith({bool? isOnDuty}) => GuardProfile(
        society: society,
        gate: gate,
        isOnDuty: isOnDuty ?? this.isOnDuty,
        permissions: permissions,
        shiftLabel: shiftLabel,
      );
}

@immutable
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.mobile,
    required this.role,
    this.email,
    this.isActive = true,
    this.isProfileComplete = true,
    this.avatarUrl,
    this.resident,
    this.guard,
  });

  final String id;
  final String name;
  final String mobile;
  final String? email;
  final UserRole role;
  final bool isActive;

  /// False for first-time users who still need to finish profile setup.
  final bool isProfileComplete;
  final String? avatarUrl;
  final ResidentProfile? resident;
  final GuardProfile? guard;

  SocietyRef? get society => resident?.society ?? guard?.society;

  String get displayName => name.trim().isEmpty ? 'Resident' : name.trim();

  AppUser copyWith({
    String? name,
    String? email,
    bool clearEmail = false,
    bool? isProfileComplete,
    ResidentProfile? resident,
    GuardProfile? guard,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      mobile: mobile,
      email: clearEmail ? null : (email ?? this.email),
      role: role,
      isActive: isActive,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      avatarUrl: avatarUrl,
      resident: resident ?? this.resident,
      guard: guard ?? this.guard,
    );
  }
}
