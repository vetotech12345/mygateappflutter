// DEVELOPMENT ONLY. Family members of a flat in the mock backend: the
// household list, validation, and app access (a family member with access
// gets a resident account and can sign in with the demo OTP).

import '../core/errors/app_exception.dart';
import '../core/utils/validators.dart';
import '../features/auth/domain/app_user.dart';
import '../features/family/domain/household_member.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

void seedFamily(MockBackend b) {
  b.familyMembers['flat_A_1204'] = [
    const HouseholdMember(id: 'fm_1', name: 'Priya Mehta', relation: FamilyRelation.spouse, mobile: '9876543211'),
    const HouseholdMember(id: 'fm_2', name: 'Kabir Mehta', relation: FamilyRelation.son, isMinor: true),
    const HouseholdMember(id: 'fm_3', name: 'Lata Mehta', relation: FamilyRelation.mother, mobile: '9876543212'),
  ];
  // Children of flats without demo accounts, for the guard's kid exit list.
  b.familyMembers['flat_C_1101'] = [
    const HouseholdMember(id: 'fm_c1101_1', name: 'Kavya Menon', relation: FamilyRelation.mother, mobile: '9845012345'),
    const HouseholdMember(id: 'fm_c1101_2', name: 'Anaya Menon', relation: FamilyRelation.daughter, isMinor: true),
  ];
  b.familyMembers['flat_B_904'] = [
    const HouseholdMember(id: 'fm_b904_1', name: 'Rahul Sharma', relation: FamilyRelation.father, mobile: '9822334455'),
    const HouseholdMember(id: 'fm_b904_2', name: 'Ishaan Sharma', relation: FamilyRelation.son, isMinor: true),
  ];
}

extension MockFamily on MockBackend {
  /// Any flat the backend knows, including other societies' flats.
  FlatRef anyFlatById(String id) {
    for (final flat in [...flats, ...extraFlats]) {
      if (flat.id == id) return flat;
    }
    throw const NotFoundException('This flat no longer exists.');
  }

  /// Registered residents (accounts of the flat that are not family
  /// members), then family members in the order they were added.
  List<HouseholdMember> householdOf(FlatRef flat) {
    final family = familyMembers[flat.id] ?? const <HouseholdMember>[];
    final familyUserIds = family.map((m) => m.userId).whereType<String>().toSet();
    final registered = residentsOfFlat(flat)
        .where((a) => !familyUserIds.contains(a.user.id))
        .map((a) => HouseholdMember(
              id: 'res_${a.user.id}',
              name: a.user.displayName,
              mobile: a.user.mobile,
              hasAppAccess: true,
              userId: a.user.id,
              isRegisteredResident: true,
            ));
    return [...registered, ...family];
  }

  /// Names of the flat's people to alert in an emergency, except
  /// [exceptUserId]: family members with a phone or app access, and every
  /// other resident account.
  List<String> emergencyContactsOf(FlatRef flat, {String? exceptUserId}) => {
        for (final member in householdOf(flat))
          if (member.isReachable && (exceptUserId == null || member.userId != exceptUserId)) member.name,
      }.toList();

  HouseholdMember addFamilyMember(FlatRef flat, FamilyMemberDraft draft, {required AppUser addedBy}) {
    final members = familyMembers.putIfAbsent(flat.id, () => []);
    if (members.length >= maxFamilyMembers) {
      throw const ConflictException('A flat can have up to $maxFamilyMembers family members. Remove someone first.');
    }
    final clean = _validate(flat, draft);
    final id = nextId('fm');
    var member = HouseholdMember(
      id: id,
      name: clean.name,
      relation: clean.relation,
      mobile: clean.mobile,
      isMinor: clean.isMinor,
    );
    if (clean.hasAppAccess) member = _grantAccess(member, flat, addedBy);
    members.add(member);
    return member;
  }

  HouseholdMember updateFamilyMember(FlatRef flat, String memberId, FamilyMemberDraft draft, {required AppUser updatedBy}) {
    final members = familyMembers[flat.id] ?? const <HouseholdMember>[];
    final index = members.indexWhere((m) => m.id == memberId);
    if (index == -1) {
      if (memberId.startsWith('res_')) {
        throw const ForbiddenException('Registered residents are managed by the society office.');
      }
      throw const NotFoundException('This family member was already removed.');
    }
    final current = members[index];
    if (current.userId != null && current.userId == updatedBy.id) {
      throw const ForbiddenException('Ask another member of your flat to change your details.');
    }
    final clean = _validate(flat, draft, ignoreMemberId: memberId);
    var updated = HouseholdMember(
      id: current.id,
      name: clean.name,
      relation: clean.relation,
      mobile: clean.mobile,
      isMinor: clean.isMinor,
    );
    final account = current.userId == null ? null : accountById(current.userId!);
    if (clean.hasAppAccess) {
      if (account == null) {
        updated = _grantAccess(updated, flat, updatedBy);
      } else {
        // Keep the same sign-in; the name and number follow the record.
        account.user = account.user.copyWith(name: clean.name);
        if (account.user.mobile != clean.mobile) _replaceAccountMobile(account, clean.mobile!);
        updated = HouseholdMember(
          id: updated.id,
          name: updated.name,
          relation: updated.relation,
          mobile: updated.mobile,
          isMinor: updated.isMinor,
          hasAppAccess: true,
          userId: account.user.id,
        );
      }
    } else if (account != null) {
      _revokeAccess(account.user.id);
    }
    members[index] = updated;
    return updated;
  }

