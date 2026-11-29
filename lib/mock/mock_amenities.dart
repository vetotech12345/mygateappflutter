// DEVELOPMENT ONLY. Amenities and bookings of the mock backend. Slots of
// residents without demo accounts are kept as "taken" keys so the calendar
// looks lived-in.

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../features/amenities/domain/amenity.dart';
import '../features/auth/domain/app_user.dart';
import '../features/parking/domain/parking_common.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

/// Opening hours (start hour, end hour) per amenity.
const _hours = <String, (int, int)>{
  'am_clubhouse': (9, 21),
  'am_pool': (6, 20),
  'am_badminton': (6, 22),
  'am_gym': (5, 23),
};

/// Most upcoming bookings one flat may hold for the same amenity.
const maxUpcomingBookingsPerAmenity = 2;

void seedAmenities(MockBackend b) {
  b.amenities.addAll(const [
    Amenity(
      id: 'am_clubhouse',
      name: 'Clubhouse hall',
      description: 'Air-conditioned hall for parties and meetings, with a pantry.',
      location: 'Tower C, ground floor',
      slotMinutes: 180,
      maxGuests: 60,
      maxAdvanceDays: 30,
      fee: Money(150000),
      requiresApproval: true,
      cancelCutoff: Duration(hours: 24),
      rules: ['No loud music after 10 PM', 'Leave the hall as you found it', 'Outside caterers must register at the gate'],
    ),
    Amenity(
      id: 'am_pool',
      name: 'Swimming pool',
      description: 'Lane booking for up to 4 people. Lifeguard on duty.',
      location: 'Podium level',
      slotMinutes: 60,
      maxGuests: 4,
      maxAdvanceDays: 2,
      fee: Money.zero(),
      cancelCutoff: Duration(hours: 1),
      rules: ['Swimming costume and cap required', 'Children under 12 with an adult'],
    ),
    Amenity(
      id: 'am_badminton',
      name: 'Badminton court',
      description: 'Indoor wooden court. Bring your own racquets.',
      location: 'Sports block',
      slotMinutes: 60,
      maxGuests: 4,
      maxAdvanceDays: 3,
      fee: Money.zero(),
      rules: ['Non-marking shoes only'],
    ),
    Amenity(
      id: 'am_gym',
      name: 'Gym',
      description: 'Closed for new equipment installation until next week.',
      location: 'Sports block, first floor',
      slotMinutes: 60,
      maxGuests: 1,
      maxAdvanceDays: 1,
      fee: Money.zero(),
      isActive: false,
    ),
  ]);

  final now = b.now;
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  b.takenAmenitySlots.addAll({
    _slotKey('am_clubhouse', DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 18)),
    _slotKey('am_badminton', DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 6)),
    _slotKey('am_badminton', DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 19)),
    _slotKey('am_pool', DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 7)),
  });

  final flat = b.flats.firstWhere((f) => f.id == 'flat_A_1204', orElse: () => b.flats.first);
  b.amenityBookings.addAll([
    AmenityBooking(
      id: 'ab_1',
      amenityId: 'am_badminton',
      amenityName: 'Badminton court',
      flat: flat,
      startsAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 7),
      endsAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 8),
      guests: 2,
      status: AmenityBookingStatus.confirmed,
      fee: const Money.zero(),
      createdAt: now.subtract(const Duration(hours: 5)),
      bookedByName: 'Aarav Mehta',
    ),
    AmenityBooking(
      id: 'ab_2',
      amenityId: 'am_pool',
      amenityName: 'Swimming pool',
      flat: flat,
      startsAt: DateTime(today.year, today.month, today.day - 3, 7),
      endsAt: DateTime(today.year, today.month, today.day - 3, 8),
      guests: 3,
      status: AmenityBookingStatus.confirmed,
      fee: const Money.zero(),
      cancelCutoff: const Duration(hours: 1),
      createdAt: now.subtract(const Duration(days: 4)),
      bookedByName: 'Priya Mehta',
    ),
  ]);
}

String _slotKey(String amenityId, DateTime start) => '$amenityId|${start.toIso8601String()}';

extension MockAmenities on MockBackend {
  Amenity amenityById(String id) => amenities.firstWhere(
        (a) => a.id == id,
        orElse: () => throw const NotFoundException('This amenity is no longer listed.'),
      );

  /// Past confirmed bookings read as completed, as the server reports them.
  AmenityBooking _view(AmenityBooking booking) {
    if (booking.status != AmenityBookingStatus.confirmed || booking.endsAt.isAfter(now)) return booking;
    return _withStatus(booking, AmenityBookingStatus.completed);
  }

  bool _ownsFlat(AppUser user, FlatRef flat) => user.resident?.flats.any((f) => f.id == flat.id) ?? false;

