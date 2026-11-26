import '../../../mock/mock_backend.dart';
import '../../../mock/mock_events.dart';
import '../../../shared/models/paginated.dart';
import '../domain/society_event.dart';

/// DEVELOPMENT ONLY. Events are for residents.
class MockEventRepository implements EventRepository {
  MockEventRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<SocietyEvent>> getEvents({required EventScope scope, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    return Paginated.slice(_backend.eventsFor(_backend.requireResident(), scope), page: page, pageSize: size);
  }

  @override
  Future<SocietyEvent> getEvent(String id) async {
    await _backend.simulateLatency();
    return _backend.eventById(_backend.requireResident(), id);
  }

  @override
  Future<SocietyEvent> create(NewSocietyEvent event) async {
    await _backend.simulateLatency();
    return _backend.createEvent(_backend.requireResident(), event);
  }

  @override
  Future<SocietyEvent> rsvp(String eventId, {required int people}) async {
    await _backend.simulateLatency();
    return _backend.rsvpEvent(_backend.requireResident(), eventId, people);
  }

  @override
  Future<SocietyEvent> cancel(String eventId) async {
    await _backend.simulateLatency();
    return _backend.cancelEvent(_backend.requireResident(), eventId);
  }
}
