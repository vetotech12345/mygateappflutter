import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:society_app/core/config/app_config.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/storage/storage_providers.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/features/auth/data/app_user_dto.dart';
import 'package:society_app/features/parking/application/parking_providers.dart';
import 'package:society_app/features/parking/data/mock_parking_repository.dart';
import 'package:society_app/features/parking/data/parking_dto.dart';
import 'package:society_app/features/parking/data/parking_remote_data_source.dart';
import 'package:society_app/features/parking/data/parking_repository_impl.dart';
import 'package:society_app/features/parking/data/unavailable_repositories.dart';
import 'package:society_app/features/parking/domain/guard_parking.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';
import 'package:society_app/features/parking/domain/parking_models.dart';
import 'package:society_app/features/society/data/society_dto.dart';
import 'package:society_app/features/vehicles/application/vehicle_providers.dart';
import 'package:society_app/features/vehicles/data/vehicle_dto.dart';
import 'package:society_app/features/vehicles/data/vehicle_repository_impl.dart';
import 'package:society_app/features/vehicles/domain/vehicle.dart';
import 'package:society_app/features/vehicles/domain/vehicle_number.dart';
import 'package:society_app/features/vehicles/domain/vehicle_type.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';

import '../helpers/test_harness.dart';

// JSON samples from docs/PARKING_API_REQUIREMENTS.md.

const _flat = {'id': 'flat_A_1204', 'tower': 'A', 'number': '1204'};
const _area = {'id': 'pa_gw_v', 'name': 'Visitor parking', 'level': 'G'};
const _slot = {'id': 'ps_v04', 'number': 'V-04', 'area': _area, 'vehicleTypes': ['CAR']};
const _rate = {
  'id': 'rate_gw_vis_car_hr',
  'code': 'VIS-CAR-HR',
  'name': 'Visitor car · hourly',
  'billingUnit': 'HOURLY',
  'vehicleType': 'CAR',
  'appliesTo': 'VISITOR',
  'amount': {'amount': '30.00', 'currency': 'INR'},
  'freeMinutes': 120,
  'gracePeriodMinutes': 15,
  'maxPerDay': {'amount': '300.00', 'currency': 'INR'},
};
const _session = {
  'id': 'pss_1001',
  'vehicleNumber': 'MH 12 AB 1234',
  'vehicleType': 'CAR',
  'category': 'VISITOR',
  'visitorId': 'vis_1005',
  'visitorName': 'Neha Kulkarni',
  'flat': _flat,
  'slot': _slot,
  'entryGate': {'id': 'gate_main', 'name': 'Main Gate'},
  'entryAt': '2026-11-12T10:00:00Z',
  'validUntil': '2026-11-12T12:00:00Z',
  'status': 'OVERSTAY',
  'charges': {
    'rate': _rate,
    'estimated': {'amount': '35.40', 'currency': 'INR'},
    'paymentStatus': 'PENDING',
  },
  'exitAllowed': false,
  'exitBlockedReason': '₹35.40 to collect before exit',
  'recordedBy': 'Ramesh Yadav',
};

class _MockRemote extends Mock implements ParkingRemoteDataSource {}

