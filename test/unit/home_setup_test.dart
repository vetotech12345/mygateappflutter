import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/app/router/route_guard.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/auth/application/auth_controller.dart';
import 'package:society_app/features/auth/data/app_user_dto.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/home_setup/application/home_setup_providers.dart';
import 'package:society_app/features/home_setup/data/home_setup_repository_impl.dart';
import 'package:society_app/features/home_setup/domain/home_setup.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/mock/mock_backend.dart';
import 'package:society_app/mock/mock_home_setup.dart';
import 'package:society_app/shared/models/society_refs.dart';

import '../helpers/test_harness.dart';

const _newcomer = AppUser(id: 'n', name: 'Ravi Kumar', mobile: '9811111111', role: UserRole.unknown);

String? _redirect(AppUser user, String location) =>
    resolveRedirect(auth: AuthAuthenticated(user), onboardingSeen: true, location: location);

void main() {
  group('someone without an approved flat', () {
    test('lands on My homes and can only open Add Home and account screens', () {
      expect(_newcomer.needsHome, isTrue);
      expect(AppRoutes.landingFor(_newcomer), AppRoutes.myHomes);
      expect(_redirect(_newcomer, AppRoutes.login), AppRoutes.myHomes);
      expect(_redirect(_newcomer, AppRoutes.residentHome), AppRoutes.myHomes);
      expect(_redirect(_newcomer, AppRoutes.guardHome), AppRoutes.myHomes);
      expect(_redirect(_newcomer, AppRoutes.residentHelp), AppRoutes.myHomes);
      expect(_redirect(_newcomer, AppRoutes.myHomes), isNull);
      expect(_redirect(_newcomer, AppRoutes.addHome), isNull);
      expect(_redirect(_newcomer, AppRoutes.editProfile), isNull);
      expect(_redirect(_newcomer, AppRoutes.notifications), isNull);
    });

    test('completes the profile first', () {
      const unnamed = AppUser(id: 'n', name: '', mobile: '9811111111', role: UserRole.unknown, isProfileComplete: false);
      expect(_redirect(unnamed, AppRoutes.myHomes), AppRoutes.profileSetup);
      expect(_redirect(unnamed, AppRoutes.profileSetup), isNull);
    });

    test('a resident whose only request is waiting has no resident block', () {
      final user = AppUserDto.fromJson({
        'id': 'u1',
        'name': 'Ravi Kumar',
        'mobile': '9811111111',
        'role': 'RESIDENT',
        'status': 'ACTIVE',
        'profileComplete': true,
        'resident': {
          'society': {'id': 's1', 'name': 'Greenwood Residency', 'city': 'Pune'},
          'flats': <Object>[],
          'primaryFlatId': null,
          'occupancy': null,
        },
        'memberships': [
          {'societyId': 's1', 'societyName': 'Greenwood Residency', 'role': 'RESIDENT', 'status': 'PENDING'},
        ],
      });
      expect(user.role, UserRole.resident);
      expect(user.resident, isNull);
      expect(user.needsHome, isTrue);
      expect(() => AuthController.ensureAllowed(user), returnsNormally);
    });

    test('a new number has no role', () {
      final user = AppUserDto.fromJson({
        'id': 'u2',
        'name': null,
        'mobile': '9822222222',
        'role': null,
        'roles': <Object>[],
        'status': 'ACTIVE',
        'profileComplete': false,
        'memberships': <Object>[],
      });
      expect(user.role, UserRole.unknown);
      expect(user.isProfileComplete, isFalse);
      expect(user.needsHome, isTrue);
    });

    test('residents with a flat may still open My homes and Add Home', () {
      const flat = FlatRef(id: 'f', tower: 'A', number: '101');
      const resident = AppUser(
        id: 'r',
        name: 'Resident',
        mobile: '9876543210',
        role: UserRole.resident,
        resident: ResidentProfile(
          society: SocietyRef(id: 's', name: 'S'),
          flats: [flat],
          primaryFlat: flat,
          occupancy: OccupancyType.owner,
        ),
      );
      expect(resident.needsHome, isFalse);
      expect(_redirect(resident, AppRoutes.myHomes), isNull);
      expect(_redirect(resident, AppRoutes.addHome), isNull);
      expect(_redirect(resident, AppRoutes.login), AppRoutes.residentHome);
    });
  });

  test('a decision on a flat request opens My homes', () {
    expect(
      routeForNotification(NotificationType.general, 'm1', UserRole.unknown, referenceType: 'RESIDENCE'),
      AppRoutes.myHomes,
    );
    expect(
      routeForNotification(NotificationType.general, 'm1', UserRole.resident, referenceType: 'RESIDENCE'),
      AppRoutes.myHomes,
    );
    expect(routeForNotification(NotificationType.general, 'm1', UserRole.resident), isNull);
  });

  group('wire format', () {
    test('a flat request as the backend sends it', () {
      final home = HomeSetupDto.request({
        'id': 'm1',
        'society': {'id': 's1', 'name': 'Greenwood Residency', 'city': 'Pune'},
        'flat': {'id': 'f1', 'tower': 'A', 'wing': null, 'number': '201', 'label': 'A-201'},
        'building': 'Tower A',
        'relation': 'TENANT',
        'occupancy': 'TENANT',
        'occupancyStatus': 'MOVING_IN',
        'status': 'PENDING',
        'rejectionReason': null,
        'ownerName': 'Suresh Rao',
        'ownerMobile': '9876543210',
        'selfRequested': true,
        'primary': false,
        'cancellable': true,
        'documents': [
          {'id': 'd1', 'kind': 'RENTAL_AGREEMENT', 'name': 'agreement.pdf', 'contentType': 'application/pdf',
           'sizeBytes': 25, 'url': 'http://x/api/v1/files/1'},
        ],
        'createdAt': '2026-12-01T10:00:00Z',
        'approvedAt': null,
      });
      expect(home.title, 'A-201, Greenwood Residency');
      expect(home.building, 'Tower A');
      expect(home.relation, HomeRelation.tenant);
      expect(home.occupancyStatus, HomeOccupancyStatus.movingIn);
      expect(home.status, HomeRequestStatus.pending);
      expect(home.isOwner, isFalse);
      expect(home.cancellable, isTrue);
      expect(home.documents.single.name, 'agreement.pdf');
      expect(home.ownerName, 'Suresh Rao');
    });

    test('office-added flats have no relation but keep the occupancy', () {
      final home = HomeSetupDto.request({
        'id': 'm2',
        'society': {'id': 's1', 'name': 'Greenwood Residency'},
        'flat': {'id': 'f2', 'tower': 'A', 'number': '1204'},
        'relation': null,
        'occupancy': 'OWNER',
        'status': 'ACTIVE',
        'selfRequested': false,
        'primary': true,
        'cancellable': false,
        'documents': <Object>[],
        'createdAt': '2026-11-01T10:00:00Z',
      });
      expect(home.relation, isNull);
      expect(home.isOwner, isTrue);
      expect(home.status, HomeRequestStatus.active);
    });

    test('requests send the backend enum names and owner details only for tenants', () {
      final owner = HomeSetupDto.requestToJson(const NewHomeRequest(
        flatId: 'f1',
        relation: HomeRelation.coOwner,
        occupancyStatus: HomeOccupancyStatus.letOut,
        ownerName: 'Ignored',
        ownerMobile: '9876543210',
      ));
      expect(owner, {'flatId': 'f1', 'relation': 'CO_OWNER', 'occupancyStatus': 'LET_OUT'});

      final tenant = HomeSetupDto.requestToJson(const NewHomeRequest(
        flatId: 'f1',
        relation: HomeRelation.tenant,
        occupancyStatus: HomeOccupancyStatus.residing,
        ownerName: ' Suresh Rao ',
        ownerMobile: '',
      ));
      expect(tenant, {'flatId': 'f1', 'relation': 'TENANT', 'occupancyStatus': 'RESIDING', 'ownerName': 'Suresh Rao'});

      final family = HomeSetupDto.requestToJson(const NewHomeRequest(
        flatId: 'f1',
        relation: HomeRelation.ownerFamily,
        occupancyStatus: HomeOccupancyStatus.movingIn,
      ));
      expect(family['relation'], 'OWNER_FAMILY');
      expect(family['occupancyStatus'], 'MOVING_IN');
    });
  });

  group('Add Home form', () {
    test('only owners can say the flat is let out or empty', () {
      expect(HomeRelation.owner.occupancyOptions, HomeOccupancyStatus.values);
      expect(HomeRelation.coOwner.occupancyOptions, HomeOccupancyStatus.values);
      expect(HomeRelation.ownerFamily.occupancyOptions, [HomeOccupancyStatus.residing, HomeOccupancyStatus.movingIn]);
      expect(HomeRelation.tenant.occupancyOptions, [HomeOccupancyStatus.residing, HomeOccupancyStatus.movingIn]);
      expect(HomeRelation.owner.documentTitle, 'Sales Deed');
      expect(HomeRelation.tenant.documentTitle, 'Rental Agreement');
    });

    test('changing an earlier step clears the later ones', () async {
      final container = await createTestContainer();
      final sub = container.listen(addHomeFormProvider, (_, _) {});
      addTearDown(sub.close);
      final form = container.read(addHomeFormProvider.notifier);
      const society = SocietyOption(id: 's1', name: 'Greenwood Residency', city: 'Pune');
      const building = BuildingOption(id: 'b1', code: 'A', name: 'Tower A');
      const flat = FlatOption(id: 'f1', number: '101', label: 'A-101');

      form
        ..selectCity('Pune')
        ..selectSociety(society)
        ..selectFlat(building, flat)
        ..selectSide(HomeSide.owner);
      expect(container.read(addHomeFormProvider).relation, isNull);
      form
        ..selectRelation(HomeRelation.owner)
        ..selectOccupancy(HomeOccupancyStatus.letOut);
      expect(container.read(addHomeFormProvider).canSubmit, isTrue);

      // A tenant cannot keep "let out".
      form.selectSide(HomeSide.tenant);
      var state = container.read(addHomeFormProvider);
      expect(state.relation, HomeRelation.tenant);
      expect(state.occupancyStatus, isNull);
      expect(state.canSubmit, isFalse);

      form
        ..selectOccupancy(HomeOccupancyStatus.residing)
        ..selectRelation(HomeRelation.ownerFamily);
      state = container.read(addHomeFormProvider);
      expect(state.occupancyStatus, HomeOccupancyStatus.residing, reason: 'still allowed for the family');

      form.selectCity('Mumbai');
      state = container.read(addHomeFormProvider);
      expect(state.city, 'Mumbai');
      expect(state.society, isNull);
      expect(state.flat, isNull);
      expect(state.relation, isNull);
    });

    test('at most three documents', () async {
      final container = await createTestContainer();
      final sub = container.listen(addHomeFormProvider, (_, _) {});
      addTearDown(sub.close);
      final form = container.read(addHomeFormProvider.notifier);
      for (var i = 0; i < 5; i++) {
        form.addDocument(HomeUpload(name: 'deed$i.pdf', bytes: Uint8List(1)));
      }
      final documents = container.read(addHomeFormProvider).documents;
      expect(documents, hasLength(AddHomeController.maxDocuments));
      form.removeDocument(documents.first);
      expect(container.read(addHomeFormProvider).documents.map((d) => d.name), ['deed1.pdf', 'deed2.pdf']);
    });
  });

  group('mock backend', () {
    late MockBackend backend;

    setUp(() {
      backend = MockBackend(latency: Duration.zero);
      final account = MockAccount(_newcomer);
      backend.accounts.add(account);
      backend.sessionUserId = _newcomer.id;
      addTearDown(backend.dispose);
    });

    test('lists the directory societies, buildings and flats', () {
      expect(backend.homeCountries().single.name, 'India');
      expect(backend.homeCities().map((c) => c.name), containsAll(['Pune', 'Bengaluru', 'Hyderabad']));
      final greenwood = backend.homeSocieties(city: 'Pune').single;
      expect(greenwood.name, 'Greenwood Residency');
      final towers = backend.homeBuildings(greenwood.id);
      expect(towers.map((t) => t.code), ['A', 'B', 'C']);
      final flats = backend.homeFlats(towers.first.id, query: '120');
      expect(flats.map((f) => f.label), containsAll(['A-1201', 'A-1202', 'A-1203', 'A-1204']));
    });

    test('a request waits, can be withdrawn, and approval makes a resident', () {
      final towers = backend.homeBuildings('soc_greenwood');
      final flats = backend.homeFlats(towers.first.id);
      final request = backend.requestHome(NewHomeRequest(
        flatId: flats.first.id,
        relation: HomeRelation.tenant,
        occupancyStatus: HomeOccupancyStatus.movingIn,
        ownerName: 'Suresh Rao',
      ));
      expect(request.status, HomeRequestStatus.pending);
      expect(() => backend.requestHome(NewHomeRequest(
            flatId: flats.first.id,
            relation: HomeRelation.owner,
            occupancyStatus: HomeOccupancyStatus.residing,
          )), throwsA(isA<ConflictException>()));
      expect(() => backend.requestHome(NewHomeRequest(
            flatId: flats[1].id,
            relation: HomeRelation.tenant,
            occupancyStatus: HomeOccupancyStatus.vacant,
          )), throwsA(isA<ValidationException>()));

      backend.cancelHomeRequest(request.id);
      expect(backend.myHomes(), isEmpty);

      for (var i = 1; i <= 3; i++) {
        backend.requestHome(NewHomeRequest(
          flatId: flats[i].id,
          relation: HomeRelation.owner,
          occupancyStatus: HomeOccupancyStatus.residing,
        ));
      }
      expect(() => backend.requestHome(NewHomeRequest(
            flatId: flats[5].id,
            relation: HomeRelation.owner,
            occupancyStatus: HomeOccupancyStatus.residing,
          )), throwsA(isA<ConflictException>()));

      expect(backend.decideMyHomeRequests(approve: true), 3);
      final user = backend.accountById(_newcomer.id)!.user;
      expect(user.role, UserRole.resident);
      expect(user.needsHome, isFalse);
      expect(user.resident!.flats, hasLength(3));
      expect(backend.myHomes().every((h) => h.status == HomeRequestStatus.active), isTrue);
      final notification = backend.notificationsFor(_newcomer.id).first;
      expect(notification.title, 'Residence approved');
      expect(notification.referenceType, 'RESIDENCE');
    });
  });
}
