// End-to-end contract test against a running backend. Skipped by default.
//
// It drives the app's real data layer (ApiClient + AuthInterceptor, the auth,
// society, vehicle and parking repositories and their DTOs) against the
// Spring Boot server, so a field-name or enum mismatch fails here instead of
// in front of a resident or guard. Admin-only setup (parking settings,
// areas, slots, rates, approvals) uses raw API calls, as the app has no admin
// screens.
//
// Needs the backend running with the dev profile (demo accounts, OTP 123456):
//   flutter test test/live --dart-define=LIVE_API_BASE_URL=http://localhost:8080
//
// It creates data (vehicles, requests, sessions, payments) in that database.

import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_client.dart';
import 'package:society_app/core/network/auth_interceptor.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/core/utils/idempotency.dart';
import 'package:society_app/features/auth/data/auth_remote_data_source.dart';
import 'package:society_app/features/auth/data/auth_repository_impl.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/auth/domain/auth_repository.dart';
import 'package:society_app/features/notifications/data/notification_dto.dart';
import 'package:society_app/features/notifications/data/notification_remote_data_source.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/shared/models/paginated.dart';
import 'package:society_app/features/parking/data/parking_remote_data_source.dart';
import 'package:society_app/features/parking/data/parking_repository_impl.dart';
import 'package:society_app/features/parking/domain/guard_parking.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';
import 'package:society_app/features/parking/domain/parking_models.dart';
import 'package:society_app/features/society/data/society_repository_impl.dart';
import 'package:society_app/features/vehicles/data/vehicle_remote_data_source.dart';
import 'package:society_app/features/vehicles/data/vehicle_repository_impl.dart';
import 'package:society_app/features/vehicles/domain/vehicle.dart';
import 'package:society_app/features/vehicles/domain/vehicle_number.dart';
import 'package:society_app/features/vehicles/domain/vehicle_type.dart';

const _baseUrl = String.fromEnvironment('LIVE_API_BASE_URL');
const _otp = String.fromEnvironment('LIVE_API_OTP', defaultValue: '123456');

const _residentMobile = '9876543210';
const _guardMobile = '9876500001';
const _limitedGuardMobile = '9876500003';
const _adminMobile = '9876500100';

/// A signed-in user talking to the backend through the app's own client.
class _Session {
  _Session(this.api, this.auth, this.dio);

  final ApiClient api;
  final AuthRepositoryImpl auth;

  /// For admin endpoints whose responses the app never reads (arrays from POST).
  final Dio dio;

  ParkingRepositoryImpl get parking => ParkingRepositoryImpl(ParkingRemoteDataSource(api));
  VehicleRepositoryImpl get vehicles => VehicleRepositoryImpl(VehicleRemoteDataSource(api));
  SocietyRepositoryImpl get society =>
      SocietyRepositoryImpl(SocietyRemoteDataSource(api), auth, profileApiEnabled: true);
}

Future<_Session> _signIn(String mobile) async {
  final storage = InMemoryTokenStorage();
  BaseOptions options() => BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      );
  final dio = Dio(options());
  final interceptor = AuthInterceptor(storage: storage, refreshClient: Dio(options()), onSessionExpired: () {})
    ..attach(dio);
  dio.interceptors.add(interceptor);
  final api = ApiClient(dio);
  final auth = AuthRepositoryImpl(AuthRemoteDataSource(api), storage);
  OtpChallenge challenge;
  try {
    challenge = await auth.requestOtp(mobile);
  } on AppException catch (error) {
    // A re-run within the OTP resend cooldown: wait it out once.
    final wait = int.tryParse(RegExp(r'wait (\d+) seconds').firstMatch(error.message)?.group(1) ?? '');
    if (wait == null) rethrow;
    await Future<void>.delayed(Duration(seconds: wait + 1));
    challenge = await auth.requestOtp(mobile);
  }
  await auth.verifyOtp(challenge: challenge, otp: _otp);
  return _Session(api, auth, dio);
}

