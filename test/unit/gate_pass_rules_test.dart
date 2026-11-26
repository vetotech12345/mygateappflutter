import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/gate_pass/data/gate_pass_dto.dart';
import 'package:society_app/features/gate_pass/data/mock_gate_pass_repository.dart';
import 'package:society_app/features/gate_pass/domain/gate_pass.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/mock/mock_backend.dart';

import '../helpers/test_harness.dart';

const _flatId = 'flat_A_1204';

void main() {
  // A fixed, movable clock so windows and expiry are deterministic.
  late DateTime now;
  late MockBackend backend;
  late MockGatePassRepository passes;

  setUp(() {
    now = DateTime(2026, 11, 26, 11, 0);
    backend = MockBackend(latency: Duration.zero, clock: () => now);
    passes = MockGatePassRepository(backend);
    backend.sessionUserId = residentId;
  });
  tearDown(() => backend.dispose());

  Future<GatePass> create({
    List<GatePassItem> items = const [GatePassItem(name: 'Sofa'), GatePassItem(name: 'Carton box', quantity: 4)],
    String carrier = 'Raju (Shree Packers)',
    String? mobile = '9890011223',
    String? vehicle = 'mh12 kt 4410',
    Duration startIn = Duration.zero,
    Duration length = const Duration(hours: 6),
  }) =>
      passes.create(NewGatePass(
        flatId: _flatId,
        purpose: GatePassPurpose.shifting,
        items: items,
        carrierName: carrier,
        carrierMobile: mobile,
        vehicleNumber: vehicle,
        validFrom: now.add(startIn),
        validUntil: now.add(startIn).add(length),
      ));

  Future<void> expectFieldError(Future<Object?> future, String field, String message) => expectLater(
        future,
        throwsA(isA<ValidationException>().having((e) => e.fieldErrors[field], field, message)),
      );

  void signInAsGuard() => backend.sessionUserId = guardId;

  test('residents see their flat; security sees valid-now passes first', () async {
    expect((await passes.getPasses(scope: GatePassScope.current)).items, isEmpty);
    expect((await passes.getPasses(scope: GatePassScope.past)).items.map((p) => p.id), ['gp_1001']);

    signInAsGuard();
    final gate = await passes.getPasses(scope: GatePassScope.current);
    expect(gate.items.map((p) => p.id), ['gp_2001', 'gp_2002']);
    expect(gate.items.first.canExitAt(now), isTrue);
    expect(gate.items.last.startsLaterThan(now), isTrue);
  });

  test('a pass lists named items, who carries them and a sensible window', () async {
    await expectFieldError(create(items: const []), 'items', 'Add at least one item');
    await expectFieldError(create(items: const [GatePassItem(name: ' ')]), 'items', 'Add at least one item');
    await expectFieldError(create(items: const [GatePassItem(name: 'X')]), 'items', 'Every item needs a name of 2 to 60 characters');
    await expectFieldError(create(items: const [GatePassItem(name: 'Chair', quantity: 0)]), 'items', 'Quantities must be between 1 and 99');
    await expectFieldError(create(carrier: ' '), 'carrierName', 'Name is required');
    await expectFieldError(create(mobile: '12345'), 'carrierMobile', 'Mobile number must be 10 digits');
    await expectFieldError(create(vehicle: 'not a plate!'), 'vehicleNumber', 'Enter a valid vehicle number');
    await expectFieldError(create(startIn: const Duration(hours: -8)), 'validUntil', 'This time window has already passed');
    await expectFieldError(create(length: const Duration(hours: 25)), 'validUntil', 'A pass can cover at most 24 h');
    await expectFieldError(create(startIn: const Duration(days: 8)), 'validFrom', 'Passes can start at most 7 days ahead');
  });

  test('a new pass gets a fresh 6-digit code that security can look up', () async {
    final pass = await create(mobile: null);
    expect(pass.status, GatePassStatus.active);
    expect(pass.code, matches(RegExp(r'^\d{6}$')));
    expect(pass.vehicleNumber, 'MH12 KT 4410');
    expect(pass.carrierMobile, isNull);
    expect(pass.totalQuantity, 5);
    expect(backend.gatePasses.where((p) => p.isCurrent && p.code == pass.code), hasLength(1));

    await expectLater(passes.findByCode(pass.code), throwsA(isA<ForbiddenException>()), reason: 'residents cannot look up codes');
    signInAsGuard();
    expect((await passes.findByCode(' ${pass.code} ')).id, pass.id);
    await expectLater(passes.findByCode('000000'), throwsA(isA<NotFoundException>()));
  });

  test('security lets the items out once and the flat is told', () async {
    final pass = await create();
    signInAsGuard();
    final out = await passes.allowExit(pass.id);
    expect(out.status, GatePassStatus.exited);
    expect(out.checkedBy, 'Ramesh Yadav');
    expect(out.gate?.name, 'Main Gate');

    final note = backend.notificationsFor(residentId).first;
    expect(note.type, NotificationType.gatePassUpdate);
    expect(note.title, 'Your items left the society');
    expect(note.body, '5 items (shifting out) with Raju (Shree Packers) · Main Gate · 11:00 AM.');

    await expectLater(passes.allowExit(pass.id), throwsA(isA<ConflictException>()));
    await expectLater(passes.reject(pass.id, reason: 'Too late'), throwsA(isA<ConflictException>()));
    // The code now shows the used pass, so the guard sees why.
    expect((await passes.findByCode(pass.code)).status, GatePassStatus.exited);
  });

  test('security can stop the items with a reason the resident sees', () async {
    final pass = await create();
    signInAsGuard();
    await expectFieldError(passes.reject(pass.id, reason: '  '), 'reason', 'Tell the resident why');

    final stopped = await passes.reject(pass.id, reason: 'More items than listed');
    expect(stopped.status, GatePassStatus.rejected);
    expect(stopped.rejectionReason, 'More items than listed');
    final note = backend.notificationsFor(residentId).first;
    expect(note.title, 'Items stopped at the gate');
    expect(note.body, 'More items than listed. Create a new pass if they still need to go out.');
  });

  test('the gate respects the window, cancellation and expiry', () async {
    final later = await create(startIn: const Duration(hours: 4), length: const Duration(hours: 2));
    final cancelled = await create(startIn: const Duration(hours: 1));
    await passes.cancel(cancelled.id);
    await expectLater(passes.cancel(cancelled.id), throwsA(isA<ConflictException>()));

    signInAsGuard();
    await expectLater(
      passes.allowExit(later.id),
      throwsA(isA<ConflictException>().having((e) => e.message, 'message', contains('valid from'))),
    );
    await expectLater(
      passes.allowExit(cancelled.id),
      throwsA(isA<ConflictException>().having((e) => e.message, 'message', contains('cancelled'))),
    );

    // Half an hour early is fine.
    now = now.add(const Duration(hours: 3, minutes: 30));
    expect((await passes.allowExit(later.id)).status, GatePassStatus.exited);

    backend.sessionUserId = residentId;
    final unused = await create(length: const Duration(hours: 1));
    now = now.add(const Duration(hours: 2));
    expect((await passes.getPass(unused.id)).status, GatePassStatus.expired);
    signInAsGuard();
    await expectLater(passes.allowExit(unused.id), throwsA(isA<ConflictException>()));
  });

  test('only residents of the flat create or see its passes, and only security checks them', () async {
    final pass = await create();
    await expectLater(passes.allowExit(pass.id), throwsA(isA<ForbiddenException>()));
    await expectLater(passes.getPass('gp_2001'), throwsA(isA<ForbiddenException>()));
    await expectLater(
      passes.create(NewGatePass(
        flatId: 'flat_B_402',
        purpose: GatePassPurpose.sale,
        items: const [GatePassItem(name: 'Fridge')],
        carrierName: 'Buyer',
        validFrom: now,
        validUntil: now.add(const Duration(hours: 1)),
      )),
      throwsA(isA<ForbiddenException>()),
    );

    signInAsGuard();
    await expectLater(create(), throwsA(isA<ForbiddenException>()));
  });

  test('gate pass JSON from the backend is parsed', () {
    final pass = GatePassDto.fromJson({
      'id': 'gp_9',
      'code': '482913',
      'flat': {'id': _flatId, 'tower': 'A', 'number': '1204'},
      'purpose': 'REPAIR',
      'items': [
        {'name': 'Microwave', 'quantity': 1},
        {'name': 'Carton box'},
      ],
      'carrier': {'name': 'Imran', 'mobile': '9890011223'},
      'validFrom': '2026-11-26T05:30:00Z',
      'validUntil': '2026-11-26T08:30:00Z',
      'status': 'REJECTED',
      'rejectionReason': 'Items do not match',
    });
    expect(pass.purpose, GatePassPurpose.repair);
    expect(pass.items.last.quantity, 1);
    expect(pass.status, GatePassStatus.rejected);
    expect(pass.rejectionReason, 'Items do not match');

    final body = GatePassDto.toJson(NewGatePass(
      flatId: _flatId,
      purpose: GatePassPurpose.donation,
      items: const [GatePassItem(name: ' Clothes ', quantity: 3)],
      carrierName: ' Asha ',
      carrierMobile: '',
      vehicleNumber: ' ',
      validFrom: DateTime.utc(2026, 11, 26, 5),
      validUntil: DateTime.utc(2026, 11, 26, 9),
    ));
    expect(body, {
      'flatId': _flatId,
      'purpose': 'DONATION',
      'items': [
        {'name': 'Clothes', 'quantity': 3},
      ],
      'carrier': {'name': 'Asha'},
      'validFrom': '2026-11-26T05:00:00.000Z',
      'validUntil': '2026-11-26T09:00:00.000Z',
    });
  });

  test('gate pass notifications open the role-specific pass', () {
    expect(routeForNotification(NotificationType.gatePassUpdate, 'g1', UserRole.resident), AppRoutes.residentGatePass('g1'));
    expect(routeForNotification(NotificationType.gatePassUpdate, 'g1', UserRole.guard), AppRoutes.guardGatePass('g1'));
  });
}
