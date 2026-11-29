import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/amenities/data/amenity_repository_impl.dart';
import 'package:society_app/features/amenities/domain/amenity.dart';
import 'package:society_app/features/billing/data/bill_repository_impl.dart';
import 'package:society_app/features/billing/domain/maintenance_bill.dart';
import 'package:society_app/features/billing/presentation/bill_ui.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';
import 'package:society_app/mock/mock_amenities.dart';
import 'package:society_app/mock/mock_backend.dart';
import 'package:society_app/mock/mock_billing.dart';
import 'package:society_app/shared/models/society_refs.dart';

const _flat = FlatRef(id: 'flat_A_1204', tower: 'A', number: '1204');

const _court = Amenity(
  id: 'am_court',
  name: 'Badminton court',
  slotMinutes: 60,
  maxGuests: 4,
  maxAdvanceDays: 3,
  fee: Money.zero(),
);

NewAmenityBooking _request(DateTime start, {int guests = 2}) => NewAmenityBooking(
      amenityId: _court.id,
      flatId: _flat.id,
      startsAt: start,
      endsAt: start.add(const Duration(hours: 1)),
      guests: guests,
    );

MaintenanceBill _bill({required DateTime due, Money total = const Money(450000), Money paid = const Money.zero(), BillStatus status = BillStatus.unpaid}) =>
    MaintenanceBill(
      id: 'b1',
      billNumber: 'GR/1',
      flat: _flat,
      period: DateTime(due.year, due.month),
      issuedAt: DateTime(due.year, due.month),
      dueDate: due,
      lines: const [],
      total: total,
      paid: paid,
      status: status,
    );

