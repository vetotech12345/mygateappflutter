import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/utils/formatters.dart';
import 'package:society_app/features/auth/data/mock_auth_repository.dart';
import 'package:society_app/features/parking/data/mock_parking_repository.dart';
import 'package:society_app/features/parking/domain/guard_parking.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';
import 'package:society_app/features/parking/domain/parking_models.dart';
import 'package:society_app/features/society/data/mock_society_repository.dart';
import 'package:society_app/features/vehicles/data/mock_vehicle_repository.dart';
import 'package:society_app/features/vehicles/domain/vehicle.dart';
import 'package:society_app/features/vehicles/domain/vehicle_type.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';
import 'package:society_app/mock/mock_backend.dart';

import '../helpers/test_harness.dart';

const _limitedGuardId = 'usr_grd_suresh';
const _flatA1204 = 'flat_A_1204';

Matcher _code(String code) => isA<AppException>().having((e) => e.code, 'code', code);

void main() {
  late MockBackend backend;
  late MockVehicleRepository vehicles;
  late MockParkingRepository parking;

  setUp(() {
    backend = MockBackend(latency: Duration.zero);
    vehicles = MockVehicleRepository(backend);
    parking = MockParkingRepository(backend);
  });
  tearDown(() => backend.dispose());

  void signInAs(String userId) => backend.sessionUserId = userId;
  DateTime tomorrow() => Formatters.startOfDay(DateTime.now()).add(const Duration(days: 1));

  group('resident vehicles', () {
    test('residents only see and open vehicles of their own flats', () async {
      signInAs(residentId);
      final page = await vehicles.getVehicles(size: 50);
      expect(page.items.map((v) => v.flat.label).toSet(), {'A-1204'});
      expect(page.items.map((v) => v.registrationNumber), containsAll(['MH12AB1234', 'MH14EF9012']));
      await expectLater(vehicles.getVehicle('veh_2001'), throwsA(isA<ForbiddenException>()));
    });

    test('registration rejects duplicates, foreign flats and too many vehicles', () async {
      signInAs(residentId);
      await expectLater(
        vehicles.create(const VehicleDraft(registrationNumber: 'MH 12 JK 3456', vehicleType: VehicleType.car, flatId: _flatA1204)),
        throwsA(_code('VEHICLE_ALREADY_REGISTERED')),
      );
      await expectLater(
        vehicles.create(const VehicleDraft(registrationNumber: 'MH12XY0001', vehicleType: VehicleType.car, flatId: 'flat_B_402')),
        throwsA(isA<ForbiddenException>()),
      );
      final draft = await vehicles.create(const VehicleDraft(
        registrationNumber: 'mh 12 xy 0001',
        vehicleType: VehicleType.car,
        flatId: _flatA1204,
        make: 'Tata',
        model: 'Punch',
        submitForApproval: false,
      ));
      expect(draft.registrationNumber, 'MH12XY0001');
      expect(draft.status, VehicleRegistrationStatus.notSubmitted);
      await vehicles.create(const VehicleDraft(registrationNumber: 'MH12XY0002', vehicleType: VehicleType.bike, flatId: _flatA1204));
      await expectLater(
        vehicles.create(const VehicleDraft(registrationNumber: 'MH12XY0003', vehicleType: VehicleType.car, flatId: _flatA1204)),
        throwsA(_code('VEHICLE_LIMIT_REACHED')),
      );
    });

    test('a saved vehicle is sent for approval once', () async {
      signInAs(residentId);
      final submitted = await vehicles.submitForApproval('veh_1004');
      expect(submitted.status, VehicleRegistrationStatus.pending);
      await expectLater(vehicles.submitForApproval('veh_1004'), throwsA(isA<ConflictException>()));
    });

    test('changing the number of an approved vehicle needs approval again and suspends its slot', () async {
      signInAs(residentId);
      final changed = await vehicles.update('veh_1001', const VehicleUpdate(registrationNumber: 'MH12AB9999'));
      expect(changed.status, VehicleRegistrationStatus.pending);
      final society = backend.parking.forSociety('soc_greenwood')!;
      expect(society.allocations.firstWhere((a) => a.vehicle?.id == 'veh_1001').status, AllocationStatus.suspended);

      final recoloured = await vehicles.update('veh_1002', const VehicleUpdate(color: 'Blue'));
      expect(recoloured.status, VehicleRegistrationStatus.approved);
      expect(recoloured.color, 'Blue');
    });
  });

  group('resident parking', () {
    test('requests need an approved vehicle, reject duplicates and can be cancelled', () async {
      signInAs(residentId);
      await expectLater(
        parking.createRequest(NewParkingRequest(
          type: ParkingRequestType.additionalSlot,
          flatId: _flatA1204,
          vehicleId: 'veh_1003',
          validFrom: tomorrow(),
          reason: 'Second car',
        )),
        throwsA(isA<ValidationException>()),
      );
      NewParkingRequest temporary({int days = 5}) => NewParkingRequest(
            type: ParkingRequestType.temporaryPermit,
            flatId: _flatA1204,
            vehicleNumber: 'GJ01AB2222',
            vehicleType: VehicleType.car,
            validFrom: tomorrow(),
            validUntil: tomorrow().add(Duration(days: days)),
            reason: 'Cousin visiting',
          );
      await expectLater(parking.createRequest(temporary(days: 45)), throwsA(isA<ValidationException>()));
      final created = await parking.createRequest(temporary());
      expect(created.status, ParkingRequestStatus.pending);
      await expectLater(parking.createRequest(temporary()), throwsA(_code('REQUEST_ALREADY_PENDING')));
      final cancelled = await parking.cancelRequest(created.id);
      expect(cancelled.status, ParkingRequestStatus.cancelled);
      await expectLater(
        parking.createRequest(NewParkingRequest(
          type: ParkingRequestType.temporaryPermit,
          flatId: 'flat_B_402',
          vehicleNumber: 'GJ01AB2223',
          validFrom: tomorrow(),
          validUntil: tomorrow().add(const Duration(days: 2)),
          reason: 'Not my flat',
        )),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('visitor parking links the existing visitor instead of creating a new one', () async {
      signInAs(residentId);
      final visitorsBefore = backend.visitors.length;
      final now = DateTime.now();
      final request = await parking.createVisitorRequest(NewVisitorParkingRequest(
        flatId: _flatA1204,
        visitorId: 'vis_1003',
        visitorName: 'Somebody Else',
        visitorMobile: '9811111111',
        vehicleNumber: 'MH 12 QQ 1111',
        vehicleType: VehicleType.car,
        expectedArrival: now.add(const Duration(hours: 1)),
        expectedDeparture: now.add(const Duration(hours: 3)),
        purpose: 'Dinner',
      ));
      expect(request.status, ParkingRequestStatus.approved, reason: 'Greenwood auto-approves when a slot is free');
      expect(request.assignedSlot, isNotNull);
      expect(request.visitor!.visitorId, 'vis_1003');
      expect(request.visitor!.name, 'Ananya Rao', reason: 'details come from the visitor record');
      expect(backend.visitors, hasLength(visitorsBefore));
    });

    test("visitors of another flat can't be linked", () async {
      signInAs(residentId);
      final now = DateTime.now();
      await expectLater(
        parking.createVisitorRequest(NewVisitorParkingRequest(
          flatId: _flatA1204,
          visitorId: 'vis_2002',
          visitorName: 'Kavya Menon',
          visitorMobile: '9844556677',
          vehicleNumber: 'MH12QQ2222',
          vehicleType: VehicleType.car,
          expectedArrival: now.add(const Duration(hours: 1)),
          expectedDeparture: now.add(const Duration(hours: 2)),
          purpose: 'Visit',
        )),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('booking fails with PARKING_UNAVAILABLE once the visitor bay is full', () async {
      signInAs(residentId);
      final from = DateTime.now().add(const Duration(hours: 1));
      final until = from.add(const Duration(hours: 1));
      Future<ParkingRequest> book(String number) => parking.createVisitorRequest(NewVisitorParkingRequest(
            flatId: _flatA1204,
            visitorName: 'Guest Visitor',
            visitorMobile: '9811111111',
            vehicleNumber: number,
            vehicleType: VehicleType.car,
            expectedArrival: from,
            expectedDeparture: until,
            purpose: 'Visit',
          ));
      final before = await parking.checkAvailability(
        usage: ParkingUsage.visitor,
        vehicleType: VehicleType.car,
        from: from,
        until: until,
      );
      expect(before.availableSlots, greaterThan(0));
      for (var i = 0; i < before.availableSlots; i++) {
        await book('MH12ZQ00${10 + i}');
      }
      await expectLater(book('MH12ZQ0099'), throwsA(_code('PARKING_UNAVAILABLE')));
      final after = await parking.checkAvailability(
        usage: ParkingUsage.visitor,
        vehicleType: VehicleType.car,
        from: from,
        until: until,
      );
      expect(after.hasCapacity, isFalse);
      expect(after.paidAlternativeAvailable, isTrue);
    });

    test('fee estimates come from the server, with free minutes and tax', () async {
      signInAs(residentId);
      final from = DateTime.now();
      final podium = await parking.createQuote(QuoteRequest.estimate(
        rateId: 'rate_gw_pub_car_hr',
        vehicleType: VehicleType.car,
        from: from,
        until: from.add(const Duration(hours: 3)),
      ));
      expect(podium.subtotal, const Money(12000));
      expect(podium.tax, const Money(2160));
      expect(podium.total, const Money(14160));
      expect(podium.taxLabel, 'GST 18%');

      final visitor = await parking.createQuote(QuoteRequest.estimate(
        rateId: 'rate_gw_vis_car_hr',
        vehicleType: VehicleType.car,
        from: from,
        until: from.add(const Duration(hours: 3)),
      ));
      expect(visitor.billableMinutes, 60, reason: 'first 2 hours free');
      expect(visitor.total, const Money(3540));

      await expectLater(
        parking.createQuote(QuoteRequest.estimate(
          rateId: 'rate_gw_pub_car_hr',
          vehicleType: VehicleType.scooter,
          from: from,
          until: from.add(const Duration(hours: 1)),
        )),
        throwsA(isA<ValidationException>()),
      );
    });

    test("residents can't read other flats' parking sessions", () async {
      signInAs(residentId);
      final mine = await parking.getSessions(const ParkingSessionQuery(size: 100));
      expect(mine.items, isNotEmpty);
      expect(mine.items.every((s) => s.flat?.label == 'A-1204'), isTrue);
      await expectLater(parking.getSession('pss_2003'), throwsA(isA<ForbiddenException>()));
    });

    test('the summary reports the overstay, the expiring permit and the rejected vehicle', () async {
      signInAs(residentId);
      final summary = await parking.getSummary();
      expect(
        summary.alerts.map((a) => a.type),
        containsAll([ParkingAlertType.overstay, ParkingAlertType.permitExpiring, ParkingAlertType.vehicleUpdate]),
      );
      expect(summary.unpaidAmount.isPositive, isTrue);
      expect(summary.approvedVehicleCount, 2);
    });
  });

  group('guard workflows', () {
    test('need the vehicle entry permission and an active shift', () async {
      signInAs(_limitedGuardId);
      await expectLater(parking.getGuardDashboard(), throwsA(isA<ForbiddenException>()));

      signInAs(guardId);
      final dashboard = await parking.getGuardDashboard();
      expect(dashboard.vehiclesInside, greaterThan(0));
      expect(dashboard.overstayCount, 1);

      final ramesh = backend.accountById(guardId)!;
      ramesh.user = ramesh.user.copyWith(guard: ramesh.user.guard!.copyWith(isOnDuty: false));
      await expectLater(parking.verifyVehicle('MH12JK3456'), throwsA(_code('GUARD_OFF_DUTY')));
    });

    test('a number alone is not enough: entry needs one fresh verification', () async {
      signInAs(guardId);
      final check = await parking.verifyVehicle('mh 12 jk 3456');
      expect(check.decision, VerificationDecision.allowed);
      expect(check.category, VehicleCategory.resident);
      expect(check.slot!.number, 'B1-003');

      final request = VehicleEntryRequest(
        verificationId: check.verificationId,
        vehicleNumber: check.vehicleNumber,
        entryType: VehicleCategory.resident,
        slotId: check.slot!.id,
      );
      final session = await parking.recordEntry(request, idempotencyKey: 'k1');
      expect(session.status, ParkingSessionStatus.active);

      final replay = await parking.recordEntry(request, idempotencyKey: 'k1');
      expect(replay.id, session.id, reason: 'a retried request returns the first entry');
      await expectLater(parking.recordEntry(request, idempotencyKey: 'k2'), throwsA(_code('VERIFICATION_EXPIRED')));
      await expectLater(
        parking.recordEntry(
          const VehicleEntryRequest(verificationId: 'made-up', vehicleNumber: 'MH12JK3456', entryType: VehicleCategory.resident),
          idempotencyKey: 'k3',
        ),
        throwsA(_code('VERIFICATION_EXPIRED')),
      );

      final again = await parking.verifyVehicle('MH12JK3456');
      expect(again.decision, VerificationDecision.alreadyInside);
      final society = backend.parking.forSociety('soc_greenwood')!;
      expect(society.sessions.where((s) => s.vehicleNumber == 'MH12JK3456' && s.isInside), hasLength(1));
    });

    test('a booked visitor vehicle enters with its slot and checks the visitor in', () async {
      signInAs(guardId);
      final check = await parking.verifyVehicle('MH12RT5566');
      expect(check.decision, VerificationDecision.allowed);
      expect(check.category, VehicleCategory.visitor);
      expect(check.slot!.number, 'V-04');
      expect(check.visitor!.visitorId, 'vis_1003');

      final session = await parking.recordEntry(
        VehicleEntryRequest(
          verificationId: check.verificationId,
          vehicleNumber: check.vehicleNumber,
          entryType: VehicleCategory.visitor,
          visitorId: check.visitor!.visitorId,
          parkingRequestId: check.parkingRequestId,
          slotId: check.slot!.id,
        ),
        idempotencyKey: 'v1',
      );
      expect(session.validUntil, isNotNull);
      expect(session.visitorId, 'vis_1003');
      expect(backend.visitorById('vis_1003').status, VisitorStatus.checkedIn);
    });

    test('a visitor still waiting for approval cannot enter by vehicle', () async {
      signInAs(guardId);
      final check = await parking.verifyVehicle('MH 12 KD 4521');
      expect(check.decision, VerificationDecision.needsVisitorApproval);
      expect(check.visitor!.visitorId, 'vis_1002');
      await expectLater(
        parking.recordEntry(
          VehicleEntryRequest(
            verificationId: check.verificationId,
            vehicleNumber: check.vehicleNumber,
            entryType: VehicleCategory.visitor,
          ),
          idempotencyKey: 'n1',
        ),
        throwsA(_code('ENTRY_NOT_AUTHORIZED')),
      );
    });

    test('society, staff and service vehicles are authorised by their permit', () async {
      signInAs(guardId);
      final service = await parking.verifyVehicle('MH12SR8080');
      expect(service.decision, VerificationDecision.allowed);
      expect(service.category, VehicleCategory.service);
      expect(service.warnings, isNotEmpty);

      final expired = await parking.verifyVehicle('MH12XX1111');
      expect(expired.decision, VerificationDecision.denied);
      expect(expired.reasons.single, contains('expired'));

      final suspended = await parking.verifyVehicle('MH12ZZ9999');
      expect(suspended.decision, VerificationDecision.denied);

      final societyVehicles = await parking.searchVehicles(query: 'MH12S', category: VehicleCategory.society);
      expect(societyVehicles.map((r) => r.vehicleNumber), ['MH12SV0001']);
    });

    test('unknown vehicles can only start authorised paid parking', () async {
      signInAs(guardId);
      final check = await parking.verifyVehicle('KA01ZZ7777');
      expect(check.decision, VerificationDecision.notRegistered);
      expect(check.paidParkingOffered, isTrue);
      final rate = check.rates.firstWhere((r) => r.id == 'rate_gw_pub_car_hr');
      final session = await parking.recordEntry(
        VehicleEntryRequest(
          verificationId: check.verificationId,
          vehicleNumber: check.vehicleNumber,
          entryType: VehicleCategory.paid,
          rateId: rate.id,
        ),
        idempotencyKey: 'p1',
      );
      expect(session.category, VehicleCategory.paid);
      expect(session.slot!.area.id, 'pa_gw_paid');
      expect(session.charges.paymentStatus, ParkingPaymentStatus.pending);
    });

    test('an overstaying visitor pays at the gate before the exit is recorded', () async {
      signInAs(guardId);
      await expectLater(parking.closeSession('pss_2004', idempotencyKey: 'e1'), throwsA(_code('PAYMENT_PENDING')));

      final quote = await parking.createQuote(const QuoteRequest.forSession('pss_2004'));
      expect(quote.total.isPositive, isTrue);
      await expectLater(
        parking.recordGatePayment('pss_2004', GatePaymentRequest(quoteId: quote.id, method: PaymentMethod.online),
            idempotencyKey: 'bad'),
        throwsA(isA<ValidationException>()),
      );
      final payment = await parking.recordGatePayment(
        'pss_2004',
        GatePaymentRequest(quoteId: quote.id, method: PaymentMethod.cash),
        idempotencyKey: 'pay1',
      );
      expect(payment.status, ParkingPaymentStatus.paid);
      expect(payment.receipt!.total, quote.total);

      final closed = await parking.closeSession('pss_2004', idempotencyKey: 'e2');
      expect(closed.status, ParkingSessionStatus.completed);
      expect(closed.exitAt, isNotNull);
      expect(backend.visitorById('vis_1004').status, VisitorStatus.checkedOut);
      await expectLater(parking.closeSession('pss_2004', idempotencyKey: 'e3'), throwsA(_code('SESSION_ALREADY_CLOSED')));
    });
  });

  test('switching society scopes every vehicle and parking query to that society', () async {
    signInAs(residentId);
    final society = MockSocietyRepository(backend, MockAuthRepository(backend, storageSignedInAs(residentId)));
    final user = await society.loadUserInSociety('soc_lakeview');
    expect(user.society!.name, 'Lakeview Towers');
    expect(user.resident!.primaryFlat.label, 'T1-North-0802');

    final mine = await vehicles.getVehicles();
    expect(mine.items.map((v) => v.registrationNumber), ['KA03MX7788']);
    await expectLater(vehicles.getVehicle('veh_1001'), throwsA(isA<NotFoundException>()));
    final config = await parking.getConfig();
    expect(config.paidParkingEnabled, isFalse);

    final now = DateTime.now();
    final booking = await parking.createVisitorRequest(NewVisitorParkingRequest(
      flatId: 'flat_LV_T1N_0802',
      visitorName: 'Lakeview Guest',
      visitorMobile: '9811111111',
      vehicleNumber: 'KA01AB0001',
      vehicleType: VehicleType.car,
      expectedArrival: now.add(const Duration(hours: 1)),
      expectedDeparture: now.add(const Duration(hours: 2)),
      purpose: 'Visit',
    ));
    expect(booking.status, ParkingRequestStatus.pending, reason: 'Lakeview office approves visitor parking');

    await expectLater(society.loadUserInSociety('soc_palm'), throwsA(_code('MEMBERSHIP_PENDING')));
    await expectLater(society.loadUserInSociety('soc_unknown'), throwsA(_code('SOCIETY_ACCESS_DENIED')));
  });
}
