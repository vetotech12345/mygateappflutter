import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/kid_pass/data/kid_pass_dto.dart';
import 'package:society_app/features/kid_pass/data/mock_kid_pass_repository.dart';
import 'package:society_app/features/kid_pass/domain/kid_exit_pass.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/mock/mock_backend.dart';

import '../helpers/test_harness.dart';

const _flatId = 'flat_A_1204';
const _kabir = 'fm_2';

void main() {
  // A fixed, movable clock so windows and expiry are deterministic.
  late DateTime now;
  late MockBackend backend;
  late MockKidPassRepository passes;

  setUp(() {
    now = DateTime(2026, 11, 23, 15, 0);
    backend = MockBackend(latency: Duration.zero, clock: () => now);
    passes = MockKidPassRepository(backend);
    backend.sessionUserId = residentId;
  });
  tearDown(() => backend.dispose());

  Future<KidExitPass> create({
    String child = _kabir,
    Duration startIn = Duration.zero,
    Duration length = const Duration(hours: 2),
    String? companion,
  }) =>
      passes.create(NewKidExitPass(
        flatId: _flatId,
        childMemberId: child,
        validFrom: now.add(startIn),
        validUntil: now.add(startIn).add(length),
        companion: companion,
        note: 'Tuition',
      ));

  Future<void> expectFieldError(Future<Object?> future, String field, String message) => expectLater(
        future,
        throwsA(isA<ValidationException>().having((e) => e.fieldErrors[field], field, message)),
      );

  test('residents see their flat; security sees out-now first, then valid-now', () async {
    final mine = await passes.getPasses(scope: KidPassScope.current);
    expect(mine.items, isEmpty);
    final past = await passes.getPasses(scope: KidPassScope.past);
    expect(past.items.map((p) => p.id), ['kxp_1001']);

    backend.sessionUserId = guardId;
    final gate = await passes.getPasses(scope: KidPassScope.current);
    expect(gate.items.map((p) => p.id), ['kxp_2001', 'kxp_2002']);
    expect(gate.items.first.status, KidPassStatus.exited);
    expect(gate.items.last.canExitAt(now), isTrue);
  });

  test('passes are only for the flat\'s children, in a sensible window', () async {
    await expectFieldError(create(child: 'fm_1'), 'child', 'Only children under 18 need a pass');
    await expectFieldError(create(child: 'fm_unknown'), 'child', 'Choose one of your children');
    await expectFieldError(create(length: const Duration(minutes: -30)), 'validUntil', 'The end time must be after the start time');
    await expectFieldError(create(startIn: const Duration(hours: -3)), 'validUntil', 'This time window has already passed');
    await expectFieldError(create(length: const Duration(hours: 13)), 'validUntil', 'A pass can cover at most 12 h');
    await expectFieldError(create(startIn: const Duration(days: 8)), 'validFrom', 'Passes can start at most 7 days ahead');
    // Another flat's child.
    await expectLater(
      passes.create(NewKidExitPass(
        flatId: 'flat_B_904',
        childMemberId: 'fm_b904_2',
        validFrom: now,
        validUntil: now.add(const Duration(hours: 1)),
      )),
      throwsA(isA<ForbiddenException>()),
    );
  });

  test('a child cannot have two passes for the same time', () async {
    await create(companion: '  Driver Ramu ');
    await expectLater(create(startIn: const Duration(hours: 1)), throwsA(isA<ConflictException>()));
    final later = await create(startIn: const Duration(hours: 3));
    expect(later.status, KidPassStatus.active);
  });

  test('security records the exit and the return; the flat is told both times', () async {
    final pass = await create(companion: 'Driver Ramu');
    expect(pass.companion, 'Driver Ramu');

    backend.sessionUserId = guardId;
    final out = await passes.markExit(pass.id);
    expect(out.status, KidPassStatus.exited);
    expect(out.exitGate?.name, 'Main Gate');
    expect(out.exitRecordedBy, 'Ramesh Yadav');
    final left = backend.notificationsFor(residentId).first;
    expect(left.type, NotificationType.kidExitUpdate);
    expect(left.title, 'Kabir left the society');
    expect(left.body, 'Main Gate · 3:00 PM · with Driver Ramu. Expected back by 5:00 PM.');
    await expectLater(passes.markExit(pass.id), throwsA(isA<ConflictException>()));

    // Out past the expected time.
    now = now.add(const Duration(hours: 3));
    expect((await passes.getPass(pass.id)).isOverdueAt(now), isTrue);

    final back = await passes.markReturn(pass.id);
    expect(back.status, KidPassStatus.returned);
    expect(backend.notificationsFor(residentId).first.title, 'Kabir is back');
    await expectLater(passes.markReturn(pass.id), throwsA(isA<ConflictException>()));
  });

  test('the gate rejects passes that have not started, were cancelled or expired', () async {
    final later = await create(startIn: const Duration(hours: 3));
    final soon = await create(startIn: const Duration(hours: 6, minutes: 10), length: const Duration(hours: 1));

    backend.sessionUserId = guardId;
    await expectLater(
      passes.markExit(later.id),
      throwsA(isA<ConflictException>().having((e) => e.message, 'message', contains('starts at'))),
    );

    // Up to 15 minutes early is fine.
    now = now.add(const Duration(hours: 6));
    expect((await passes.markExit(soon.id)).status, KidPassStatus.exited);

    // `later` ended at 8 PM unused.
    now = now.add(const Duration(hours: 3));
    expect((await passes.getPass(later.id)).status, KidPassStatus.expired);
    await expectLater(passes.markExit(later.id), throwsA(isA<ConflictException>()));
  });

  test('parents can cancel only an unused pass, and security sees it cancelled', () async {
    final pass = await create();
    final cancelled = await passes.cancel(pass.id);
    expect(cancelled.status, KidPassStatus.cancelled);

    backend.sessionUserId = guardId;
    await expectLater(
      passes.markExit(pass.id),
      throwsA(isA<ConflictException>().having((e) => e.message, 'message', contains('cancelled'))),
    );

    backend.sessionUserId = residentId;
    final used = await create(startIn: const Duration(hours: 4));
    now = now.add(const Duration(hours: 4));
    backend.sessionUserId = guardId;
    await passes.markExit(used.id);
    backend.sessionUserId = residentId;
    await expectLater(passes.cancel(used.id), throwsA(isA<ConflictException>()));
  });

  test('only security records exits, and only residents of the flat see its passes', () async {
    final pass = await create();
    await expectLater(passes.markExit(pass.id), throwsA(isA<ForbiddenException>()));
    await expectLater(passes.getPass('kxp_2001'), throwsA(isA<ForbiddenException>()));

    backend.sessionUserId = guardId;
    await expectLater(create(), throwsA(isA<ForbiddenException>()));
  });

  test('pass JSON from the backend is parsed', () {
    final pass = KidPassDto.fromJson({
      'id': 'kxp_9',
      'flat': {'id': _flatId, 'tower': 'A', 'number': '1204'},
      'child': {'memberId': _kabir, 'name': 'Kabir Mehta'},
      'validFrom': '2026-11-23T10:30:00Z',
      'validUntil': '2026-11-23T12:30:00Z',
      'status': 'EXITED',
      'createdBy': {'name': 'Aarav Mehta', 'mobile': '9876543210'},
      'exitGate': {'id': 'gate_main', 'name': 'Main Gate'},
    });
    expect(pass.status, KidPassStatus.exited);
    expect(pass.childName, 'Kabir Mehta');
    expect(pass.exitGate?.name, 'Main Gate');
    expect(pass.createdAt, pass.validFrom, reason: 'falls back when createdAt is missing');

    final body = KidPassDto.toJson(NewKidExitPass(
      flatId: _flatId,
      childMemberId: _kabir,
      validFrom: DateTime.utc(2026, 11, 23, 10, 30),
      validUntil: DateTime.utc(2026, 11, 23, 12, 30),
      companion: ' ',
    ));
    expect(body, {
      'flatId': _flatId,
      'childMemberId': _kabir,
      'validFrom': '2026-11-23T10:30:00.000Z',
      'validUntil': '2026-11-23T12:30:00.000Z',
    });
  });

  test('kid exit notifications open the role-specific pass', () {
    expect(routeForNotification(NotificationType.kidExitUpdate, 'k1', UserRole.resident), AppRoutes.residentKidPass('k1'));
    expect(routeForNotification(NotificationType.kidExitUpdate, 'k1', UserRole.guard), AppRoutes.guardKidPass('k1'));
  });
}
