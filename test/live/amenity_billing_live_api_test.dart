// End-to-end contract test for amenity booking and maintenance bills against
// a running backend (migration V11 or later). Skipped by default.
//
// It drives the app's real repositories and DTOs as two residents, so a path,
// field or enum mismatch fails here instead of on a phone. Society office work
// the app has no screens for (creating amenities, approving bookings, issuing
// bills, recording payments) uses raw API calls as the demo society admin.
//
// Needs the backend running with the dev profile (demo accounts, OTP 123456),
// and this computer in the society's time zone (Asia/Kolkata), because the app
// asks for slots by local calendar day:
//   flutter test test/live/amenity_billing_live_api_test.dart --dart-define=LIVE_API_BASE_URL=http://localhost:8080
//
// It creates two amenities per run (closed again at the end), bookings (all
// cancelled) and one bill in a random past month (waived at the end).

import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_client.dart';
import 'package:society_app/core/network/auth_interceptor.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/features/amenities/data/amenity_repository_impl.dart';
import 'package:society_app/features/amenities/domain/amenity.dart';
import 'package:society_app/features/auth/data/auth_remote_data_source.dart';
import 'package:society_app/features/auth/data/auth_repository_impl.dart';
import 'package:society_app/features/billing/data/bill_repository_impl.dart';
import 'package:society_app/features/billing/domain/maintenance_bill.dart';
import 'package:society_app/features/notifications/data/notification_dto.dart';
import 'package:society_app/features/notifications/data/notification_remote_data_source.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/shared/models/paginated.dart';

import 'live_support.dart';

const _adminMobile = '9876500100'; // Society office of the demo society
const _neighbourMobile = '9876500004'; // Neha Sharma, B-703

extension on LiveSession {
  AmenityRepositoryImpl get amenities => AmenityRepositoryImpl(api);
  BillRepositoryImpl get bills => BillRepositoryImpl(api);

  Future<List<AppNotification>> notifications() async => Paginated.fromSpringPage(
        await NotificationRemoteDataSource(api).getNotifications(page: 0, size: 50),
        NotificationDto.fromJson,
      ).items;
}

/// The society admin has no app account type, so only the API client is kept.
Future<ApiClient> _signInAdmin() async {
  final storage = InMemoryTokenStorage();
  BaseOptions options() => BaseOptions(
        baseUrl: liveBaseUrl,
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
  await auth.verifyOtp(challenge: await auth.requestOtp(_adminMobile), otp: liveOtp);
  return api;
}

Matcher _code(String code) => isA<AppException>().having((e) => e.code, 'code', code);

/// Unique suffix so re-runs against the same database never collide.
String _tag() => DateTime.now().millisecondsSinceEpoch.toString().substring(5);

DateTime _day(int daysAhead) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + daysAhead);
}

