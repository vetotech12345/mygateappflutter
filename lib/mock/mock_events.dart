// DEVELOPMENT ONLY. Society events of the mock backend. Seeded head counts
// stand for residents without demo accounts; demo accounts' RSVPs are kept
// per user.

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../features/auth/domain/app_user.dart';
import '../features/events/domain/society_event.dart';
import '../features/notifications/domain/app_notification.dart';
import 'mock_backend.dart';

void seedEvents(MockBackend b) {
  final now = b.now;
  final today = DateTime(now.year, now.month, now.day);
  DateTime day(int offset, int hour, [int minute = 0]) => today.add(Duration(days: offset, hours: hour, minutes: minute));
  // Next Sunday (at least a day away).
  final toSunday = (DateTime.sunday - today.weekday) % 7;
  final sunday = toSunday == 0 ? 7 : toSunday;

  b.events.addAll([
    SocietyEvent(
      id: 'evt_1',
      title: 'Diwali celebration at the clubhouse',
      description: 'Rangoli competition at 6:30 PM, followed by dinner and music. Kids\' games at the play area. '
          'Please bring a dish to share if you can.',
      category: EventCategory.festival,
      venue: 'Clubhouse lawn',
      startsAt: day(4, 18, 30),
      endsAt: day(4, 22),
      organizerName: 'Meera Joshi (Secretary)',
      createdAt: now.subtract(const Duration(days: 6)),
      goingCount: 46,
    ),
    SocietyEvent(
      id: 'evt_2',
      title: 'Sunday morning yoga',
      description: 'An easy one-hour session for all levels. Bring your own mat and water.',
      category: EventCategory.sports,
      venue: 'Terrace garden, Tower B',
      startsAt: day(sunday, 7, 30),
      endsAt: day(sunday, 8, 30),
      organizerName: 'Lakshmi Iyer',
      createdAt: now.subtract(const Duration(days: 2)),
      goingCount: 12,
    ),
    SocietyEvent(
      id: 'evt_3',
      title: 'Annual general meeting',
      description: 'Accounts for the year, maintenance charges and the lift replacement plan.',
      category: EventCategory.meeting,
      venue: 'Clubhouse hall',
      startsAt: day(-12, 11),
      endsAt: day(-12, 13),
      organizerName: 'Dr. Anand Kulkarni (Chairperson)',
      createdAt: now.subtract(const Duration(days: 30)),
      goingCount: 64,
    ),
  ]);
}

extension MockEvents on MockBackend {
  /// [event] as [user] sees it: account RSVPs added, their own marked.
  SocietyEvent eventFor(AppUser user, SocietyEvent event) {
    final rsvps = eventRsvps[event.id] ?? const <String, int>{};
    final going = rsvps.values.fold(0, (sum, people) => sum + people);
    return event.copyWith(goingCount: event.goingCount + going, myPeople: rsvps[user.id], clearMyPeople: !rsvps.containsKey(user.id));
  }

  SocietyEvent _storedEvent(String id) {
    for (final event in events) {
      if (event.id == id) return event;
    }
    throw const NotFoundException('This event no longer exists.');
  }

  /// Upcoming soonest first; past most recent first.
  List<SocietyEvent> eventsFor(AppUser user, EventScope scope) {
    final now = this.now;
    final list = events.where((e) => e.isOverAt(now) == (scope == EventScope.past)).map((e) => eventFor(user, e)).toList();
    return scope == EventScope.upcoming
        ? (list..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
        : (list..sort((a, b) => b.startsAt.compareTo(a.startsAt)));
  }

  SocietyEvent eventById(AppUser user, String id) => eventFor(user, _storedEvent(id));

  SocietyEvent createEvent(AppUser organizer, NewSocietyEvent draft) {
    final title = draft.title.trim();
    final venue = draft.venue.trim();
    final description = draft.description.trim();
    final now = this.now;
    final errors = <String, String>{
      if (title.length < eventTitleMinLength || title.length > eventTitleMaxLength)
        'title': 'Write a title of $eventTitleMinLength to $eventTitleMaxLength characters',
      if (venue.length < 2 || venue.length > eventVenueMaxLength) 'venue': 'Where is it? (2 to $eventVenueMaxLength characters)',
      if (description.length > eventDescriptionMaxLength) 'description': 'Keep the description under $eventDescriptionMaxLength characters',
      if (!draft.startsAt.isAfter(now))
        'startsAt': 'The event must start in the future'
      else if (draft.startsAt.isAfter(now.add(eventMaxAdvance)))
        'startsAt': 'Events can be planned up to 6 months ahead',
      if (!draft.endsAt.isAfter(draft.startsAt))
        'endsAt': 'The end must be after the start'
      else if (draft.endsAt.difference(draft.startsAt) > eventMaxDuration)
        'endsAt': 'An event can last at most 3 days',
    };
    if (errors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', errors);

    final event = SocietyEvent(
      id: nextId('evt'),
      title: title,
      description: description,
      category: draft.category,
      venue: venue,
      startsAt: draft.startsAt,
      endsAt: draft.endsAt,
      organizerName: organizer.displayName,
      organizerId: organizer.id,
      createdAt: now,
    );
    events.insert(0, event);
    // The organizer is going.
    eventRsvps[event.id] = {organizer.id: 1};
    for (final account in accounts.where((a) => a.user.role == UserRole.resident && a.user.id != organizer.id)) {
      notify(
        account.user.id,
        type: NotificationType.event,
        title: 'New event: $title',
        body: '${Formatters.smartDateTime(draft.startsAt)} · $venue',
        referenceId: event.id,
      );
    }
    return eventFor(organizer, event);
  }

  SocietyEvent rsvpEvent(AppUser user, String eventId, int people) {
    final event = _storedEvent(eventId);
    if (event.isCancelled) throw const ConflictException('This event was cancelled.');
    if (event.isOverAt(now)) throw const ConflictException('This event is over.');
    if (people < 0 || people > eventMaxPeople) {
      throw const ValidationException('Please check the highlighted fields.', {'people': 'Choose 1 to $eventMaxPeople people'});
    }
    final rsvps = eventRsvps.putIfAbsent(eventId, () => {});
    if (people == 0) {
      rsvps.remove(user.id);
    } else {
      rsvps[user.id] = people;
    }
    return eventFor(user, event);
  }

  SocietyEvent cancelEvent(AppUser user, String eventId) {
    final event = _storedEvent(eventId);
    if (event.organizerId != user.id) throw const ForbiddenException('Only the organizer can cancel this event.');
    if (event.isCancelled) throw const ConflictException('This event is already cancelled.');
    if (event.isOverAt(now)) throw const ConflictException('This event is already over.');
    final cancelled = event.copyWith(isCancelled: true);
    events[events.indexOf(event)] = cancelled;
    for (final attendee in (eventRsvps[eventId] ?? const <String, int>{}).keys.where((id) => id != user.id)) {
      notify(
        attendee,
        type: NotificationType.event,
        title: 'Cancelled: ${event.title}',
        body: '${user.displayName} cancelled the event planned for ${Formatters.smartDateTime(event.startsAt)}.',
        referenceId: eventId,
      );
    }
    return eventFor(user, cancelled);
  }
}