final _random = Random();

/// Random plate in the Indian format, unique enough per run.
String _plate(String state) {
  String letter() => String.fromCharCode(65 + _random.nextInt(26));
  final digits = (1000 + _random.nextInt(9000)).toString();
  return '$state${10 + _random.nextInt(89)}Q${letter()}$digits';
}

Matcher _code(String code) => isA<AppException>().having((e) => e.code, 'code', code);

void main() {
  final skip = _baseUrl.isEmpty ? 'Set --dart-define=LIVE_API_BASE_URL to run against a backend' : null;

  late _Session admin;
  late _Session resident;
  late _Session guard;
  late String societyId;
  late AppUser residentUser;
  late FlatRefHolder flat;
  late String residentPlate;
  late Vehicle vehicle;
  late ParkingRequest visitorBooking;
  late String visitorPlate;

  setUpAll(() async {
    if (skip != null) return;
    admin = await _signIn(_adminMobile);
    final adminMe = await admin.api.getJson('/api/v1/users/me');
    societyId = adminMe['activeSocietyId'] as String;

    // Society parking policy: everything the app shows must come from here.
    await admin.api.putJson('/api/v1/societies/$societyId/parking/settings', body: {
      'visitorParkingEnabled': true,
      'visitorParkingAutoApprove': true,
      'maxVisitorParkingHours': 12,
      'paidParkingEnabled': true,
      'externalPaidParkingAllowed': true,
      'freeGraceMinutes': 0,
      'maxVehiclesPerFlat': 20,
      'maxTemporaryPermitDays': 30,
      'residentEntryRequiresPermit': false,
      'paymentRequiredBeforeExit': true,
      'emergencyOverrideAllowed': true,
      'vehicleNumberFormat': 'INDIA',
      'allowedVehicleTypes': <String>[],
      'acceptedPaymentMethods': <String>[],
      'currency': 'INR',
      'rules': ['Park only in your allotted slot.', 'Visitor vehicles must leave by 11 PM.'],
    });

    // Areas and slots (created once, reused on later runs).
    final areas = await admin.api.getList('/api/v1/parking/areas');
    Future<void> area(String code, String name, String usage, String prefix, int count, String vehicleType) async {
      var existing = areas.where((a) => a['code'] == code).firstOrNull;
      existing ??= await admin.api.postJson('/api/v1/parking/areas', body: {
        'code': code,
        'name': name,
        'level': 'G',
        'usage': usage,
        'vehicleTypes': [vehicleType],
      });
      if (((existing['totalSlots'] as num?) ?? 0) == 0) {
        // Returns a JSON array of the created slots.
        await admin.dio.post<dynamic>('/api/v1/parking/slots/bulk', data: {
          'areaId': existing['id'],
          'prefix': prefix,
          'from': 1,
          'to': count,
          'padding': 3,
          'vehicleType': vehicleType,
        });
      }
    }

    await area('LV-RES', 'Live resident basement', 'RESIDENT', 'LR-', 20, 'CAR');
    await area('LV-VIS', 'Live visitor bay', 'VISITOR', 'LV-', 10, 'CAR');
    await area('LV-PAID', 'Live paid podium', 'PAID', 'LP-', 10, 'CAR');

    // Rates: no free time, so a paid session owes money immediately.
    final rates = await admin.api.getList('/api/v1/parking/rates', query: {'includeInactive': true});
    Future<void> rate(Map<String, dynamic> body) async {
      if (rates.any((r) => r['code'] == body['code'])) return;
      await admin.api.postJson('/api/v1/parking/rates', body: body);
    }

    await rate({
      'code': 'LV-PUB-CAR-HR',
      'name': 'Live podium car · hourly',
      'vehicleType': 'CAR',
      'appliesTo': 'PUBLIC',
      'billingUnit': 'HOURLY',
      'amount': '40.00',
      'freeMinutes': 0,
      'gracePeriodMinutes': 0,
      'taxPercent': '18.00',
      'taxLabel': 'GST 18%',
    });
    await rate({
      'code': 'LV-RES-CAR-MON',
      'name': 'Live monthly permit · car',
      'vehicleType': 'CAR',
      'appliesTo': 'RESIDENT',
      'billingUnit': 'MONTHLY',
      'amount': '1500.00',
      'taxPercent': '18.00',
      'taxLabel': 'GST 18%',
    });

    // The guard needs the VEHICLE_ENTRY toggle and an active shift.
    guard = await _signIn(_guardMobile);
    final guardMe = await guard.api.getJson('/api/v1/users/me');
    final guardId = (guardMe['guard'] as Map)['id'] as String;
    await admin.api.putJson('/api/v1/guards/$guardId', body: {
      'permissions': ['VISITOR_ENTRY', 'DELIVERY_ENTRY', 'STAFF_ATTENDANCE', 'VEHICLE_ENTRY'],
    });
    await guard.api.postJson('/api/v1/guards/me/duty', body: {'onDuty': true});

    resident = await _signIn(_residentMobile);
  });

  group('resident through the app data layer', () {
    test('profile, society and flat details parse', () async {
      residentUser = await resident.auth.fetchCurrentUser();
      expect(residentUser.role, UserRole.resident);
      expect(residentUser.activeSocietyId, societyId);
      expect(residentUser.memberships, isNotEmpty);
      flat = FlatRefHolder(residentUser.resident!.primaryFlat.id, residentUser.resident!.primaryFlat.label);

      final profile = await resident.society.getMySociety();
      expect(profile.id, societyId);
      expect(profile.towers, isNotEmpty);
      final details = await resident.society.getFlatDetails(flat.id);
      expect(details.label, flat.label);
      expect(details.floor, isNotNull);
    }, skip: skip);

    test('parking config shows the society policy and areas', () async {
      final config = await resident.parking.getConfig();
      expect(config.visitorParkingEnabled, isTrue);
      expect(config.paidParkingEnabled, isTrue);
      expect(config.onlinePaymentEnabled, isFalse);
      expect(config.rules, contains('Park only in your allotted slot.'));
      expect(config.areas.map((a) => a.code), containsAll(['LV-RES', 'LV-VIS', 'LV-PAID']));
      expect(config.areas.firstWhere((a) => a.code == 'LV-VIS').usage, ParkingUsage.visitor);
    }, skip: skip);

    test('registers a vehicle, rejects a duplicate and sees the approval', () async {
      residentPlate = _plate('MH');
      vehicle = await resident.vehicles.create(VehicleDraft(
        registrationNumber: VehicleNumber.display(residentPlate),
        vehicleType: VehicleType.car,
        flatId: flat.id,
        make: 'Tata',
        model: 'Nexon',
        color: 'Blue',
      ));
      expect(vehicle.registrationNumber, residentPlate);
      expect(vehicle.status, VehicleRegistrationStatus.pending);
      await expectLater(
        resident.vehicles.create(VehicleDraft(registrationNumber: residentPlate, vehicleType: VehicleType.car, flatId: flat.id)),
        throwsA(_code('VEHICLE_ALREADY_REGISTERED')),
      );
      final page = await resident.vehicles.getVehicles(search: residentPlate);
      expect(page.items.map((v) => v.id), contains(vehicle.id));

      await admin.api.postJson('/api/v1/vehicles/${vehicle.id}/approve', body: {'remarks': 'RC verified'});
      vehicle = await resident.vehicles.getVehicle(vehicle.id);
      expect(vehicle.isApproved, isTrue);
      expect(vehicle.registration.reviewedAt, isNotNull);
    }, skip: skip);

    test('additional slot request is approved by the office and becomes an allocation', () async {
      final request = await resident.parking.createRequest(NewParkingRequest(
        type: ParkingRequestType.additionalSlot,
        flatId: flat.id,
        vehicleId: vehicle.id,
        validFrom: DateTime.now().add(const Duration(seconds: 2)),
        reason: 'Live test slot',
      ));
      expect(request.status, ParkingRequestStatus.pending);
      await admin.api.postJson('/api/v1/parking/requests/${request.id}/approve', body: {'remarks': 'Allotted'});

      final allocations = await resident.parking.getMyAllocations();
      final mine = allocations.where((a) => a.vehicle?.id == vehicle.id).toList();
      expect(mine, isNotEmpty);
      expect(mine.first.status, AllocationStatus.active);
      final permits = await resident.parking.getMyPermits();
      expect(permits, isA<List<ParkingPermit>>());
      final requests = await resident.parking.getMyRequests(const ParkingRequestQuery(size: 50));
      expect(requests.items.firstWhere((r) => r.id == request.id).status, ParkingRequestStatus.approved);
    }, skip: skip);

    test('temporary permit request: duplicate refused, cancellation works', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      NewParkingRequest temporary(String plate) => NewParkingRequest(
            type: ParkingRequestType.temporaryPermit,
            flatId: flat.id,
            vehicleNumber: plate,
            vehicleType: VehicleType.car,
            validFrom: tomorrow,
            validUntil: tomorrow.add(const Duration(days: 3)),
            reason: 'Guest staying for three days',
          );
      final guestPlate = _plate('KA');
      final request = await resident.parking.createRequest(temporary(guestPlate));
      expect(request.status, ParkingRequestStatus.pending);
      await expectLater(resident.parking.createRequest(temporary(guestPlate)), throwsA(_code('REQUEST_ALREADY_PENDING')));
      final cancelled = await resident.parking.cancelRequest(request.id);
      expect(cancelled.status, ParkingRequestStatus.cancelled);
    }, skip: skip);

    test('paid monthly permit request carries the monthly rate', () async {
      final rates = await resident.parking.getRates(vehicleType: VehicleType.car);
      final monthly = rates.firstWhere((r) => r.code == 'LV-RES-CAR-MON');
      expect(monthly.billingUnit, BillingUnit.monthly);
      final request = await resident.parking.createRequest(NewParkingRequest(
        type: ParkingRequestType.paidPermit,
        flatId: flat.id,
        vehicleId: vehicle.id,
        rateId: monthly.id,
        validFrom: DateTime.now().add(const Duration(days: 1)),
        reason: 'Monthly podium permit',
      ));
      expect(request.status, ParkingRequestStatus.pending);
      expect(request.rate?.id, monthly.id);
      final cancelled = await resident.parking.cancelRequest(request.id);
      expect(cancelled.status, ParkingRequestStatus.cancelled);
    }, skip: skip);

    test('availability, rates and a server fee estimate', () async {
      final now = DateTime.now();
      final availability = await resident.parking.checkAvailability(
        usage: ParkingUsage.visitor,
        vehicleType: VehicleType.car,
        from: now.add(const Duration(hours: 1)),
        until: now.add(const Duration(hours: 3)),
      );
      expect(availability.totalSlots, greaterThan(0));
      final rates = await resident.parking.getRates(vehicleType: VehicleType.car);
      final hourly = rates.firstWhere((r) => r.code == 'LV-PUB-CAR-HR');
      expect(hourly.amount, const Money(4000));
      final quote = await resident.parking.createQuote(QuoteRequest.estimate(
        rateId: hourly.id,
        vehicleType: VehicleType.car,
        from: now,
        until: now.add(const Duration(hours: 3)),
      ));
      expect(quote.subtotal, const Money(12000));
      expect(quote.tax, const Money(2160));
      expect(quote.total, const Money(14160));
      expect(quote.lines, isNotEmpty);
    }, skip: skip);

    test('books visitor parking (auto-approved with a slot) and lists it', () async {
      visitorPlate = _plate('MH');
      final now = DateTime.now();
      visitorBooking = await resident.parking.createVisitorRequest(NewVisitorParkingRequest(
        flatId: flat.id,
        visitorName: 'Kiran Rao',
        visitorMobile: '9812345678',
        vehicleNumber: VehicleNumber.display(visitorPlate),
        vehicleType: VehicleType.car,
        expectedArrival: now.add(const Duration(minutes: 5)),
        expectedDeparture: now.add(const Duration(hours: 3)),
        purpose: 'Dinner',
      ));
      expect(visitorBooking.type, ParkingRequestType.visitorSlot);
      expect(visitorBooking.status, ParkingRequestStatus.approved);
      expect(visitorBooking.assignedSlot, isNotNull);
      expect(visitorBooking.visitor!.name, 'Kiran Rao');
      final mine = await resident.parking.getMyRequests(
        const ParkingRequestQuery(type: ParkingRequestType.visitorSlot, size: 50),
      );
      expect(mine.items.map((r) => r.id), contains(visitorBooking.id));
      final summary = await resident.parking.getSummary();
      expect(summary.vehicleCount, greaterThan(0));
    }, skip: skip);

    test('a full visitor bay is reported as PARKING_UNAVAILABLE', () async {
      final from = DateTime.now().add(const Duration(days: 1));
      final until = from.add(const Duration(hours: 2));
      final availability = await resident.parking.checkAvailability(
        usage: ParkingUsage.visitor,
        vehicleType: VehicleType.car,
        from: from,
        until: until,
      );
      Future<ParkingRequest> book(String plate) => resident.parking.createVisitorRequest(NewVisitorParkingRequest(
            flatId: flat.id,
            visitorName: 'Bay Filler',
            visitorMobile: '9811111111',
            vehicleNumber: plate,
            vehicleType: VehicleType.car,
            expectedArrival: from,
            expectedDeparture: until,
            purpose: 'Visit',
          ));
      expect(availability.availableSlots, lessThanOrEqualTo(40), reason: 'keep the test small');
      final booked = <ParkingRequest>[];
      try {
        for (var i = 0; i < availability.availableSlots; i++) {
          booked.add(await book(_plate('GJ')));
        }
        await expectLater(book(_plate('GJ')), throwsA(_code('PARKING_UNAVAILABLE')));
        final full = await resident.parking.checkAvailability(
          usage: ParkingUsage.visitor,
          vehicleType: VehicleType.car,
          from: from,
          until: until,
        );
        expect(full.hasCapacity, isFalse);
      } finally {
        // Release the slots again.
        for (final request in booked) {
          await resident.parking.cancelRequest(request.id);
        }
      }
    }, skip: skip);
  });

  group('guard through the app data layer', () {
    test('profile has VEHICLE_ENTRY; dashboard, search and slot map parse', () async {
      final me = await guard.auth.fetchCurrentUser();
      expect(me.guard!.can(GuardPermission.vehicleEntry), isTrue);
      expect(me.guard!.isOnDuty, isTrue);

      final dashboard = await guard.parking.getGuardDashboard();
      expect(dashboard.areas, isNotEmpty);
      final found = await guard.parking.searchVehicles(query: residentPlate);
      expect(found.map((r) => r.vehicleNumber), contains(residentPlate));
      expect(found.first.ownerLabel, isNotNull);
      final visitorArea = dashboard.areas.firstWhere((a) => a.code == 'LV-VIS');
      final slots = await guard.parking.getSlots(areaId: visitorArea.id);
      expect(slots, hasLength(visitorArea.totalSlots));

      final byFlat = await guard.parking.searchVehicles(query: flat.label, by: VehicleSearchField.flat);
      expect(byFlat.map((r) => r.vehicleNumber), contains(residentPlate));
      final allocation = (await resident.parking.getMyAllocations()).firstWhere((a) => a.vehicle?.id == vehicle.id);
      // Slot search shows the vehicle currently allotted to (or parked in) the slot.
      final startsIn = allocation.validFrom?.difference(DateTime.now());
      if (startsIn != null && startsIn > Duration.zero) await Future<void>.delayed(startsIn + const Duration(seconds: 1));
      final bySlot = await guard.parking.searchVehicles(query: allocation.slot.number, by: VehicleSearchField.slot);
      expect(bySlot.map((r) => r.vehicleNumber), contains(residentPlate));
    }, skip: skip);

    test('resident vehicle: verify, enter once (idempotent), exit once', () async {
      final check = await guard.parking.verifyVehicle(VehicleNumber.display(residentPlate));
      expect(check.decision, VerificationDecision.allowed);
      expect(check.category, VehicleCategory.resident);
      final request = VehicleEntryRequest(
        verificationId: check.verificationId,
        vehicleNumber: check.vehicleNumber,
        entryType: VehicleCategory.resident,
        slotId: check.slot?.id,
      );
      final key = newIdempotencyKey();
      final session = await guard.parking.recordEntry(request, idempotencyKey: key);
      expect(session.status, ParkingSessionStatus.active);
      final replay = await guard.parking.recordEntry(request, idempotencyKey: key);
      expect(replay.id, session.id, reason: 'the same Idempotency-Key replays the first entry');
      await expectLater(
        guard.parking.recordEntry(request, idempotencyKey: newIdempotencyKey()),
        throwsA(_code('VERIFICATION_EXPIRED')),
      );
      final again = await guard.parking.verifyVehicle(residentPlate);
      expect(again.decision, VerificationDecision.alreadyInside);
      expect(again.activeSession?.id, session.id);

      final closed = await guard.parking.closeSession(session.id, idempotencyKey: newIdempotencyKey());
      expect(closed.status, ParkingSessionStatus.completed);
      expect(closed.exitAt, isNotNull);
      await expectLater(
        guard.parking.closeSession(session.id, idempotencyKey: newIdempotencyKey()),
        throwsA(_code('SESSION_ALREADY_CLOSED')),
      );
      final history = await resident.parking.getSessions(const ParkingSessionQuery(size: 50));
      expect(history.items.map((s) => s.id), contains(session.id));
    }, skip: skip);

    test('booked visitor vehicle enters with its slot and leaves', () async {
      final check = await guard.parking.verifyVehicle(visitorPlate);
      expect(check.decision, VerificationDecision.allowed);
      expect(check.category, VehicleCategory.visitor);
      expect(check.slot?.id, visitorBooking.assignedSlot!.id);
      final session = await guard.parking.recordEntry(
        VehicleEntryRequest(
          verificationId: check.verificationId,
          vehicleNumber: check.vehicleNumber,
          entryType: VehicleCategory.visitor,
          parkingRequestId: check.parkingRequestId,
          slotId: check.slot!.id,
        ),
        idempotencyKey: newIdempotencyKey(),
      );
      expect(session.category, VehicleCategory.visitor);
      expect(session.validUntil, isNotNull);
      final seenByResident = await resident.parking.getSession(session.id);
      expect(seenByResident.flat?.id, flat.id);
      final closed = await guard.parking.closeSession(session.id, idempotencyKey: newIdempotencyKey());
      expect(closed.status, ParkingSessionStatus.completed);
    }, skip: skip);

    test('unknown vehicle: paid parking, payment before exit, receipt', () async {
      final plate = _plate('DL');
      final check = await guard.parking.verifyVehicle(plate);
      expect(check.decision, VerificationDecision.notRegistered);
      expect(check.paidParkingOffered, isTrue);
      final rate = check.rates.firstWhere((r) => r.code == 'LV-PUB-CAR-HR');
      final session = await guard.parking.recordEntry(
        VehicleEntryRequest(
          verificationId: check.verificationId,
          vehicleNumber: check.vehicleNumber,
          entryType: VehicleCategory.paid,
          rateId: rate.id,
        ),
        idempotencyKey: newIdempotencyKey(),
      );
      expect(session.category, VehicleCategory.paid);

      // Charges are counted in whole minutes, so a stay under one minute is
      // free. Stay past the first minute so the hourly rate applies.
      await Future<void>.delayed(const Duration(seconds: 65));
      await expectLater(
        guard.parking.closeSession(session.id, idempotencyKey: newIdempotencyKey()),
        throwsA(_code('PAYMENT_PENDING')),
      );
      final blocked = await guard.parking.getSession(session.id);
      expect(blocked.exitAllowed, isFalse);
      expect(blocked.charges.estimated?.isPositive, isTrue);

      final quote = await guard.parking.createQuote(QuoteRequest.forSession(session.id));
      expect(quote.total.isPositive, isTrue);
      final key = newIdempotencyKey();
      final payment = await guard.parking.recordGatePayment(
        session.id,
        GatePaymentRequest(quoteId: quote.id, method: PaymentMethod.cash),
        idempotencyKey: key,
      );
      expect(payment.status, ParkingPaymentStatus.paid);
      expect(payment.amount, quote.total);
      expect(payment.receipt?.receiptNumber, isNotEmpty);
      final replay = await guard.parking.recordGatePayment(
        session.id,
        GatePaymentRequest(quoteId: quote.id, method: PaymentMethod.cash),
        idempotencyKey: key,
      );
      expect(replay.id, payment.id, reason: 'a retried payment is not charged twice');

      final closed = await guard.parking.closeSession(session.id, idempotencyKey: newIdempotencyKey());
      expect(closed.status, ParkingSessionStatus.completed);
      final receipt = await guard.parking.getPayment(payment.id);
      expect(receipt.receipt?.total, quote.total);
    }, skip: skip, timeout: const Timeout(Duration(minutes: 3)));  // waits 65 s on purpose

    test('resident sees parking notifications, payments and can save preferences', () async {
      final notifications = NotificationRemoteDataSource(resident.api);
      final page = Paginated.fromSpringPage(
        await notifications.getNotifications(page: 0, size: 50),
        NotificationDto.fromJson,
      );
      expect(page.items.where((n) => n.type == NotificationType.parkingUpdate), isNotEmpty,
          reason: 'vehicle approval and visitor vehicle arrival notify the flat');
      final preferences = NotificationDto.preferencesFromJson(await notifications.getPreferences());
      expect(preferences.enabled[NotificationType.parkingUpdate], isNotNull);
      // The settings screen sends every type, including PARKING_UPDATE.
      await notifications.updatePreferences(NotificationDto.preferencesToJson(preferences));

      final payments = await resident.parking.getPayments();
      expect(payments.items, isA<List<ParkingPayment>>());
    }, skip: skip);

    test('an off-duty guard cannot verify vehicles', () async {
      await guard.api.postJson('/api/v1/guards/me/duty', body: {'onDuty': false});
      try {
        await expectLater(guard.parking.verifyVehicle(residentPlate), throwsA(_code('GUARD_OFF_DUTY')));
      } finally {
        await guard.api.postJson('/api/v1/guards/me/duty', body: {'onDuty': true});
      }
    }, skip: skip);

    test('changing an approved number needs approval again; the gate denies it meanwhile', () async {
      final newPlate = _plate('MH');
      final updated = await resident.vehicles.update(vehicle.id, VehicleUpdate(registrationNumber: newPlate));
      expect(updated.status, VehicleRegistrationStatus.pending);
      final check = await guard.parking.verifyVehicle(newPlate);
      expect(check.decision, VerificationDecision.denied);
      expect(check.reasons, isNotEmpty);
    }, skip: skip);

    test('a guard without VEHICLE_ENTRY is refused by the server', () async {
      final limited = await _signIn(_limitedGuardMobile);
      final me = await limited.auth.fetchCurrentUser();
      expect(me.guard!.can(GuardPermission.vehicleEntry), isFalse);
      await expectLater(limited.parking.verifyVehicle(residentPlate), throwsA(isA<ForbiddenException>()));
    }, skip: skip);
  });
}

/// Id and label of the resident's flat used across the tests.
class FlatRefHolder {
  FlatRefHolder(this.id, this.label);

  final String id;
  final String label;
}
