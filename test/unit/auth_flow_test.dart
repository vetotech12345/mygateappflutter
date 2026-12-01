import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/session_events.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/features/auth/application/auth_controller.dart';
import 'package:society_app/features/auth/application/auth_providers.dart';
import 'package:society_app/features/auth/application/login_flow_controller.dart';
import 'package:society_app/features/auth/domain/app_user.dart';

import '../helpers/test_harness.dart';

void main() {
  test('a new number signs up and starts without a flat (Add Home)', () async {
    final container = await createTestContainer();
    final flow = container.read(loginFlowProvider.notifier);
    await flow.requestOtp('9000000000');
    await flow.verifyOtp('123456');
    final user = await container.read(authControllerProvider.notifier).completeSignIn();
    expect(user.mobile, '9000000000');
    expect(user.isProfileComplete, isFalse);
    expect(user.role, UserRole.unknown);
    expect(user.needsHome, isTrue);
    expect(container.read(authControllerProvider), isA<AuthAuthenticated>());
  });

  test('inactive accounts are blocked', () async {
    final container = await createTestContainer();
    await expectLater(
      container.read(loginFlowProvider.notifier).requestOtp('9876500009'),
      throwsA(isA<ForbiddenException>()),
    );
  });

  test('wrong OTP reports remaining attempts; correct OTP signs in with the backend role', () async {
    final storage = InMemoryTokenStorage();
    final container = await createTestContainer(storage: storage);
    final flow = container.read(loginFlowProvider.notifier);

    await flow.requestOtp('9876500001');
    await expectLater(
      flow.verifyOtp('000000'),
      throwsA(isA<ValidationException>().having((e) => e.message, 'message', contains('4 attempts left'))),
    );
    expect(storage.tokens, isNull);

    await flow.verifyOtp('123456');
    expect(storage.tokens, isNotNull);

    final user = await container.read(authControllerProvider.notifier).completeSignIn();
    expect(user.role, UserRole.guard);
    expect(container.read(authControllerProvider), isA<AuthAuthenticated>());
    expect(container.read(currentUserProvider)?.id, guardId);
  });

  test('a stored session is restored on startup', () async {
    final container = await createTestContainer(storage: storageSignedInAs(residentId));
    expect(container.read(authControllerProvider), isA<AuthUnknown>());
    await container.read(authControllerProvider.notifier).restoreSession();
    final state = container.read(authControllerProvider);
    expect(state, isA<AuthAuthenticated>());
    expect((state as AuthAuthenticated).user.role, UserRole.resident);
  });

  test('no stored session means signed out', () async {
    final container = await createTestContainer();
    await container.read(authControllerProvider.notifier).restoreSession();
    expect(container.read(authControllerProvider), isA<AuthUnauthenticated>());
  });

  test('logout clears credentials and user data', () async {
    final storage = storageSignedInAs(residentId);
    final container = await createTestContainer(storage: storage);
    await container.read(authControllerProvider.notifier).restoreSession();

    await container.read(authControllerProvider.notifier).logout();
    expect(storage.tokens, isNull);
    expect(container.read(authControllerProvider), isA<AuthUnauthenticated>());
    expect(container.read(currentUserProvider), isNull);
    expect(container.backend.sessionUserId, isNull);
  });

  test('an expired session reported by the network layer signs the user out', () async {
    final storage = storageSignedInAs(guardId);
    final container = await createTestContainer(storage: storage);
    await container.read(authControllerProvider.notifier).restoreSession();

    container.read(sessionEventsProvider).emit(SessionEvent.expired);
    await pumpEventQueue();

    final state = container.read(authControllerProvider);
    expect(state, isA<AuthUnauthenticated>());
    expect((state as AuthUnauthenticated).message, contains('session has expired'));
    expect(storage.tokens, isNull);
  });

  test('accounts without an approved flat sign in to Add Home; inactive accounts and gateless guards cannot', () {
    // A new number, or a request still waiting: let in, the router keeps them on My homes.
    const unknown = AppUser(id: 'x', name: 'X', mobile: '9876543210', role: UserRole.unknown);
    expect(() => AuthController.ensureAllowed(unknown), returnsNormally);
    expect(unknown.needsHome, isTrue);

    const residentWithoutFlat = AppUser(id: 'y', name: 'Y', mobile: '9876543210', role: UserRole.resident);
    expect(() => AuthController.ensureAllowed(residentWithoutFlat), returnsNormally);
    expect(residentWithoutFlat.needsHome, isTrue);

    const inactive = AppUser(id: 'z', name: 'Z', mobile: '9876543210', role: UserRole.guard, isActive: false);
    expect(() => AuthController.ensureAllowed(inactive), throwsA(isA<ForbiddenException>()));

    const guardWithoutGate = AppUser(id: 'g', name: 'G', mobile: '9876543210', role: UserRole.guard);
    expect(() => AuthController.ensureAllowed(guardWithoutGate), throwsA(isA<ForbiddenException>()));
    expect(guardWithoutGate.needsHome, isFalse);
  });
}