void main() {
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  test('GET /users/me: memberships and the active society survive the offline cache', () {
    final user = AppUserDto.fromJson({
      'id': 'usr_res_aarav',
      'name': 'Aarav Mehta',
      'mobile': '9876543210',
      'role': 'RESIDENT',
      'status': 'ACTIVE',
      'activeSocietyId': 'soc_greenwood',
      'memberships': [
        {'societyId': 'soc_greenwood', 'societyName': 'Greenwood Residency', 'role': 'RESIDENT', 'status': 'ACTIVE'},
        {'societyId': 'soc_lakeview', 'societyName': 'Lakeview Towers', 'role': 'RESIDENT', 'status': 'ACTIVE'},
        {'societyId': 'soc_admin', 'societyName': 'Admin Only', 'role': 'SOCIETY_ADMIN', 'status': 'ACTIVE'},
        {'societyId': 'soc_palm', 'societyName': 'Palm Meadows', 'role': 'RESIDENT', 'status': 'PENDING'},
      ],
      'resident': {
        'society': {'id': 'soc_greenwood', 'name': 'Greenwood Residency', 'city': 'Pune'},
        'flats': [
          {'id': 'f1', 'tower': 'T1', 'wing': 'North', 'number': '0802', 'label': 'T1-North-0802'},
        ],
        'primaryFlatId': 'f1',
        'occupancy': 'OWNER',
        'familyMembers': [],
      },
    });
    expect(user.activeSocietyId, 'soc_greenwood');
    expect(user.memberships, hasLength(4));
    expect(user.switchableMemberships.map((m) => m.societyId), ['soc_greenwood', 'soc_lakeview']);
    expect(user.hasMultipleSocieties, isTrue);
    expect(user.resident!.primaryFlat.label, 'T1-North-0802');

    final cached = AppUserDto.fromJson(AppUserDto.toJson(user));
    expect(cached.memberships, user.memberships);
    expect(cached.activeSocietyId, 'soc_greenwood');
    expect(cached.resident!.primaryFlat.wing, 'North');
  });

  test('GET /flats/{id} (existing backend DTO) maps tower, wing and floor', () {
    final flat = SocietyDto.flat({
      'id': 'f1',
      'towerCode': 'A',
      'towerName': 'Tower A',
      'wingName': null,
      'floorNumber': 12,
      'flatNumber': '1204',
      'label': 'A-1204',
      'flatType': '3BHK',
      'areaSqft': 1450,
      'status': 'ACTIVE',
    });
    expect(flat.towerName, 'Tower A');
    expect(flat.floorLabel, 'Floor 12');
    expect(flat.areaSqft, 1450);
    expect(SocietyDto.flat({'id': 'f2', 'towerCode': 'B', 'floorNumber': 0, 'flatNumber': 'G01'}).floorLabel, 'Ground floor');
  });

  test('vehicle (V1–V5): registration, slot and request bodies', () {
    final vehicle = VehicleDto.fromJson({
      'id': 'veh_1001',
      'registrationNumber': 'MH 12 AB 1234',
      'vehicleType': 'CAR',
      'make': 'Hyundai',
      'model': 'Creta',
      'color': 'White',
      'society': {'id': 'soc_greenwood', 'name': 'Greenwood Residency', 'city': 'Pune'},
      'flat': _flat,
      'ownerName': 'Aarav Mehta',
      'active': true,
      'registration': {
        'status': 'APPROVED',
        'submittedAt': '2026-01-10T05:00:00Z',
        'reviewedAt': '2026-01-11T06:00:00Z',
        'reviewedBy': 'Society Office',
      },
      'assignedSlot': {
        'id': 'ps_1',
        'number': 'B1-042',
        'area': {'id': 'pa_gw_b1', 'name': 'Basement 1', 'level': 'B1'},
        'vehicleTypes': ['CAR'],
      },
      'createdAt': '2026-01-10T05:00:00Z',
    });
    expect(vehicle.registrationNumber, 'MH12AB1234');
    expect(vehicle.isApproved, isTrue);
    expect(vehicle.registration.reviewedBy, 'Society Office');
    expect(vehicle.assignedSlot!.label, 'B1-042 · Basement 1');
    expect(vehicle.assignedSlot!.vehicleTypes, {VehicleType.car});

    final draft = VehicleDto.draftToJson(const VehicleDraft(
      registrationNumber: 'mh 14 ef 9012',
      vehicleType: VehicleType.scooter,
      flatId: 'flat_A_1204',
      make: ' Honda ',
    ));
    expect(draft, containsPair('registrationNumber', 'MH14EF9012'));
    expect(draft, containsPair('vehicleType', 'SCOOTER'));
    expect(draft, containsPair('make', 'Honda'));
    expect(draft, containsPair('submitForApproval', true));
    expect(VehicleDto.updateToJson(const VehicleUpdate(color: 'Red')), {'color': 'Red'});
  });

  test('config (P1), summary (P2) and availability (P9)', () {
    final config = ParkingDto.config({
      'visitorParkingEnabled': true,
      'paidParkingEnabled': true,
      'onlinePaymentEnabled': false,
      'maxVisitorParkingHours': 12,
      'vehicleNumberFormat': 'GENERIC',
      'rules': ['Park only in your allotted slot.'],
      'areas': [
        {
          'id': 'pa_gw_open',
          'name': 'Open common parking',
          'usage': 'COMMON',
          'vehicleTypes': ['CAR'],
          'totalSlots': 6,
          'availableSlots': 2,
          'reserved': false,
        },
      ],
    });
    expect(config.vehicleNumberFormat, VehicleNumberFormat.generic);
    expect(config.areas.single.usage, ParkingUsage.common);
    expect(config.areas.single.occupiedSlots, 4);
    expect(config.onlinePaymentEnabled, isFalse);

    final summary = ParkingDto.summary({
      'vehicleCount': 3,
      'approvedVehicleCount': 2,
      'unpaidAmount': {'amount': '35.40', 'currency': 'INR'},
      'alerts': [
        {
          'id': 'alr_1',
          'type': 'PERMIT_EXPIRING',
          'severity': 'WARNING',
          'title': 'Permit expires in 5 days',
          'message': 'GW-TMP-0007',
          'at': '2026-11-12T04:00:00Z',
        },
      ],
    });
    expect(summary.unpaidAmount, const Money(3540));
    expect(summary.alerts.single.type, ParkingAlertType.permitExpiring);
    expect(summary.alerts.single.severity, AlertSeverity.warning);

    final availability = ParkingDto.availability({
      'usage': 'VISITOR',
      'vehicleType': 'CAR',
      'from': '2026-11-12T12:00:00Z',
      'until': '2026-11-12T14:00:00Z',
      'availableSlots': 0,
      'totalSlots': 8,
      'areas': [
        {'area': _area, 'available': 0, 'total': 8},
      ],
      'nextAvailableAt': '2026-11-12T15:00:00Z',
      'paidAlternativeAvailable': true,
    });
    expect(availability.hasCapacity, isFalse);
    expect(availability.paidAlternativeAvailable, isTrue);
    expect(availability.areas.single.total, 8);
  });

  test('visitor parking request (P5–P8) keeps the linked visitor and slot', () {
    final request = ParkingDto.request({
      'id': 'prq_1001',
      'referenceNumber': 'PR-1042',
      'type': 'VISITOR_SLOT',
      'status': 'APPROVED',
      'flat': _flat,
      'vehicleNumber': 'MH14XY4321',
      'vehicleType': 'CAR',
      'createdAt': '2026-11-12T09:00:00Z',
      'decidedAt': '2026-11-12T09:00:01Z',
      'decidedBy': 'Auto-approved',
      'assignedSlot': _slot,
      'visitor': {
        'visitorId': 'vis_1005',
        'name': 'Neha Kulkarni',
        'mobile': '9822012345',
        'purpose': 'Family visit',
        'expectedArrival': '2026-11-12T12:30:00Z',
        'expectedDeparture': '2026-11-12T16:30:00Z',
      },
    });
    expect(request.type, ParkingRequestType.visitorSlot);
    expect(request.status, ParkingRequestStatus.approved);
    expect(request.visitor!.visitorId, 'vis_1005');
    expect(request.assignedSlot!.number, 'V-04');
    expect(request.displayVehicleNumber, 'MH 14 XY 4321');

    final body = ParkingDto.visitorRequestToJson(NewVisitorParkingRequest(
      flatId: 'flat_A_1204',
      visitorId: 'vis_1005',
      visitorName: ' Neha ',
      visitorMobile: '9822012345',
      vehicleNumber: 'mh 14 xy 4321',
      vehicleType: VehicleType.car,
      expectedArrival: DateTime.utc(2026, 11, 12, 12, 30),
      expectedDeparture: DateTime.utc(2026, 11, 12, 16, 30),
      purpose: 'Family visit',
      parkingType: VisitorParkingType.paid,
    ));
    expect(body, containsPair('vehicleNumber', 'MH14XY4321'));
    expect(body, containsPair('parkingType', 'PAID'));
    expect(body, containsPair('expectedArrival', '2026-11-12T12:30:00.000Z'));
  });

  test('session (P12), quote (P11) and payment with receipt (P14)', () {
    final session = ParkingDto.session(_session);
    expect(session.vehicleNumber, 'MH12AB1234');
    expect(session.status, ParkingSessionStatus.overstay);
    expect(session.isInside, isTrue);
    expect(session.exitAllowed, isFalse);
    expect(session.charges.estimated, const Money(3540));
    expect(session.charges.paymentStatus, ParkingPaymentStatus.pending);
    expect(session.charges.rate!.freeMinutes, 120);

    final quote = ParkingDto.quote({
      'id': 'qt_5001',
      'rate': _rate,
      'from': '2026-11-12T10:00:00Z',
      'until': '2026-11-12T13:00:00Z',
      'billableMinutes': 60,
      'lines': [
        {'label': '1 hour × ₹30.00', 'amount': {'amount': '30.00', 'currency': 'INR'}},
      ],
      'subtotal': {'amount': '30.00', 'currency': 'INR'},
      'tax': {'amount': '5.40', 'currency': 'INR'},
      'taxLabel': 'GST 18%',
      'total': {'amount': '35.40', 'currency': 'INR'},
      'calculatedAt': '2026-11-12T13:00:00Z',
      'expiresAt': '2026-11-12T13:10:00Z',
    });
    expect(quote.total, const Money(3540));
    expect(quote.lines.single.amount, const Money(3000));
    expect(quote.isExpiredAt(DateTime.utc(2026, 11, 12, 13, 11)), isTrue);

    final payment = ParkingDto.payment({
      'id': 'pay_1001',
      'status': 'PAID',
      'amount': {'amount': '35.40', 'currency': 'INR'},
      'method': 'UPI_AT_GATE',
      'purpose': 'SESSION',
      'sessionId': 'pss_1001',
      'createdAt': '2026-11-12T13:00:00Z',
      'paidAt': '2026-11-12T13:00:00Z',
      'receipt': {
        'receiptNumber': 'GW-RC-2026-00031',
        'issuedAt': '2026-11-12T13:00:00Z',
        'lines': [
          {'label': '1 hour × ₹30.00', 'amount': '30.00'},
        ],
        'total': {'amount': '35.40', 'currency': 'INR'},
      },
    });
    expect(payment.method, PaymentMethod.upiAtGate);
    expect(payment.receipt!.receiptNumber, 'GW-RC-2026-00031');
    expect(payment.receipt!.lines.single.amount, const Money(3000));
  });

  test('guard verification (G4), search (G2) and dashboard (G1)', () {
    final verification = ParkingDto.verification({
      'verificationId': 'vrf_7001',
      'vehicleNumber': 'MH12KD4521',
      'decision': 'NEEDS_VISITOR_APPROVAL',
      'category': 'VISITOR',
      'summary': 'Visitor Manoj Pillai · A-1204',
      'visitor': {'visitorId': 'vis_1002', 'name': 'Manoj Pillai', 'status': 'PENDING', 'flat': _flat},
      'reasons': ['Waiting for A-1204 to approve Manoj Pillai.'],
      'activeSession': _session,
      'expiresAt': '2026-11-12T13:05:00Z',
    });
    expect(verification.decision, VerificationDecision.needsVisitorApproval);
    expect(verification.canEnter, isFalse);
    expect(verification.visitor!.status, VisitorStatus.pending);
    expect(verification.activeSession!.id, 'pss_1001');

    final result = ParkingDto.searchResult({
      'vehicleNumber': 'MH12SR8080',
      'category': 'SERVICE',
      'ownerLabel': 'Service · Otis Elevators',
      'permit': {'id': 'pmt_s003', 'permitNumber': 'GW-SVC-0011', 'type': 'SERVICE', 'status': 'ACTIVE'},
      'insideNow': false,
    });
    expect(result.category, VehicleCategory.service);
    expect(result.permit!.type, PermitType.service);

    final dashboard = ParkingDto.guardDashboard({
      'vehiclesInside': 4,
      'todayEntries': 6,
      'areas': [
        {'id': 'a', 'name': 'Visitor parking', 'usage': 'VISITOR', 'totalSlots': 10, 'availableSlots': 3},
      ],
      'recentSessions': [_session],
    });
    expect(dashboard.availableSlots, 3);
    expect(dashboard.recentSessions.single.category, VehicleCategory.visitor);
  });

  test('society-office payment methods (UPI, BANK_TRANSFER) are recognised', () {
    Map<String, dynamic> payment(String method) => {
          'id': 'pay_$method',
          'status': 'PAID',
          'amount': {'amount': '590.00', 'currency': 'INR'},
          'method': method,
          'purpose': 'PERMIT',
          'createdAt': '2026-11-12T13:00:00Z',
        };
    expect(ParkingDto.payment(payment('UPI')).method, PaymentMethod.upi);
    expect(ParkingDto.payment(payment('BANK_TRANSFER')).method, PaymentMethod.bankTransfer);
    expect(ParkingDto.payment(payment('SOMETHING_NEW')).method, isNull, reason: 'unknown methods do not crash');
  });

  test('missing required fields surface as a server error, not a crash', () {
    expect(() => ParkingDto.session(const {'id': 'x'}), throwsA(isA<ServerException>()));
  });

  group('real repository', () {
    late _MockRemote remote;
    late ParkingRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = ParkingRepositoryImpl(remote);
    });

    test('sends the idempotency key and a normalised entry body', () async {
      when(() => remote.recordEntry(any(), any())).thenAnswer((_) async => Map<String, dynamic>.of(_session));
      final session = await repository.recordEntry(
        const VehicleEntryRequest(verificationId: 'vrf_1', vehicleNumber: 'mh 12 ab 1234', entryType: VehicleCategory.visitor),
        idempotencyKey: 'key-1',
      );
      expect(session.id, 'pss_1001');
      final body = verify(() => remote.recordEntry(captureAny(), 'key-1')).captured.single as Map<String, dynamic>;
      expect(body, containsPair('vehicleNumber', 'MH12AB1234'));
      expect(body, containsPair('entryType', 'VISITOR'));
      expect(body, containsPair('verificationId', 'vrf_1'));
    });

    test('passes backend errors such as PARKING_UNAVAILABLE through unchanged', () async {
      when(() => remote.createVisitorRequest(any()))
          .thenThrow(const ConflictException('No visitor parking is free.', 'PARKING_UNAVAILABLE'));
      await expectLater(
        repository.createVisitorRequest(NewVisitorParkingRequest(
          flatId: 'f1',
          visitorName: 'Neha',
          visitorMobile: '9822012345',
          vehicleNumber: 'MH14XY4321',
          vehicleType: VehicleType.car,
          expectedArrival: DateTime(2026),
          expectedDeparture: DateTime(2026, 1, 1, 2),
          purpose: 'Visit',
        )),
        throwsA(isA<ConflictException>().having((e) => e.code, 'code', 'PARKING_UNAVAILABLE')),
      );
    });

    test('maps network failures for the UI', () async {
      when(() => remote.summary()).thenThrow(const NetworkException());
      await expectLater(repository.getSummary(), throwsA(isA<NetworkException>()));
    });
  });

  test('without the parking API the app reports the feature as unavailable and calls nothing', () async {
    await expectLater(const UnavailableParkingRepository().getSummary(), throwsA(isA<FeatureUnavailableException>()));
    await expectLater(
      const UnavailableParkingRepository().verifyVehicle('MH12AB1234'),
      throwsA(isA<FeatureUnavailableException>()),
    );
    await expectLater(const UnavailableVehicleRepository().getVehicles(), throwsA(isA<FeatureUnavailableException>()));
  });

  test('the build configuration selects mock, real or unavailable implementations', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer containerFor(AppConfig config) {
      final container = ProviderContainer(overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(prefs),
        tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      ]);
      addTearDown(container.dispose);
      return container;
    }

    final mock = containerFor(testConfig);
    expect(mock.read(parkingBackendModeProvider), ParkingBackendMode.mock);
    expect(mock.read(parkingRepositoryProvider), isA<MockParkingRepository>());

    final withoutApi = containerFor(testConfig.copyWith(useMockData: false));
    expect(withoutApi.read(parkingAvailableProvider), isFalse);
    expect(withoutApi.read(parkingRepositoryProvider), isA<UnavailableParkingRepository>());
    expect(withoutApi.read(vehicleRepositoryProvider), isA<UnavailableVehicleRepository>());

    final live = containerFor(testConfig.copyWith(useMockData: false, parkingApiEnabled: true));
    expect(live.read(parkingBackendModeProvider), ParkingBackendMode.live);
    expect(live.read(parkingRepositoryProvider), isA<ParkingRepositoryImpl>());
    expect(live.read(vehicleRepositoryProvider), isA<VehicleRepositoryImpl>());

    // Production can never run on mocks, whatever is requested.
    expect(AppConfig.resolveUseMock(requested: true, environment: AppEnvironment.prod), isFalse);
  });
}
