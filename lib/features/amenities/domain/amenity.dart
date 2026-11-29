import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../parking/domain/parking_common.dart';

/// A bookable society facility: clubhouse, pool, court, guest room.
@immutable
class Amenity {
  const Amenity({
    required this.id,
    required this.name,
    required this.slotMinutes,
    required this.maxGuests,
    required this.maxAdvanceDays,
    required this.fee,
    this.description = '',
    this.location,
    this.requiresApproval = false,
    this.cancelCutoff = const Duration(hours: 2),
    this.rules = const [],
    this.isActive = true,
  });

  final String id;
  final String name;
  final String description;
  final String? location;

  /// Length of one bookable slot.
  final int slotMinutes;

  /// Most people (including the resident) one booking may bring.
  final int maxGuests;

  /// How far ahead a slot can be booked, in days (0 = today only).
  final int maxAdvanceDays;

  /// Charge per slot set by the society; zero for free amenities.
  final Money fee;

  /// When true the society office approves each booking; until then it is
  /// `pending`.
  final bool requiresApproval;

  /// A booking can be cancelled up to this long before it starts.
  final Duration cancelCutoff;
  final List<String> rules;

  /// Closed for maintenance when false: shown, but cannot be booked.
  final bool isActive;

  bool get isFree => fee.isZero;

  /// The days a resident may pick, starting today.
  List<DateTime> bookableDays(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return [for (var i = 0; i <= maxAdvanceDays; i++) DateTime(today.year, today.month, today.day + i)];
  }
}

/// One slot of an amenity on a given day, as the server sees it.
@immutable
class AmenitySlot {
  const AmenitySlot({required this.startsAt, required this.endsAt, required this.available, this.bookedByMe = false});

  final DateTime startsAt;
  final DateTime endsAt;

  /// Free to book (not taken, not blocked by the society, not in the past).
  final bool available;

  /// The caller's flat already holds this slot.
  final bool bookedByMe;

  bool isBookableAt(DateTime now) => available && !bookedByMe && startsAt.isAfter(now);
}

enum AmenityBookingStatus {
  /// Waiting for the society office (amenities that need approval).
  pending,
  confirmed,
  rejected,
  cancelled,
  completed;

  bool get isActive => this == pending || this == confirmed;
}

@immutable
class AmenityBooking {
  const AmenityBooking({
    required this.id,
    required this.amenityId,
    required this.amenityName,
    required this.flat,
    required this.startsAt,
    required this.endsAt,
    required this.guests,
    required this.status,
    required this.fee,
    required this.createdAt,
    this.cancelCutoff = const Duration(hours: 2),
    this.note,
    this.rejectionReason,
    this.bookedByName,
  });

  final String id;
  final String amenityId;
  final String amenityName;
  final FlatRef flat;
  final DateTime startsAt;
  final DateTime endsAt;
  final int guests;
  final AmenityBookingStatus status;
  final Money fee;
  final DateTime createdAt;

  /// Copied from the amenity when booked, so later changes do not move it.
  final Duration cancelCutoff;
  final String? note;
  final String? rejectionReason;
  final String? bookedByName;

  /// Upcoming and still pending or confirmed.
  bool isUpcomingAt(DateTime now) => status.isActive && endsAt.isAfter(now);

  /// The resident may cancel until [cancelCutoff] before the start.
  bool canCancelAt(DateTime now) => status.isActive && now.isBefore(startsAt.subtract(cancelCutoff));
}

@immutable
class NewAmenityBooking {
  const NewAmenityBooking({
    required this.amenityId,
    required this.flatId,
    required this.startsAt,
    required this.endsAt,
    required this.guests,
    this.note,
  });

  final String amenityId;
  final String flatId;
  final DateTime startsAt;
  final DateTime endsAt;
  final int guests;
  final String? note;
}

/// `upcoming`: pending or confirmed, not yet over. `past`: everything else.
enum AmenityBookingScope { upcoming, past }

/// Longest note a resident can add to a booking.
const amenityNoteMaxLength = 200;

/// Checks a booking request against the amenity's rules before it is sent.
/// The backend enforces the same rules; this only gives instant feedback.
/// Returns field → message, empty when valid.
Map<String, String> validateAmenityBooking(Amenity amenity, NewAmenityBooking booking, {required DateTime now}) {
  final today = DateTime(now.year, now.month, now.day);
  final lastDay = DateTime(today.year, today.month, today.day + amenity.maxAdvanceDays + 1);
  return {
    if (!amenity.isActive) 'amenityId': '${amenity.name} is closed for bookings right now.',
    if (!booking.startsAt.isAfter(now)) 'startsAt': 'Pick a slot that has not started yet.'
    else if (!booking.startsAt.isBefore(lastDay))
      'startsAt': amenity.maxAdvanceDays == 0
          ? '${amenity.name} can only be booked for today.'
          : '${amenity.name} can be booked up to ${amenity.maxAdvanceDays} days ahead.',
    if (booking.guests < 1 || booking.guests > amenity.maxGuests)
      'guests': 'Choose 1 to ${amenity.maxGuests} people.',
    if ((booking.note?.trim().length ?? 0) > amenityNoteMaxLength)
      'note': 'Keep the note under $amenityNoteMaxLength characters.',
  };
}

abstract interface class AmenityRepository {
  Future<List<Amenity>> getAmenities();
  Future<Amenity> getAmenity(String id);

  /// Slots of [amenityId] on the calendar day of [day].
  Future<List<AmenitySlot>> getSlots(String amenityId, DateTime day);

  Future<Paginated<AmenityBooking>> getBookings({required AmenityBookingScope scope, int page = 0, int size = 20});
  Future<AmenityBooking> getBooking(String id);
  Future<AmenityBooking> book(NewAmenityBooking booking);
  Future<AmenityBooking> cancel(String id);
}
