import '../../../mock/mock_amenities.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../domain/amenity.dart';

/// DEVELOPMENT ONLY. Amenity booking is for residents.
class MockAmenityRepository implements AmenityRepository {
  MockAmenityRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<List<Amenity>> getAmenities() async {
    await _backend.simulateLatency();
    _backend.requireResident();
    return List.unmodifiable(_backend.amenities);
  }

  @override
  Future<Amenity> getAmenity(String id) async {
    await _backend.simulateLatency();
    _backend.requireResident();
    return _backend.amenityById(id);
  }

  @override
  Future<List<AmenitySlot>> getSlots(String amenityId, DateTime day) async {
    await _backend.simulateLatency();
    return _backend.amenitySlotsFor(_backend.requireResident(), amenityId, day);
  }

  @override
  Future<Paginated<AmenityBooking>> getBookings({required AmenityBookingScope scope, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    return Paginated.slice(_backend.amenityBookingsFor(_backend.requireResident(), scope), page: page, pageSize: size);
  }

  @override
  Future<AmenityBooking> getBooking(String id) async {
    await _backend.simulateLatency();
    return _backend.amenityBookingFor(_backend.requireResident(), id);
  }

  @override
  Future<AmenityBooking> book(NewAmenityBooking booking) async {
    await _backend.simulateLatency();
    return _backend.bookAmenity(_backend.requireResident(), booking);
  }

  @override
  Future<AmenityBooking> cancel(String id) async {
    await _backend.simulateLatency();
    return _backend.cancelAmenityBooking(_backend.requireResident(), id);
  }
}
