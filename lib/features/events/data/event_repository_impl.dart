import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../domain/society_event.dart';

/// ```json
/// { "id": "evt_1", "title": "Diwali celebration", "description": "...", "category": "FESTIVAL",
///   "venue": "Clubhouse lawn", "startsAt": "...", "endsAt": "...",
///   "organizer": { "id": "u_1", "name": "Meera Joshi" }, "createdAt": "...",
///   "cancelled": false, "goingCount": 46, "myPeople": 3 }
/// ```
abstract final class EventDto {
  static SocietyEvent fromJson(Map<String, dynamic> json) {
    final organizer = json.optObject('organizer') ?? const {};
    return SocietyEvent(
      id: json.reqString('id'),
      title: json.reqString('title'),
      description: json.optString('description') ?? '',
      category: enumFromWire(EventCategory.values, json.optString('category'), EventCategory.other),
      venue: json.optString('venue') ?? '',
      startsAt: json.reqDate('startsAt'),
      endsAt: json.reqDate('endsAt'),
      organizerName: organizer.optString('name') ?? 'Resident',
      organizerId: organizer.optString('id'),
      createdAt: json.optDate('createdAt') ?? json.reqDate('startsAt'),
      isCancelled: json.boolOr('cancelled', false),
      goingCount: json.intOr('goingCount', 0),
      myPeople: json.optInt('myPeople'),
    );
  }

  static Map<String, dynamic> toJson(NewSocietyEvent event) => {
        'title': event.title.trim(),
        'description': event.description.trim(),
        'category': enumToWire(event.category),
        'venue': event.venue.trim(),
        'startsAt': event.startsAt.toUtc().toIso8601String(),
        'endsAt': event.endsAt.toUtc().toIso8601String(),
      };
}

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<SocietyEvent>> getEvents({required EventScope scope, int page = 0, int size = 20}) async {
    final json = await _api.getJson(ApiEndpoints.events, query: {'scope': enumToWire(scope), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, EventDto.fromJson);
  }

  @override
  Future<SocietyEvent> getEvent(String id) async => EventDto.fromJson(await _api.getJson(ApiEndpoints.event(id)));

  @override
  Future<SocietyEvent> create(NewSocietyEvent event) async =>
      EventDto.fromJson(await _api.postJson(ApiEndpoints.events, body: EventDto.toJson(event)));

  @override
  Future<SocietyEvent> rsvp(String eventId, {required int people}) async =>
      EventDto.fromJson(await _api.putJson(ApiEndpoints.eventRsvp(eventId), body: {'people': people}));

  @override
  Future<SocietyEvent> cancel(String eventId) async => EventDto.fromJson(await _api.postJson(ApiEndpoints.cancelEvent(eventId)));
}
