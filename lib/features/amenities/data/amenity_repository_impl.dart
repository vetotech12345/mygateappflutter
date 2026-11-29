import 'package:intl/intl.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../parking/data/parking_json.dart';
import '../domain/amenity.dart';

/// Wire format (see docs/AMENITY_BILLING_API.md).
///
/// Amenity:
/// ```json
/// { "id": "am_1", "name": "Clubhouse hall", "description": "...", "location": "Tower C, ground floor",
///   "slotMinutes": 120, "maxGuests": 40, "maxAdvanceDays": 30,
///   "fee": { "amount": "1500.00", "currency": "INR" }, "requiresApproval": true,
///   "cancelCutoffMinutes": 1440, "rules": ["No loud music after 10 PM"], "active": true }
/// ```
/// Slot (`GET /amenities/{id}/slots?date=2026-12-01`):
/// `[ { "startsAt": "...", "endsAt": "...", "available": true, "bookedByMe": false } ]`
///
/// Booking:
/// ```json
/// { "id": "ab_1", "amenity": { "id": "am_1", "name": "Clubhouse hall" }, "flat": { ... },
///   "startsAt": "...", "endsAt": "...", "guests": 25, "status": "PENDING",
///   "fee": { "amount": "1500.00", "currency": "INR" }, "cancelCutoffMinutes": 1440,
///   "note": "Birthday party", "rejectionReason": null, "bookedBy": { "id": "u_1", "name": "Aarav Mehta" },
///   "createdAt": "..." }
/// ```
abstract final class AmenityDto {
  static Amenity amenityFromJson(Map<String, dynamic> json) => Amenity(
        id: json.reqString('id'),
        name: json.reqString('name'),
        description: json.optString('description') ?? '',
        location: json.optString('location'),
        slotMinutes: json.intOr('slotMinutes', 60),
        maxGuests: json.intOr('maxGuests', 1),
        maxAdvanceDays: json.intOr('maxAdvanceDays', 7),
        fee: json.moneyOrZero('fee'),
        requiresApproval: json.boolOr('requiresApproval', false),
        cancelCutoff: Duration(minutes: json.intOr('cancelCutoffMinutes', 120)),
        rules: json.stringList('rules'),
        isActive: json.boolOr('active', true),
      );

  static AmenitySlot slotFromJson(Map<String, dynamic> json) => AmenitySlot(
        startsAt: json.reqDate('startsAt'),
        endsAt: json.reqDate('endsAt'),
        available: json.boolOr('available', false),
        bookedByMe: json.boolOr('bookedByMe', false),
      );

  static AmenityBooking bookingFromJson(Map<String, dynamic> json) {
    final amenity = json.reqObject('amenity');
    return AmenityBooking(
      id: json.reqString('id'),
      amenityId: amenity.reqString('id'),
      amenityName: amenity.optString('name') ?? 'Amenity',
      flat: FlatRef.fromJson(json.reqObject('flat')),
      startsAt: json.reqDate('startsAt'),
      endsAt: json.reqDate('endsAt'),
      guests: json.intOr('guests', 1),
      status: enumFromWire(AmenityBookingStatus.values, json.optString('status'), AmenityBookingStatus.pending),
      fee: json.moneyOrZero('fee'),
      cancelCutoff: Duration(minutes: json.intOr('cancelCutoffMinutes', 120)),
      note: json.optString('note'),
      rejectionReason: json.optString('rejectionReason'),
      bookedByName: json.optObject('bookedBy')?.optString('name'),
      createdAt: json.reqDate('createdAt'),
    );
  }

  static Map<String, dynamic> toJson(NewAmenityBooking booking) => {
        'amenityId': booking.amenityId,
        'flatId': booking.flatId,
        'startsAt': booking.startsAt.toUtc().toIso8601String(),
        'endsAt': booking.endsAt.toUtc().toIso8601String(),
        'guests': booking.guests,
        if (booking.note?.trim().isNotEmpty ?? false) 'note': booking.note!.trim(),
      };

  /// `2026-12-01`, the society's calendar day.
  static String day(DateTime day) => DateFormat('yyyy-MM-dd').format(day);
}

class AmenityRepositoryImpl implements AmenityRepository {
  AmenityRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Amenity>> getAmenities() async =>
      (await _api.getList(ApiEndpoints.amenities)).map(AmenityDto.amenityFromJson).toList();

  @override
  Future<Amenity> getAmenity(String id) async => AmenityDto.amenityFromJson(await _api.getJson(ApiEndpoints.amenity(id)));

  @override
  Future<List<AmenitySlot>> getSlots(String amenityId, DateTime day) async =>
      (await _api.getList(ApiEndpoints.amenitySlots(amenityId), query: {'date': AmenityDto.day(day)}))
          .map(AmenityDto.slotFromJson)
          .toList();

  @override
  Future<Paginated<AmenityBooking>> getBookings({required AmenityBookingScope scope, int page = 0, int size = 20}) async {
    final json = await _api.getJson(ApiEndpoints.amenityBookings, query: {'scope': enumToWire(scope), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, AmenityDto.bookingFromJson);
  }

  @override
  Future<AmenityBooking> getBooking(String id) async =>
      AmenityDto.bookingFromJson(await _api.getJson(ApiEndpoints.amenityBooking(id)));

  @override
  Future<AmenityBooking> book(NewAmenityBooking booking) async =>
      AmenityDto.bookingFromJson(await _api.postJson(ApiEndpoints.amenityBookings, body: AmenityDto.toJson(booking)));

  @override
  Future<AmenityBooking> cancel(String id) async =>
      AmenityDto.bookingFromJson(await _api.postJson(ApiEndpoints.cancelAmenityBooking(id)));
}

/// Live builds whose server has no amenity API yet (`AMENITY_API` not set):
/// every call explains that instead of failing with a 404.
class UnavailableAmenityRepository implements AmenityRepository {
  const UnavailableAmenityRepository();

  static Never _unavailable() => throw const FeatureUnavailableException();

  @override
  Future<List<Amenity>> getAmenities() async => _unavailable();

  @override
  Future<Amenity> getAmenity(String id) async => _unavailable();

  @override
  Future<List<AmenitySlot>> getSlots(String amenityId, DateTime day) async => _unavailable();

  @override
  Future<Paginated<AmenityBooking>> getBookings({required AmenityBookingScope scope, int page = 0, int size = 20}) async =>
      _unavailable();

  @override
  Future<AmenityBooking> getBooking(String id) async => _unavailable();

  @override
  Future<AmenityBooking> book(NewAmenityBooking booking) async => _unavailable();

  @override
  Future<AmenityBooking> cancel(String id) async => _unavailable();
}
