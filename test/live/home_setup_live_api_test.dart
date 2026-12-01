// Live contract test for Add Home (docs/HOME_SETUP_API.md). Runs the app's
// own ApiClient, repository and DTOs against a backend with migration V12:
//
//   flutter test test/live/home_setup_live_api_test.dart --dart-define=LIVE_API_BASE_URL=http://localhost:8081
//
// Needs the dev profile's demo data (society office 9876500100) and relaxed
// OTP limits; every run signs in a fresh number.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_endpoints.dart';
import 'package:society_app/features/auth/data/app_user_dto.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/home_setup/data/home_setup_repository_impl.dart';
import 'package:society_app/features/home_setup/domain/home_setup.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/data/notification_dto.dart';

import 'live_support.dart';

const _officeMobile = '9876500100';

/// A number nobody has: 7 followed by nine digits from the clock.
String _freshMobile(int salt) {
  final digits = (DateTime.now().microsecondsSinceEpoch + salt).toString();
  return '7${digits.substring(digits.length - 9)}';
}

void main() {
  test('a new number adds a home as a tenant with a document and the office approves it', () async {
    final newcomer = await signInLive(_freshMobile(1));
    expect(newcomer.user.needsHome, isTrue);
    expect(newcomer.user.isProfileComplete, isFalse);
    await newcomer.api.patchJson(ApiEndpoints.me, body: {'name': 'Live Newcomer'});

    final repo = HomeSetupRepositoryImpl(newcomer.api);
    expect((await repo.getCountries()).map((c) => c.name), contains('India'));
    final pune = (await repo.getCities(country: 'India')).firstWhere((c) => c.name == 'Pune');
    expect(pune.popular, isTrue);
    final society = (await repo.getSocieties(city: 'Pune', query: 'Greenwood')).single;
    expect(society.name, 'Greenwood Residency');
    final buildings = await repo.getBuildings(society.id);
    expect(buildings.map((b) => b.code), containsAll(['A', 'B', 'C']));
    final tower = buildings.firstWhere((b) => b.code == 'B');
    final flat = (await repo.getFlats(tower.id, query: '1103')).single;
    expect(flat.label, 'B-1103');

    final created = await repo.requestHome(NewHomeRequest(
      flatId: flat.id,
      relation: HomeRelation.tenant,
      occupancyStatus: HomeOccupancyStatus.movingIn,
      ownerName: 'Suresh Rao',
      ownerMobile: '9811100000',
      documents: [HomeUpload(name: 'agreement.pdf', bytes: Uint8List.fromList(utf8.encode('%PDF-1.4\n% live test\n')))],
    ));
    expect(created.status, HomeRequestStatus.pending);
    expect(created.relation, HomeRelation.tenant);
    expect(created.occupancyStatus, HomeOccupancyStatus.movingIn);
    expect(created.flat.label, 'B-1103');
    expect(created.building, tower.name);
    expect(created.society.id, society.id);
    expect(created.ownerName, 'Suresh Rao');
    expect(created.cancellable, isTrue);
    expect(created.documents.single.name, 'agreement.pdf');

    // Still no access, and the profile says so.
    var me = AppUserDto.fromJson(await newcomer.api.getJson(ApiEndpoints.me));
    expect(me.needsHome, isTrue);
    await expectLater(newcomer.api.getList(ApiEndpoints.societyFlats), throwsA(isA<ForbiddenException>()));
    expect((await repo.getMyHomes()).single.id, created.id);

    // The society office approves it with the endpoint the admin panel uses.
    final office = await signInLive(_officeMobile);
    await office.api.postJson('/api/v1/residents/${created.id}/approve');

    me = AppUserDto.fromJson(await newcomer.api.getJson(ApiEndpoints.me));
    expect(me.role, UserRole.resident);
    expect(me.needsHome, isFalse);
    expect(me.resident!.primaryFlat.label, 'B-1103');
    expect(me.resident!.occupancy, OccupancyType.tenant);
    final homes = await repo.getMyHomes();
    expect(homes.single.status, HomeRequestStatus.active);
    expect(homes.single.cancellable, isFalse);

    // The decision notification opens My homes.
    final page = await newcomer.api.getJson(ApiEndpoints.notifications);
    final approved = (page['content'] as List)
        .map((n) => NotificationDto.fromJson(n as Map<String, dynamic>))
        .firstWhere((n) => n.title == 'Residence approved');
    expect(approved.referenceType, 'RESIDENCE');
    expect(routeForNotification(approved.type, approved.referenceId, me.role, referenceType: approved.referenceType),
        AppRoutes.myHomes);

    await repo.sendTestNotification();
  }, skip: liveSkipReason);

  test('an owner request can be withdrawn and a rejection carries its reason', () async {
    final newcomer = await signInLive(_freshMobile(2));
    await newcomer.api.patchJson(ApiEndpoints.me, body: {'name': 'Live Owner'});
    final repo = HomeSetupRepositoryImpl(newcomer.api);
    final society = (await repo.getSocieties(query: 'Greenwood')).first;
    final tower = (await repo.getBuildings(society.id)).firstWhere((b) => b.code == 'C');
    final flats = await repo.getFlats(tower.id, query: '130');

    final withdrawn = await repo.requestHome(NewHomeRequest(
      flatId: flats[0].id,
      relation: HomeRelation.coOwner,
      occupancyStatus: HomeOccupancyStatus.letOut,
    ));
    expect(withdrawn.relation, HomeRelation.coOwner);
    expect(withdrawn.isOwner, isTrue);
    await repo.cancelRequest(withdrawn.id);
    expect(await repo.getMyHomes(), isEmpty);

    // A tenant cannot say the flat is empty.
    await expectLater(
      repo.requestHome(NewHomeRequest(
        flatId: flats[1].id,
        relation: HomeRelation.tenant,
        occupancyStatus: HomeOccupancyStatus.vacant,
      )),
      throwsA(isA<ValidationException>()),
    );

    final rejected = await repo.requestHome(NewHomeRequest(
      flatId: flats[1].id,
      relation: HomeRelation.ownerFamily,
      occupancyStatus: HomeOccupancyStatus.residing,
    ));
    final office = await signInLive(_officeMobile);
    await office.api.postJson('/api/v1/residents/${rejected.id}/reject', body: {'reason': 'Not on the owner list'});
    final homes = await repo.getMyHomes();
    expect(homes.single.status, HomeRequestStatus.rejected);
    expect(homes.single.rejectionReason, 'Not on the owner list');
    expect(AppUserDto.fromJson(await newcomer.api.getJson(ApiEndpoints.me)).needsHome, isTrue);
  }, skip: liveSkipReason);
}
