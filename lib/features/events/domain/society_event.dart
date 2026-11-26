import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';

const eventTitleMinLength = 5;
const eventTitleMaxLength = 80;
const eventVenueMaxLength = 80;
const eventDescriptionMaxLength = 1000;
const eventMaxDuration = Duration(days: 3);
const eventMaxAdvance = Duration(days: 180);

/// Most people one resident can RSVP for, themselves included.
const eventMaxPeople = 10;

enum EventCategory {
  festival('Festival'),
  meeting('Meeting'),
  sports('Sports & fitness'),
  kids('Kids'),
  workshop('Workshop'),
  other('Other');

  const EventCategory(this.label);

  final String label;
}

/// A society event residents can RSVP to. The organizer can cancel it.
@immutable
class SocietyEvent {
  const SocietyEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.venue,
    required this.startsAt,
    required this.endsAt,
    required this.organizerName,
    required this.createdAt,
    this.description = '',
    this.organizerId,
    this.isCancelled = false,
    this.goingCount = 0,
    this.myPeople,
  });

  final String id;
  final String title;
  final String description;
  final EventCategory category;
  final String venue;
  final DateTime startsAt;
  final DateTime endsAt;
  final String organizerName;

  /// Account id of the organizer; only they can cancel the event.
  final String? organizerId;
  final DateTime createdAt;
  final bool isCancelled;

  /// People coming, across all RSVPs.
  final int goingCount;

  /// People the caller RSVP'd for, or `null` when they are not going.
  final int? myPeople;

  bool isOverAt(DateTime now) => !now.isBefore(endsAt);

  bool isHappeningAt(DateTime now) => !now.isBefore(startsAt) && now.isBefore(endsAt);

  /// RSVPs are open until the event ends, unless it was cancelled.
  bool acceptsRsvpAt(DateTime now) => !isCancelled && !isOverAt(now);

  bool get isGoing => myPeople != null;

  SocietyEvent copyWith({bool? isCancelled, int? goingCount, int? myPeople, bool clearMyPeople = false}) => SocietyEvent(
        id: id,
        title: title,
        description: description,
        category: category,
        venue: venue,
        startsAt: startsAt,
        endsAt: endsAt,
        organizerName: organizerName,
        organizerId: organizerId,
        createdAt: createdAt,
        isCancelled: isCancelled ?? this.isCancelled,
        goingCount: goingCount ?? this.goingCount,
        myPeople: clearMyPeople ? null : (myPeople ?? this.myPeople),
      );
}

@immutable
class NewSocietyEvent {
  const NewSocietyEvent({
    required this.title,
    required this.category,
    required this.venue,
    required this.startsAt,
    required this.endsAt,
    this.description = '',
  });

  final String title;
  final String description;
  final EventCategory category;
  final String venue;
  final DateTime startsAt;
  final DateTime endsAt;
}

/// `upcoming` includes events happening now; `past` includes cancelled ones
/// whose date has passed.
enum EventScope { upcoming, past }

abstract interface class EventRepository {
  Future<Paginated<SocietyEvent>> getEvents({required EventScope scope, int page = 0, int size = 20});
  Future<SocietyEvent> getEvent(String id);
  Future<SocietyEvent> create(NewSocietyEvent event);

  /// [people] 1–[eventMaxPeople] to go, 0 to withdraw.
  Future<SocietyEvent> rsvp(String eventId, {required int people});

  /// Organizer only.
  Future<SocietyEvent> cancel(String eventId);
}