  void removeFamilyMember(FlatRef flat, String memberId, {required AppUser removedBy}) {
    final members = familyMembers[flat.id] ?? <HouseholdMember>[];
    final member = members.where((m) => m.id == memberId).firstOrNull;
    if (member == null) {
      if (memberId.startsWith('res_')) {
        throw const ForbiddenException('Registered residents are managed by the society office.');
      }
      throw const NotFoundException('This family member was already removed.');
    }
    if (member.userId != null && member.userId == removedBy.id) {
      throw const ForbiddenException('You cannot remove yourself. Ask another member of your flat.');
    }
    if (member.userId != null) _revokeAccess(member.userId!);
    members.removeWhere((m) => m.id == memberId);
  }

  // ---------------------------------------------------------------- helpers

  FamilyMemberDraft _validate(FlatRef flat, FamilyMemberDraft draft, {String? ignoreMemberId}) {
    final name = draft.name.trim();
    final mobile = Validators.normalizeMobile(draft.mobile);
    final others = (familyMembers[flat.id] ?? const <HouseholdMember>[]).where((m) => m.id != ignoreMemberId);
    final current = ignoreMemberId == null
        ? null
        : (familyMembers[flat.id] ?? const <HouseholdMember>[]).where((m) => m.id == ignoreMemberId).firstOrNull;

    final errors = <String, String>{};
    final nameError = Validators.personName(name);
    if (nameError != null) errors['name'] = nameError;
    if (mobile.isNotEmpty) {
      final mobileError = Validators.mobile(mobile);
      if (mobileError != null) {
        errors['mobile'] = mobileError;
      } else if (others.any((m) => m.mobile == mobile)) {
        errors['mobile'] = 'Another family member already uses this number';
      } else if (draft.hasAppAccess) {
        final owner = accountByMobile(mobile);
        if (owner != null && owner.user.id != current?.userId) {
          errors['mobile'] = 'This number already has a SafeGate account';
        }
      }
    }
    if (draft.hasAppAccess) {
      if (draft.isMinor) {
        errors['appAccess'] = 'Children cannot get their own app access';
      } else if (mobile.isEmpty) {
        errors['mobile'] = 'Add a mobile number to give app access';
      }
    }
    if (errors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', errors);

    return FamilyMemberDraft(
      name: name,
      relation: draft.relation,
      mobile: mobile.isEmpty ? null : mobile,
      isMinor: draft.isMinor,
      hasAppAccess: draft.hasAppAccess,
    );
  }

  /// Creates the member's resident account for [flat].
  HouseholdMember _grantAccess(HouseholdMember member, FlatRef flat, AppUser grantedBy) {
    final society = grantedBy.resident?.society ?? this.society;
    final userId = 'usr_${member.id}';
    accounts.add(MockAccount(AppUser(
      id: userId,
      name: member.name,
      mobile: member.mobile!,
      role: UserRole.resident,
      resident: ResidentProfile(
        society: society,
        flats: [flat],
        primaryFlat: flat,
        occupancy: grantedBy.resident?.occupancy ?? OccupancyType.owner,
      ),
      memberships: [
        SocietyMembership(societyId: society.id, societyName: society.name, roleCode: 'RESIDENT', status: MembershipStatus.active),
      ],
      activeSocietyId: society.id,
    )));
    return HouseholdMember(
      id: member.id,
      name: member.name,
      relation: member.relation,
      mobile: member.mobile,
      isMinor: member.isMinor,
      hasAppAccess: true,
      userId: userId,
    );
  }

  /// Deleting the account ends the member's session on the next request.
  void _revokeAccess(String userId) {
    accounts.removeWhere((a) => a.user.id == userId);
    if (sessionUserId == userId) sessionUserId = null;
  }

  void _replaceAccountMobile(MockAccount account, String mobile) {
    final user = account.user;
    account.user = AppUser(
      id: user.id,
      name: user.name,
      mobile: mobile,
      role: user.role,
      email: user.email,
      isActive: user.isActive,
      isProfileComplete: user.isProfileComplete,
      avatarUrl: user.avatarUrl,
      resident: user.resident,
      guard: user.guard,
      memberships: user.memberships,
      activeSocietyId: user.activeSocietyId,
    );
  }
}
