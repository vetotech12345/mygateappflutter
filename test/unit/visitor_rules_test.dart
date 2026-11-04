import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/domestic_help/data/mock_domestic_help_repository.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/features/visitors/data/mock_visitor_repository.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';
import 'package:society_app/features/visitors/domain/visitor_repository.dart';
import 'package:society_app/mock/mock_backend.dart';

import '../helpers/test_harness.dart';

const _residentFlatId = 'flat_A_1204';

void main() {
  late MockBackend backend;
  late MockVisitorRepository visitors;

  setUp(() {
    backend = MockBackend(latency: Duration.zero);
    visitors = MockVisitorRepository(backend);
  });
  tearDown(() => backend.dispose());

  void signInAs(String userId) => backend.sessionUserId = userId;

  Future<Visitor> guardCreatesRequest() {
    signInAs(guardId);
    return visitors.createRequest(const NewVisitorRequest(
      name: 'Test Visitor',
      mobile: '9811111111',
      typeCode: 'GUEST',
      flatId: _residentFlatId,
      purpose: 'Meeting',
    ));
  }

  test('residents only see visitors for their own flats', () async {
    signInAs(residentId);
    final page = await visitors.getVisitors(const VisitorQuery(scope: VisitorScope.history, size: 200));
    expect(page.items, isNotEmpty);
    expect(page.items.every((v) => v.flat.id == _residentFlatId), isTrue);
    await expectLater(visitors.getVisitor('vis_2001'), throwsA(isA<ForbiddenException>()));
  });

  test('full workflow: request → resident approves → entry → exit', () async {
    final created = await guardCreatesRequest();
    expect(created.status, VisitorStatus.pending);
    expect(created.gate?.name, 'Main Gate');
    expect(backend.notificationsFor(residentId).first.type, NotificationType.visitorApprovalRequest);

    signInAs(residentId);
    final approved = await visitors.approve(created.id);
    expect(approved.status, VisitorStatus.approved);
    expect(approved.decidedBy, 'Aarav Mehta');
    expect(backend.notificationsFor(guardId).first.type, NotificationType.visitorApproved);

    signInAs(guardId);
    final inside = await visitors.markEntry(created.id);
    expect(inside.status, VisitorStatus.checkedIn);
    expect(inside.entryAt, isNotNull);

    final exited = await visitors.markExit(created.id);
    expect(exited.status, VisitorStatus.checkedOut);
    expect(exited.exitAt, isNotNull);

    // Duplicate exit is refused.
    await expectLater(visitors.markExit(created.id), throwsA(isA<ConflictException>()));
  });

  test('rejected visitors are never granted entry', () async {
    final created = await guardCreatesRequest();
    signInAs(residentId);
    final rejected = await visitors.reject(created.id, reason: 'Not expecting anyone');
    expect(rejected.status, VisitorStatus.rejected);
    expect(rejected.rejectionReason, 'Not expecting anyone');
    expect(backend.notificationsFor(guardId).first.type, NotificationType.visitorRejected);

    signInAs(guardId);
    await expectLater(visitors.markEntry(created.id), throwsA(isA<ForbiddenException>()));
  });

  test('entry cannot be marked before the resident approves', () async {
    final created = await guardCreatesRequest();
    await expectLater(visitors.markEntry(created.id), throwsA(isA<ConflictException>()));
  });

  test('a request can only be decided once', () async {
    final created = await guardCreatesRequest();
    signInAs(residentId);
    await visitors.approve(created.id);
    await expectLater(visitors.reject(created.id), throwsA(isA<ConflictException>()));
  });

  test('residents cannot respond for other flats', () async {
    signInAs(residentId);
    await expectLater(visitors.approve('vis_2001'), throwsA(isA<ForbiddenException>()));
  });

  test('guards cannot approve on behalf of residents', () async {
    final created = await guardCreatesRequest();
    await expectLater(visitors.approve(created.id), throwsA(isA<ForbiddenException>()));
  });

  test('off-duty guards cannot record entries', () async {
    final guard = backend.accountById(guardId)!.user;
    backend.updateAccount(guard.copyWith(guard: guard.guard!.copyWith(isOnDuty: false)));
    await expectLater(guardCreatesRequest(), throwsA(isA<ForbiddenException>()));
  });

  test('pending requests can be cancelled by the guard, but not twice', () async {
    final created = await guardCreatesRequest();
    final cancelled = await visitors.cancel(created.id);
    expect(cancelled.status, VisitorStatus.cancelled);
    await expectLater(visitors.cancel(created.id), throwsA(isA<ConflictException>()));
  });

  group('invites', () {
    VisitorInvite invite({required Duration length}) {
      final from = DateTime.now();
      return VisitorInvite(
        name: 'Guest',
        mobile: '9822222222',
        typeCode: 'GUEST',
        flatId: _residentFlatId,
        purpose: 'Dinner',
        validFrom: from,
        validUntil: from.add(length),
      );
    }

    test('validity longer than the society limit is rejected', () async {
      signInAs(residentId);
      await expectLater(visitors.invite(invite(length: const Duration(days: 30))), throwsA(isA<ValidationException>()));
    });

    test('an invite code admits the visitor exactly once', () async {
      signInAs(residentId);
      final created = await visitors.invite(invite(length: const Duration(hours: 4)));
      expect(created.status, VisitorStatus.preApproved);
      expect(created.passCode, matches(RegExp(r'^\d{6}$')));

      signInAs(guardId);
      final verified = await visitors.verifyPassCode(created.passCode!);
      expect(verified.id, created.id);
      await visitors.markEntry(created.id);
      await expectLater(visitors.verifyPassCode(created.passCode!), throwsA(isA<ConflictException>()));
      await expectLater(visitors.verifyPassCode('000000'), throwsA(isA<NotFoundException>()));
    });

    test('expired invites cannot be used', () async {
      signInAs(guardId);
      await expectLater(visitors.verifyPassCode('650274'), throwsA(isA<ValidationException>()));
    });
  });

  test('guards without the staff-attendance permission cannot check staff in', () async {
    final staff = MockDomesticHelpRepository(backend);
    signInAs('usr_grd_suresh');
    await expectLater(staff.checkIn('stf_2'), throwsA(isA<ForbiddenException>()));

    signInAs(guardId);
    final checkedIn = await staff.checkIn('stf_2');
    expect(checkedIn.isInside, isTrue);
    await expectLater(staff.checkIn('stf_2'), throwsA(isA<ConflictException>()));
  });
}
