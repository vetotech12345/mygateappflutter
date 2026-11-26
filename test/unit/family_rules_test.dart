import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/alerts/data/mock_emergency_alert_repository.dart';
import 'package:society_app/features/alerts/domain/emergency_alert.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/family/data/family_dto.dart';
import 'package:society_app/features/family/data/mock_family_repository.dart';
import 'package:society_app/features/family/domain/household_member.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/mock/mock_backend.dart';
import 'package:society_app/mock/mock_simulator.dart';

import '../helpers/test_harness.dart';

const _flatId = 'flat_A_1204';

void main() {
  late MockBackend backend;
  late MockFamilyRepository family;

  setUp(() {
    backend = MockBackend(latency: Duration.zero);
    family = MockFamilyRepository(backend);
    backend.sessionUserId = residentId;
  });
  tearDown(() => backend.dispose());

  Future<HouseholdMember> addBrother({String? mobile = '9811122233', bool access = false, bool minor = false}) =>
      family.add(_flatId, FamilyMemberDraft(
        name: 'Rohit Mehta',
        relation: FamilyRelation.brother,
        mobile: mobile,
        hasAppAccess: access,
        isMinor: minor,
      ));

  Future<void> expectFieldError(Future<Object?> future, String field, String message) => expectLater(
        future,
        throwsA(isA<ValidationException>().having((e) => e.fieldErrors[field], field, message)),
      );

  test('the household lists the registered resident first, then the family', () async {
    final members = await family.getMembers(_flatId);
    expect(members.map((m) => m.name), ['Aarav Mehta', 'Priya Mehta', 'Kabir Mehta', 'Lata Mehta']);

    final aarav = members.first;
    expect(aarav.isRegisteredResident, isTrue);
    expect(aarav.userId, residentId);
    expect(aarav.canBeEdited, isFalse);
    expect(members[2].isMinor, isTrue);
    expect(members.skip(1).every((m) => !m.hasAppAccess), isTrue);
  });

  test('new members are validated like the backend would', () async {
    await expectFieldError(
      family.add(_flatId, const FamilyMemberDraft(name: ' ', relation: FamilyRelation.other)),
      'name',
      'Name is required',
    );
    await expectFieldError(addBrother(mobile: '12345'), 'mobile', 'Mobile number must be 10 digits');
    await expectFieldError(addBrother(mobile: '9876543211'), 'mobile', 'Another family member already uses this number');
    await expectFieldError(addBrother(mobile: null, access: true), 'mobile', 'Add a mobile number to give app access');
    await expectFieldError(addBrother(access: true, minor: true), 'appAccess', 'Children cannot get their own app access');
    // The guard's number already signs in to SafeGate.
    await expectFieldError(addBrother(mobile: '9876500001', access: true), 'mobile', 'This number already has a SafeGate account');
  });

  test('app access creates a resident account for the flat that receives its gate requests', () async {
    final rohit = await addBrother(access: true);
    expect(rohit.hasAppAccess, isTrue);

    final account = backend.accountByMobile('9811122233');
    expect(account, isNotNull);
    expect(account!.user.id, rohit.userId);
    expect(account.user.role, UserRole.resident);
    expect(account.user.resident!.primaryFlat.id, _flatId);

    backend.simulateVisitorAtGate(backend.flatById(_flatId));
    expect(backend.notificationsFor(rohit.userId!).first.type, NotificationType.visitorApprovalRequest);
  });

  test('turning access off or removing the member deletes the account and ends their session', () async {
    final rohit = await addBrother(access: true);
    backend.sessionUserId = residentId;
    await family.update(
      _flatId,
      rohit.id,
      const FamilyMemberDraft(name: 'Rohit Mehta', relation: FamilyRelation.brother, mobile: '9811122233'),
    );
    expect(backend.accountByMobile('9811122233'), isNull);

    final priya = await family.update(
      _flatId,
      'fm_1',
      const FamilyMemberDraft(name: 'Priya Mehta', relation: FamilyRelation.spouse, mobile: '9876543211', hasAppAccess: true),
    );
    expect(backend.accountById(priya.userId!), isNotNull);
    await family.remove(_flatId, 'fm_1');
    expect(backend.accountById(priya.userId!), isNull);
    expect((await family.getMembers(_flatId)).map((m) => m.id), isNot(contains('fm_1')));
  });

  test('a family member with access sees the registered resident but cannot change them or themselves', () async {
    final priya = await family.update(
      _flatId,
      'fm_1',
      const FamilyMemberDraft(name: 'Priya Mehta', relation: FamilyRelation.spouse, mobile: '9876543211', hasAppAccess: true),
    );
    backend.sessionUserId = priya.userId;

    final seenByPriya = await family.getMembers(_flatId);
    expect(seenByPriya.first.name, 'Aarav Mehta');
    expect(seenByPriya.where((m) => m.userId == priya.userId).single.id, 'fm_1', reason: 'listed once, as a family member');

    await expectLater(family.remove(_flatId, 'res_$residentId'), throwsA(isA<ForbiddenException>()));
    await expectLater(family.remove(_flatId, 'fm_1'), throwsA(isA<ForbiddenException>()));
    // She can still manage the rest of the family.
    await family.remove(_flatId, 'fm_3');
  });

  test('only residents of the flat can manage it, up to the member limit', () async {
    await expectLater(family.getMembers('flat_C_201'), throwsA(isA<ForbiddenException>()));
    backend.sessionUserId = guardId;
    await expectLater(family.getMembers(_flatId), throwsA(isA<ForbiddenException>()));

    backend.sessionUserId = residentId;
    for (var i = 0; i < maxFamilyMembers - 3; i++) {
      await family.add(_flatId, FamilyMemberDraft(name: 'Guest ${String.fromCharCode(65 + i)}', relation: FamilyRelation.relative));
    }
    await expectLater(addBrother(), throwsA(isA<ConflictException>()));
  });

  test('an SOS alerts the family members added here', () async {
    await addBrother();
    final alert = await MockEmergencyAlertRepository(backend)
        .raise(const NewEmergencyAlert(category: AlertCategory.fire, flatId: _flatId));
    expect(alert.notifiedFamily, ['Priya Mehta', 'Lata Mehta', 'Rohit Mehta']);
  });

  test('family member JSON from the backend is parsed', () {
    final member = FamilyDto.fromJson({
      'id': 'fm_9',
      'name': 'Neha Mehta',
      'relation': 'IN_LAW',
      'mobile': '9811100000',
      'minor': false,
      'appAccess': true,
      'userId': 'u_9',
    });
    expect(member.relation, FamilyRelation.inLaw);
    expect(member.hasAppAccess, isTrue);
    expect(member.isRegisteredResident, isFalse);

    final resident = FamilyDto.fromJson({'id': 'r1', 'name': 'Aarav', 'registeredResident': true, 'relation': 'SPOUSE'});
    expect(resident.relation, isNull);
    expect(resident.canBeEdited, isFalse);

    expect(
      FamilyDto.toJson(const FamilyMemberDraft(name: ' Neha ', relation: FamilyRelation.inLaw, mobile: '')),
      {'name': 'Neha', 'relation': 'IN_LAW', 'mobile': null, 'minor': false, 'appAccess': false},
    );
  });
}
