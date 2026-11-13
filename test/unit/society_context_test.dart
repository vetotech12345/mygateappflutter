import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/auth_interceptor.dart';
import 'package:society_app/core/network/society_context.dart';
import 'package:society_app/core/storage/storage_providers.dart';
import 'package:society_app/features/auth/application/auth_providers.dart';
import 'package:society_app/features/society/application/society_providers.dart';

import '../helpers/test_harness.dart';

Future<ProviderContainer> _signedInResident() async {
  final container = await createTestContainer(storage: storageSignedInAs(residentId));
  // The app root watches the sync provider; Riverpod pauses providers nobody
  // listens to, so the test listens the same way.
  container.listen<void>(societyContextSyncProvider, (_, _) {});
  await container.read(authControllerProvider.notifier).restoreSession();
  return container;
}

void main() {
  test('a resident with two societies switches and the whole app follows', () async {
    final container = await _signedInResident();
    final before = container.read(currentUserProvider)!;
    expect(before.society!.id, 'soc_greenwood');
    expect(before.hasMultipleSocieties, isTrue);
    final sessionKey = container.read(sessionKeyProvider);

    final user = await container.read(societySwitchControllerProvider.notifier).switchTo('soc_lakeview');

    expect(user.resident!.primaryFlat.label, 'T1-North-0802');
    expect(container.read(currentUserProvider)!.society!.name, 'Lakeview Towers');
    expect(container.read(societyContextProvider), 'soc_lakeview');
    expect(container.read(appPreferencesProvider).selectedSocietyId, 'soc_lakeview');
    expect(container.read(sessionKeyProvider), isNot(sessionKey), reason: 'society-scoped caches are dropped');
    expect(container.read(societySwitchControllerProvider), isNull);

    final back = await container.read(societySwitchControllerProvider.notifier).switchTo('soc_greenwood');
    expect(back.society!.id, 'soc_greenwood');
    expect(back.resident!.primaryFlat.label, 'A-1204');
  });

  test('a pending membership cannot be selected and nothing changes', () async {
    final container = await _signedInResident();
    await expectLater(
      container.read(societySwitchControllerProvider.notifier).switchTo('soc_palm'),
      throwsA(isA<ForbiddenException>().having((e) => e.code, 'code', 'MEMBERSHIP_PENDING')),
    );
    expect(container.read(currentUserProvider)!.society!.id, 'soc_greenwood');
    expect(container.read(societyContextProvider), isNull);
    expect(container.read(appPreferencesProvider).selectedSocietyId, isNull);
  });

  test('societies the user does not belong to are refused before any request', () async {
    final container = await _signedInResident();
    await expectLater(
      container.read(societySwitchControllerProvider.notifier).switchTo('soc_somewhere_else'),
      throwsA(isA<ForbiddenException>()),
    );
    expect(container.read(societyContextProvider), isNull);
  });

  test('logging out clears the selected society', () async {
    final container = await _signedInResident();
    await container.read(societySwitchControllerProvider.notifier).switchTo('soc_lakeview');
    expect(container.read(societyContextProvider), 'soc_lakeview');

    await container.read(authControllerProvider.notifier).logout();
    await Future<void>.delayed(Duration.zero);

    expect(container.read(currentUserProvider), isNull);
    expect(container.read(societyContextProvider), isNull);
    expect(container.read(appPreferencesProvider).selectedSocietyId, isNull);
  });

  test('flat details are only readable for your own flat', () async {
    final container = await _signedInResident();
    final repository = container.read(societyRepositoryProvider);
    final details = await repository.getFlatDetails('flat_A_1204');
    expect(details.floorLabel, 'Floor 12');
    expect(details.towerName, 'Tower A');
    await expectLater(repository.getFlatDetails('flat_B_402'), throwsA(isA<ForbiddenException>()));
    final profile = await repository.getMySociety();
    expect(profile.fullAddress, contains('Baner Road'));
    expect(profile.towers, hasLength(3));
  });

  test('X-Society-Id is sent only when a society is selected, never on auth calls', () {
    String? selected;
    final interceptor = SocietyContextInterceptor(() => selected);

    final plain = RequestOptions(path: '/api/v1/visitors');
    interceptor.onRequest(plain, RequestInterceptorHandler());
    expect(plain.headers.containsKey(SocietyContextInterceptor.header), isFalse);

    selected = 'soc_lakeview';
    final scoped = RequestOptions(path: '/api/v1/vehicles');
    interceptor.onRequest(scoped, RequestInterceptorHandler());
    expect(scoped.headers[SocietyContextInterceptor.header], 'soc_lakeview');

    final auth = RequestOptions(path: '/api/v1/auth/verify-otp', extra: {AuthFlags.skipAuth: true});
    interceptor.onRequest(auth, RequestInterceptorHandler());
    expect(auth.headers.containsKey(SocietyContextInterceptor.header), isFalse);
  });
}