String _date(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

void main() {
  const skip = liveSkipReason;

  late ApiClient admin;
  late LiveSession resident;
  late LiveSession neighbour;
  late String flatId;
  late String neighbourFlatId;
  late Map<String, dynamic> hallBody;
  late Map<String, dynamic> courtBody;
  late String hallId;
  late String courtId;

  setUpAll(() async {
    if (skip != null) return;
    admin = await _signInAdmin();
    resident = await signInLive(liveResidentMobile);
    neighbour = await signInLive(_neighbourMobile);
    flatId = resident.user.resident!.primaryFlat.id;
    neighbourFlatId = neighbour.user.resident!.primaryFlat.id;
    final tag = _tag();
    hallBody = {
      'name': 'Live hall $tag',
      'description': 'Air-conditioned hall with a pantry.',
      'location': 'Tower C, ground floor',
      'opensAt': '09:00',
      'closesAt': '21:00',
      'slotMinutes': 180,
      'maxGuests': 60,
      'maxAdvanceDays': 30,
      'fee': '1500',
      'requiresApproval': true,
      'cancelCutoffMinutes': 1440,
      'rules': ['No loud music after 10 PM'],
    };
    courtBody = {
      'name': 'Live court $tag',
      'opensAt': '06:00',
      'closesAt': '22:00',
      'slotMinutes': 60,
      'maxGuests': 4,
      'maxAdvanceDays': 3,
      'cancelCutoffMinutes': 60,
    };
    hallId = (await admin.postJson('/api/v1/amenities', body: hallBody))['id'] as String;
    courtId = (await admin.postJson('/api/v1/amenities', body: courtBody))['id'] as String;
  });

  tearDownAll(() async {
    if (skip != null) return;
    await admin.putJson('/api/v1/amenities/$hallId', body: {...hallBody, 'active': false});
    await admin.putJson('/api/v1/amenities/$courtId', body: {...courtBody, 'active': false});
  });

  group('amenities', () {
    test('resident lists amenities and reads a day of slots', () async {
      final amenities = await resident.amenities.getAmenities();
      final hall = amenities.firstWhere((a) => a.id == hallId);
      expect(hall.name, hallBody['name']);
      expect(hall.location, 'Tower C, ground floor');
      expect(hall.slotMinutes, 180);
      expect(hall.maxGuests, 60);
      expect(hall.maxAdvanceDays, 30);
      expect(hall.fee.minorUnits, 150000);
      expect(hall.requiresApproval, isTrue);
      expect(hall.cancelCutoff, const Duration(hours: 24));
      expect(hall.rules, ['No loud music after 10 PM']);
      expect(hall.isActive, isTrue);
      expect((await resident.amenities.getAmenity(courtId)).isFree, isTrue);

      final tomorrow = _day(1);
      final slots = await resident.amenities.getSlots(courtId, tomorrow);
      expect(slots, hasLength(16), reason: '06:00 to 22:00 in 60-minute slots');
      expect(slots.first.startsAt, DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 6),
          reason: 'slots are on the society calendar day');
      expect(slots.first.endsAt.difference(slots.first.startsAt), const Duration(minutes: 60));
      expect(slots.every((s) => s.available && !s.bookedByMe), isTrue);
    }, skip: skip);

    test('resident books a free slot, the neighbour cannot take it, and the booking is cancelled', () async {
      final day = _day(1);
      final slot = (await resident.amenities.getSlots(courtId, day)).firstWhere((s) => s.isBookableAt(DateTime.now()));
      final booking = await resident.amenities.book(NewAmenityBooking(
        amenityId: courtId,
        flatId: flatId,
        startsAt: slot.startsAt,
        endsAt: slot.endsAt,
        guests: 2,
        note: 'Live test',
      ));
      expect(booking.status, AmenityBookingStatus.confirmed, reason: 'no approval needed');
      expect(booking.amenityId, courtId);
      expect(booking.amenityName, courtBody['name']);
      expect(booking.flat.id, flatId);
      expect(booking.startsAt, slot.startsAt);
      expect(booking.guests, 2);
      expect(booking.fee.isZero, isTrue);
      expect(booking.cancelCutoff, const Duration(minutes: 60));
      expect(booking.note, 'Live test');
      expect(booking.bookedByName, 'Aarav Mehta');

      final mine = (await resident.amenities.getSlots(courtId, day)).firstWhere((s) => s.startsAt == slot.startsAt);
      expect(mine.bookedByMe, isTrue);
      expect(mine.available, isFalse);
      final theirs = (await neighbour.amenities.getSlots(courtId, day)).firstWhere((s) => s.startsAt == slot.startsAt);
      expect(theirs.bookedByMe, isFalse);
      expect(theirs.available, isFalse);

      await expectLater(
        neighbour.amenities.book(NewAmenityBooking(
            amenityId: courtId, flatId: neighbourFlatId, startsAt: slot.startsAt, endsAt: slot.endsAt, guests: 1)),
        throwsA(_code('AMENITY_SLOT_TAKEN')),
      );
      await expectLater(
        neighbour.amenities.book(NewAmenityBooking(
            amenityId: courtId, flatId: neighbourFlatId, startsAt: slot.endsAt, endsAt: slot.endsAt.add(const Duration(hours: 1)), guests: 9)),
        throwsA(isA<AppException>()),
        reason: 'more people than the court allows',
      );
      await expectLater(resident.amenities.getBooking('00000000-0000-0000-0000-000000000000'), throwsA(isA<AppException>()));

      final upcoming = await resident.amenities.getBookings(scope: AmenityBookingScope.upcoming, size: 50);
      expect(upcoming.items.map((b) => b.id), contains(booking.id));
      expect((await resident.amenities.getBooking(booking.id)).status, AmenityBookingStatus.confirmed);
      await expectLater(neighbour.amenities.getBooking(booking.id), throwsA(isA<AppException>()),
          reason: 'another flat\'s booking');

      final cancelled = await resident.amenities.cancel(booking.id);
      expect(cancelled.status, AmenityBookingStatus.cancelled);
      final past = await resident.amenities.getBookings(scope: AmenityBookingScope.past, size: 50);
      expect(past.items.map((b) => b.id), contains(booking.id));
      expect(
        (await neighbour.amenities.getSlots(courtId, day)).firstWhere((s) => s.startsAt == slot.startsAt).available,
        isTrue,
        reason: 'the slot is free again',
      );
    }, skip: skip);

    test('a hall booking waits for the office, is confirmed and the flat is told', () async {
      final day = _day(5);
      final slot = (await resident.amenities.getSlots(hallId, day)).firstWhere((s) => s.available);
      final booking = await resident.amenities.book(NewAmenityBooking(
          amenityId: hallId, flatId: flatId, startsAt: slot.startsAt, endsAt: slot.endsAt, guests: 25));
      expect(booking.status, AmenityBookingStatus.pending);
      expect(booking.fee.minorUnits, 150000);
      expect(booking.canCancelAt(DateTime.now()), isTrue);

      await admin.postJson('/api/v1/amenity-bookings/${booking.id}/approve');
      expect((await resident.amenities.getBooking(booking.id)).status, AmenityBookingStatus.confirmed);
      final told = (await resident.notifications())
          .where((n) => n.type == NotificationType.amenityBooking && n.referenceId == booking.id);
      expect(told, isNotEmpty);

      expect((await resident.amenities.cancel(booking.id)).status, AmenityBookingStatus.cancelled);
    }, skip: skip);
  });

  group('maintenance bills', () {
    test('resident reads the summary, the bill, its payment and the waiver', () async {
      final before = await resident.bills.getSummary();

      // One bill per flat per month: a random past month, so re-runs do not collide.
      final random = Random();
      Map<String, dynamic>? issued;
      late DateTime period;
      for (var attempt = 0; issued == null && attempt < 10; attempt++) {
        period = DateTime(2001 + random.nextInt(24), 1 + random.nextInt(12));
        try {
          issued = await admin.postJson('/api/v1/maintenance-bills', body: {
            'flatId': flatId,
            'period': _date(period),
            'dueDate': _date(DateTime(period.year, period.month, 15)),
            'lines': [
              {'label': 'Maintenance', 'amount': '3750'},
              {'label': 'Sinking fund', 'amount': '500'},
            ],
          });
        } on AppException catch (error) {
          if (error.code != 'BILL_ALREADY_ISSUED') rethrow;
        }
      }
      final billId = issued!['id'] as String;

      final after = await resident.bills.getSummary();
      expect(after.outstanding.minorUnits - before.outstanding.minorUnits, 425000);
      expect(after.overdueCount, before.overdueCount + 1, reason: 'its due date has passed');

      final due = await resident.bills.getBills(scope: BillScope.due, size: 100);
      expect(due.items.map((b) => b.id), contains(billId));
      final bill = await resident.bills.getBill(billId);
      expect(bill.billNumber, endsWith('/${resident.user.resident!.primaryFlat.label}'));
      expect(bill.flat.id, flatId);
      expect((bill.period.year, bill.period.month, bill.period.day), (period.year, period.month, 1));
      expect(bill.dueDate.day, 15);
      expect(bill.lines.map((l) => l.label), ['Maintenance', 'Sinking fund']);
      expect(bill.lines.last.amount.minorUnits, 50000);
      expect(bill.total.minorUnits, 425000);
      expect(bill.paid.isZero, isTrue);
      expect(bill.status, BillStatus.unpaid);
      expect(bill.isOverdueAt(DateTime.now()), isTrue);
      expect(bill.payments, isEmpty);
      await expectLater(neighbour.bills.getBill(billId), throwsA(isA<AppException>()), reason: 'another flat\'s bill');

      await admin.postJson('/api/v1/maintenance-bills/$billId/payments',
          body: {'amount': '2000', 'method': 'UPI', 'reference': 'UPI 4321 8765'});
      final partial = await resident.bills.getBill(billId);
      expect(partial.status, BillStatus.partiallyPaid);
      expect(partial.paid.minorUnits, 200000);
      expect(partial.payments.single.method, BillPaymentMethod.upi);
      expect(partial.payments.single.reference, 'UPI 4321 8765');
      expect(partial.payments.single.amount.minorUnits, 200000);

      await admin.postJson('/api/v1/maintenance-bills/$billId/waive', body: {'note': 'Live test'});
      final waived = await resident.bills.getBill(billId);
      expect(waived.status, BillStatus.waived);
      expect(waived.note, 'Live test');
      final settled = await resident.bills.getBills(scope: BillScope.paid, size: 100);
      expect(settled.items.map((b) => b.id), contains(billId));

      final end = await resident.bills.getSummary();
      expect(end.outstanding.minorUnits, before.outstanding.minorUnits);
      expect(end.overdueCount, before.overdueCount);

      final told = (await resident.notifications())
          .where((n) => n.type == NotificationType.maintenanceBill && n.referenceId == billId);
      expect(told, isNotEmpty);
    }, skip: skip);
  });
}