void main() {
  final now = DateTime(2026, 12, 10, 10);

  group('amenity booking rules', () {
    test('slots must be in the future and inside the advance window', () {
      expect(validateAmenityBooking(_court, _request(DateTime(2026, 12, 10, 11)), now: now), isEmpty);
      expect(validateAmenityBooking(_court, _request(DateTime(2026, 12, 13, 21)), now: now), isEmpty, reason: 'last allowed day');
      expect(validateAmenityBooking(_court, _request(DateTime(2026, 12, 10, 9)), now: now), contains('startsAt'));
      expect(validateAmenityBooking(_court, _request(DateTime(2026, 12, 14, 6)), now: now)['startsAt'],
          'Badminton court can be booked up to 3 days ahead.');
    });

    test('head count and closed amenities', () {
      expect(validateAmenityBooking(_court, _request(DateTime(2026, 12, 11, 7), guests: 5), now: now), contains('guests'));
      expect(validateAmenityBooking(_court, _request(DateTime(2026, 12, 11, 7), guests: 0), now: now), contains('guests'));
      const closed = Amenity(id: 'g', name: 'Gym', slotMinutes: 60, maxGuests: 1, maxAdvanceDays: 1, fee: Money.zero(), isActive: false);
      expect(validateAmenityBooking(closed, _request(DateTime(2026, 12, 11, 7), guests: 1), now: now), contains('amenityId'));
    });

    test('a booking can be cancelled only before its cut-off', () {
      final booking = AmenityBooking(
        id: 'ab',
        amenityId: _court.id,
        amenityName: _court.name,
        flat: _flat,
        startsAt: DateTime(2026, 12, 10, 13),
        endsAt: DateTime(2026, 12, 10, 14),
        guests: 2,
        status: AmenityBookingStatus.confirmed,
        fee: const Money.zero(),
        createdAt: now,
      );
      expect(booking.canCancelAt(DateTime(2026, 12, 10, 10, 59)), isTrue);
      expect(booking.canCancelAt(DateTime(2026, 12, 10, 11, 1)), isFalse, reason: '2 h cut-off');
      expect(booking.isUpcomingAt(DateTime(2026, 12, 10, 13, 30)), isTrue);
      expect(booking.isUpcomingAt(DateTime(2026, 12, 10, 14, 1)), isFalse);
    });

    test('the mock server refuses taken slots, a third booking and late cancels', () {
      final backend = MockBackend(latency: Duration.zero, clock: () => now);
      addTearDown(backend.dispose);
      final aarav = backend.accountById('usr_res_aarav')!.user;
      final tomorrow = DateTime(2026, 12, 11);

      final slots = backend.amenitySlotsFor(aarav, 'am_badminton', tomorrow);
      expect(slots.first.startsAt, DateTime(2026, 12, 11, 6));
      expect(slots.first.available, isFalse, reason: 'taken by a neighbour in the seed');
      expect(slots.firstWhere((s) => s.startsAt.hour == 7).bookedByMe, isTrue);

      NewAmenityBooking at(int hour) => NewAmenityBooking(
            amenityId: 'am_badminton',
            flatId: 'flat_A_1204',
            startsAt: DateTime(2026, 12, 11, hour),
            endsAt: DateTime(2026, 12, 11, hour + 1),
            guests: 2,
          );
      expect(() => backend.bookAmenity(aarav, at(6)), throwsA(isA<ConflictException>()));
      final booked = backend.bookAmenity(aarav, at(8));
      expect(booked.status, AmenityBookingStatus.confirmed);
      expect(() => backend.bookAmenity(aarav, at(9)), throwsA(isA<ConflictException>()), reason: 'two upcoming per amenity');

      final hall = backend.bookAmenity(aarav, NewAmenityBooking(
        amenityId: 'am_clubhouse',
        flatId: 'flat_A_1204',
        startsAt: DateTime(2026, 12, 11, 9),
        endsAt: DateTime(2026, 12, 11, 12),
        guests: 30,
      ));
      expect(hall.status, AmenityBookingStatus.pending, reason: 'the hall needs approval');
      expect(() => backend.cancelAmenityBooking(aarav, hall.id), throwsA(isA<ConflictException>()), reason: '24 h cut-off');
      expect(backend.cancelAmenityBooking(aarav, booked.id).status, AmenityBookingStatus.cancelled);
    });

    test('DTO reads the documented JSON', () {
      final amenity = AmenityDto.amenityFromJson({
        'id': 'am_1',
        'name': 'Clubhouse hall',
        'slotMinutes': 180,
        'maxGuests': 40,
        'maxAdvanceDays': 30,
        'fee': {'amount': '1500.00', 'currency': 'INR'},
        'requiresApproval': true,
        'cancelCutoffMinutes': 1440,
        'rules': ['No loud music after 10 PM'],
      });
      expect(amenity.fee.minorUnits, 150000);
      expect(amenity.cancelCutoff, const Duration(hours: 24));
      expect(amenity.isActive, isTrue);

      final booking = AmenityDto.bookingFromJson({
        'id': 'ab_1',
        'amenity': {'id': 'am_1', 'name': 'Clubhouse hall'},
        'flat': {'id': 'f1', 'tower': 'A', 'number': '1204'},
        'startsAt': '2026-12-11T12:30:00Z',
        'endsAt': '2026-12-11T15:30:00Z',
        'guests': 25,
        'status': 'PENDING',
        'fee': {'amount': '1500.00', 'currency': 'INR'},
        'createdAt': '2026-12-10T05:00:00Z',
      });
      expect(booking.status, AmenityBookingStatus.pending);
      expect(booking.amenityName, 'Clubhouse hall');
      expect(AmenityDto.toJson(_request(DateTime.utc(2026, 12, 11, 7)))['startsAt'], '2026-12-11T07:00:00.000Z');
    });
  });

  group('maintenance bills', () {
    test('balance, overdue and due labels', () {
      final bill = _bill(due: DateTime(2026, 12, 15), paid: const Money(150000), status: BillStatus.partiallyPaid);
      expect(bill.balance.minorUnits, 300000);
      expect(bill.isOverdueAt(DateTime(2026, 12, 15, 23, 59)), isFalse, reason: 'the whole due day counts');
      expect(bill.isOverdueAt(DateTime(2026, 12, 16)), isTrue);
      expect(bill.dueLabelAt(now), 'Due in 5 days · 15 Dec');
      expect(bill.statusAt(now).$1, 'Part paid');
      expect(bill.statusAt(DateTime(2026, 12, 18)).$1, 'Overdue');
      expect(bill.dueLabelAt(DateTime(2026, 12, 18)), '3 days overdue');

      final paid = _bill(due: DateTime(2026, 12, 15), paid: const Money(450000), status: BillStatus.paid);
      expect(paid.isSettled, isTrue);
      expect(paid.isOverdueAt(DateTime(2027)), isFalse);
      expect(paid.statusAt(now).$1, 'Paid');
    });

    test('mock summary adds up what the flat still owes', () {
      final backend = MockBackend(latency: Duration.zero, clock: () => DateTime(2026, 12, 20, 10));
      addTearDown(backend.dispose);
      final aarav = backend.accountById('usr_res_aarav')!.user;
      final summary = backend.billSummaryFor(aarav);
      expect(summary.outstanding.minorUnits, 455000);
      expect(summary.overdueCount, 1, reason: "December's bill was due on the 15th");
      expect(backend.billsFor(aarav, BillScope.paid), hasLength(3));
      expect(backend.billsFor(aarav, BillScope.paid).first.period, DateTime(2026, 11), reason: 'newest first');
      final guard = backend.accountById('usr_grd_ramesh')!.user;
      expect(() => backend.billFor(guard, 'bill_2026-12'), throwsA(isA<ForbiddenException>()));
    });

    test('DTO reads the documented JSON', () {
      final bill = BillDto.fromJson({
        'id': 'bill_1',
        'billNumber': 'GR/2026-11/A-1204',
        'flat': {'id': 'f1', 'tower': 'A', 'number': '1204'},
        'period': '2026-11-01',
        'issuedAt': '2026-11-01T03:30:00Z',
        'dueDate': '2026-11-15',
        'lines': [
          {'label': 'Maintenance', 'amount': {'amount': '3750.00', 'currency': 'INR'}},
        ],
        'total': {'amount': '4250.00', 'currency': 'INR'},
        'paid': {'amount': '0.00', 'currency': 'INR'},
        'status': 'PARTIALLY_PAID',
        'payments': [
          {'id': 'p1', 'amount': {'amount': '1000.00'}, 'paidAt': '2026-11-10T05:00:00Z', 'method': 'BANK_TRANSFER'},
        ],
      });
      expect(bill.status, BillStatus.partiallyPaid);
      expect(bill.lines.single.amount.minorUnits, 375000);
      expect(bill.payments.single.method, BillPaymentMethod.bankTransfer);
      final summary = BillDto.summaryFromJson({'outstanding': {'amount': '4250.00'}, 'overdueCount': 1});
      expect(summary.outstanding.minorUnits, 425000);
      expect(summary.nextDueDate, isNull);
    });
  });
}
