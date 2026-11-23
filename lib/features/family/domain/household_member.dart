import 'package:flutter/foundation.dart';

/// Most family members (besides the registered residents) a flat can have.
const maxFamilyMembers = 10;

/// How a family member is related to the flat's residents (`relation`).
enum FamilyRelation {
  spouse('Spouse'),
  son('Son'),
  daughter('Daughter'),
  father('Father'),
  mother('Mother'),
  brother('Brother'),
  sister('Sister'),
  grandparent('Grandparent'),
  inLaw('In-law'),
  relative('Relative'),
  other('Other');

  const FamilyRelation(this.label);

  final String label;
}

/// One person living in a flat.
///
/// Registered residents (owners / tenants) are added by the society office
/// and cannot be changed here. Family members are added by the residents;
/// with app access they get their own sign-in and act as residents of the
/// flat (visitor approvals, SOS alerts).
@immutable
class HouseholdMember {
  const HouseholdMember({
    required this.id,
    required this.name,
    this.relation,
    this.mobile,
    this.isMinor = false,
    this.hasAppAccess = false,
    this.userId,
    this.isRegisteredResident = false,
  });

  final String id;
  final String name;

  /// `null` for registered residents.
  final FamilyRelation? relation;
  final String? mobile;

  /// Under 18. Children cannot get their own app access.
  final bool isMinor;

  /// Can sign in to the app with [mobile].
  final bool hasAppAccess;

  /// Account id when the member can sign in; matches `AppUser.id`.
  final String? userId;

  /// Owner / tenant on the society's records. Read-only in the app.
  final bool isRegisteredResident;

  bool get canBeEdited => !isRegisteredResident;

  /// Reached during an SOS: by push with app access, otherwise by phone.
  bool get isReachable => mobile != null || hasAppAccess;
}

/// What a resident enters when adding or editing a family member.
@immutable
class FamilyMemberDraft {
  const FamilyMemberDraft({
    required this.name,
    required this.relation,
    this.mobile,
    this.isMinor = false,
    this.hasAppAccess = false,
  });

  final String name;
  final FamilyRelation relation;
  final String? mobile;
  final bool isMinor;
  final bool hasAppAccess;
}

abstract interface class FamilyRepository {
  /// Everyone living in [flatId], registered residents first.
  Future<List<HouseholdMember>> getMembers(String flatId);

  Future<HouseholdMember> add(String flatId, FamilyMemberDraft draft);

  Future<HouseholdMember> update(String flatId, String memberId, FamilyMemberDraft draft);

  /// Also removes the member's app access.
  Future<void> remove(String flatId, String memberId);
}