  List<AmenitySlot> amenitySlotsFor(AppUser user, String amenityId, DateTime day) {
    final amenity = amenityById(amenityId);
    final (open, close) = _hours[amenityId] ?? (8, 20);
    final date = DateTime(day.year, day.month, day.day);
    final today = DateTime(now.year, now.month, now.day);
    final bookable = amenity.isActive && !date.isBefore(today) && date.difference(today).inDays <= amenity.maxAdvanceDays;
    final slots = <AmenitySlot>[];
    for (var start = DateTime(date.year, date.month, date.day, open);
        !start.add(Duration(minutes: amenity.slotMinutes)).isAfter(DateTime(date.year, date.month, date.day, close));
        start = start.add(Duration(minutes: amenity.slotMinutes))) {
      final end = start.add(Duration(minutes: amenity.slotMinutes));
      final mine = amenityBookings.any(
        (b) => b.amenityId == amenityId && b.status.isActive && b.startsAt == start && _ownsFlat(user, b.flat),
      );
      final takenByOthers = takenAmenitySlots.contains(_slotKey(amenityId, start)) ||
          amenityBookings.any((b) => b.amenityId == amenityId && b.status.isActive && b.startsAt == start && !_ownsFlat(user, b.flat));
      slots.add(AmenitySlot(
        startsAt: start,
        endsAt: end,
        available: bookable && !takenByOthers && !mine && start.isAfter(now),
        bookedByMe: mine,
      ));
    }
    return slots;
  }

  List<AmenityBooking> amenityBookingsFor(AppUser user, AmenityBookingScope scope) {
    final now = this.now;
    final mine = amenityBookings.where((b) => _ownsFlat(user, b.flat)).map(_view).toList();
    final upcoming = scope == AmenityBookingScope.upcoming;
    final list = mine.where((b) => b.isUpcomingAt(now) == upcoming).toList();
    return upcoming
        ? (list..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
        : (list..sort((a, b) => b.startsAt.compareTo(a.startsAt)));
  }

  AmenityBooking amenityBookingFor(AppUser user, String id) {
    final booking = amenityBookings.firstWhere(
      (b) => b.id == id,
      orElse: () => throw const NotFoundException('This booking no longer exists.'),
    );
    if (!_ownsFlat(user, booking.flat)) throw const ForbiddenException('This booking belongs to another flat.');
    return _view(booking);
  }

  AmenityBooking bookAmenity(AppUser user, NewAmenityBooking request) {
    final amenity = amenityById(request.amenityId);
    final errors = validateAmenityBooking(amenity, request, now: now);
    if (errors.isNotEmpty) throw ValidationException(errors.values.first, errors);
    final flat = user.resident?.flats.where((f) => f.id == request.flatId).firstOrNull;
    if (flat == null) throw const ForbiddenException('You can only book for your own flat.');

    final slot = amenitySlotsFor(user, amenity.id, request.startsAt)
        .where((s) => s.startsAt == request.startsAt && s.endsAt == request.endsAt)
        .firstOrNull;
    if (slot == null) throw const ValidationException('Pick one of the listed slots.');
    if (slot.bookedByMe) throw const ConflictException('Your flat already has this slot.');
    if (!slot.available) throw const ConflictException('Someone just booked this slot. Pick another one.');

    final upcoming = amenityBookings
        .where((b) => b.amenityId == amenity.id && b.flat.id == flat.id && b.isUpcomingAt(now))
        .length;
    if (upcoming >= maxUpcomingBookingsPerAmenity) {
      throw ConflictException(
        'Your flat already has $maxUpcomingBookingsPerAmenity upcoming ${amenity.name} bookings. Cancel one to book again.',
      );
    }

    final booking = AmenityBooking(
      id: nextId('ab'),
      amenityId: amenity.id,
      amenityName: amenity.name,
      flat: flat,
      startsAt: request.startsAt,
      endsAt: request.endsAt,
      guests: request.guests,
      status: amenity.requiresApproval ? AmenityBookingStatus.pending : AmenityBookingStatus.confirmed,
      fee: amenity.fee,
      cancelCutoff: amenity.cancelCutoff,
      note: (request.note?.trim().isEmpty ?? true) ? null : request.note!.trim(),
      createdAt: now,
      bookedByName: user.displayName,
    );
    amenityBookings.add(booking);
    return booking;
  }

  AmenityBooking cancelAmenityBooking(AppUser user, String id) {
    final booking = amenityBookingFor(user, id);
    if (!booking.status.isActive) throw const ConflictException('This booking is no longer active.');
    if (!booking.canCancelAt(now)) {
      throw ConflictException(
        'Bookings can be cancelled until ${Formatters.duration(booking.cancelCutoff)} before the start. Contact the society office.',
      );
    }
    final cancelled = _withStatus(booking, AmenityBookingStatus.cancelled);
    amenityBookings[amenityBookings.indexWhere((b) => b.id == id)] = cancelled;
    return cancelled;
  }

  static AmenityBooking _withStatus(AmenityBooking b, AmenityBookingStatus status) => AmenityBooking(
        id: b.id,
        amenityId: b.amenityId,
        amenityName: b.amenityName,
        flat: b.flat,
        startsAt: b.startsAt,
        endsAt: b.endsAt,
        guests: b.guests,
        status: status,
        fee: b.fee,
        cancelCutoff: b.cancelCutoff,
        note: b.note,
        rejectionReason: b.rejectionReason,
        bookedByName: b.bookedByName,
        createdAt: b.createdAt,
      );
}
