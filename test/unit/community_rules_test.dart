import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/events/data/event_repository_impl.dart';
import 'package:society_app/features/events/data/mock_event_repository.dart';
import 'package:society_app/features/events/domain/society_event.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/features/polls/data/mock_poll_repository.dart';
import 'package:society_app/features/polls/data/poll_repository_impl.dart';
import 'package:society_app/features/polls/domain/poll.dart';
import 'package:society_app/mock/mock_backend.dart';

import '../helpers/test_harness.dart';

void main() {
  // Thursday 26 Nov 2026, 10 AM: the seeded yoga session is on Sunday 29th.
  late DateTime now;
  late MockBackend backend;

  setUp(() {
    now = DateTime(2026, 11, 26, 10);
    backend = MockBackend(latency: Duration.zero, clock: () => now);
    backend.sessionUserId = residentId;
  });
  tearDown(() => backend.dispose());

  Future<void> expectFieldError(Future<Object?> future, String field, String message) => expectLater(
        future,
        throwsA(isA<ValidationException>().having((e) => e.fieldErrors[field], field, message)),
      );

  group('polls', () {
    late MockPollRepository polls;
    setUp(() => polls = MockPollRepository(backend));

    test('open polls close soonest first; closed polls keep the resident\'s vote', () async {
      expect((await polls.getPolls(scope: PollScope.open)).items.map((p) => p.id), ['poll_2', 'poll_1']);
      final closed = (await polls.getPolls(scope: PollScope.closed)).items.single;
      expect(closed.id, 'poll_3');
      expect(closed.myOptionId, 'poll_3_b');
      expect(closed.totalVotes, 40);
    });

    test('each resident has one vote they can change while the poll is open', () async {
      final voted = await polls.vote('poll_2', 'poll_2_b');
      expect(voted.myOptionId, 'poll_2_b');
      expect(voted.options.firstWhere((o) => o.id == 'poll_2_b').votes, 15);
      expect(voted.totalVotes, 27);

      final changed = await polls.vote('poll_2', 'poll_2_a');
      expect(changed.options.firstWhere((o) => o.id == 'poll_2_a').votes, 10);
      expect(changed.options.firstWhere((o) => o.id == 'poll_2_b').votes, 14);
      expect(changed.totalVotes, 27, reason: 'moved, not added');

      await expectLater(polls.vote('poll_2', 'poll_1_a'), throwsA(isA<ValidationException>()));
      await expectLater(polls.vote('poll_3', 'poll_3_a'), throwsA(isA<ConflictException>()));
    });

    test('a new poll needs a real question and distinct options, and notifies residents', () async {
      final closes = now.add(const Duration(days: 3));
      await expectFieldError(
        polls.create(NewPoll(question: 'Gym?', options: const ['Yes', 'No'], closesAt: closes)),
        'question',
        'Write a question of 10 to 200 characters',
      );
      await expectFieldError(
        polls.create(NewPoll(question: 'Should the gym open at 5 AM?', options: const ['Yes', ' '], closesAt: closes)),
        'options',
        'Give 2 to 5 options',
      );
      await expectFieldError(
        polls.create(NewPoll(question: 'Should the gym open at 5 AM?', options: const ['Yes', 'yes '], closesAt: closes)),
        'options',
        'Each option must be different',
      );
      await expectFieldError(
        polls.create(NewPoll(question: 'Should the gym open at 5 AM?', options: const ['Yes', 'No'], closesAt: now.add(const Duration(minutes: 30)))),
        'closesAt',
        'A poll can run from 1 hour to 30 days',
      );

      final poll = await polls.create(NewPoll(question: ' Should the gym open at 5 AM? ', options: const [' Yes', 'No ', ''], closesAt: closes));
      expect(poll.question, 'Should the gym open at 5 AM?');
      expect(poll.options.map((o) => o.text), ['Yes', 'No']);
      expect(poll.createdById, residentId);
      final note = backend.notificationsFor('usr_res_new').first;
      expect(note.type, NotificationType.poll);
      expect(note.title, 'New poll: Should the gym open at 5 AM?');
      expect(backend.notificationsFor(residentId).where((n) => n.type == NotificationType.poll), isEmpty, reason: 'not the creator');
    });

    test('only the creator can close a poll early', () async {
      await expectLater(polls.close('poll_1'), throwsA(isA<ForbiddenException>()));
      final mine = await polls.create(NewPoll(question: 'Paint the lobby light blue?', options: const ['Yes', 'No'], closesAt: now.add(const Duration(days: 2))));
      final closed = await polls.close(mine.id);
      expect(closed.isOpenAt(now), isFalse);
      expect((await polls.getPolls(scope: PollScope.closed)).items.first.id, mine.id);
      await expectLater(polls.vote(mine.id, mine.options.first.id), throwsA(isA<ConflictException>()));

      backend.sessionUserId = guardId;
      await expectLater(polls.getPolls(scope: PollScope.open), throwsA(isA<ForbiddenException>()));
    });

    test('poll JSON from the backend is parsed', () {
      final poll = PollDto.fromJson({
        'id': 'p9',
        'question': 'Movie night?',
        'options': [
          {'id': 'a', 'text': 'Yes', 'votes': 3},
          {'id': 'b', 'text': 'No'},
        ],
        'createdBy': {'id': 'u1', 'name': 'Meera'},
        'createdAt': '2026-11-20T10:00:00Z',
        'closesAt': '2026-11-30T10:00:00Z',
        'myOptionId': 'a',
      });
      expect(poll.totalVotes, 3);
      expect(poll.createdById, 'u1');
      expect(poll.hasVoted, isTrue);
    });
  });

  group('events', () {
    late MockEventRepository events;
    setUp(() => events = MockEventRepository(backend));

    test('upcoming events come soonest first; past events most recent first', () async {
      expect((await events.getEvents(scope: EventScope.upcoming)).items.map((e) => e.id), ['evt_2', 'evt_1']);
      expect((await events.getEvents(scope: EventScope.past)).items.map((e) => e.id), ['evt_3']);
    });

    test('residents RSVP with a head count and can withdraw', () async {
      final going = await events.rsvp('evt_1', people: 3);
      expect(going.myPeople, 3);
      expect(going.goingCount, 49);

      final fewer = await events.rsvp('evt_1', people: 2);
      expect(fewer.goingCount, 48);
      final out = await events.rsvp('evt_1', people: 0);
      expect(out.isGoing, isFalse);
      expect(out.goingCount, 46);

      await expectFieldError(events.rsvp('evt_1', people: eventMaxPeople + 1), 'people', 'Choose 1 to 10 people');
      await expectLater(events.rsvp('evt_3', people: 1), throwsA(isA<ConflictException>()), reason: 'the AGM is over');
    });

    test('a new event is checked, the organizer is going and residents are told', () async {
      final start = now.add(const Duration(days: 2));
      await expectFieldError(
        events.create(NewSocietyEvent(title: 'Fun', category: EventCategory.other, venue: 'Lawn', startsAt: start, endsAt: start.add(const Duration(hours: 1)))),
        'title',
        'Write a title of 5 to 80 characters',
      );
      await expectFieldError(
        events.create(NewSocietyEvent(title: 'Carrom tournament', category: EventCategory.sports, venue: 'Clubhouse', startsAt: now.subtract(const Duration(hours: 1)), endsAt: now)),
        'startsAt',
        'The event must start in the future',
      );
      await expectFieldError(
        events.create(NewSocietyEvent(title: 'Carrom tournament', category: EventCategory.sports, venue: 'Clubhouse', startsAt: start, endsAt: start)),
        'endsAt',
        'The end must be after the start',
      );

      final event = await events.create(NewSocietyEvent(
        title: ' Carrom tournament ',
        category: EventCategory.sports,
        venue: ' Clubhouse ',
        startsAt: start,
        endsAt: start.add(const Duration(hours: 3)),
      ));
      expect(event.title, 'Carrom tournament');
      expect(event.myPeople, 1);
      expect(event.goingCount, 1);
      final note = backend.notificationsFor('usr_res_new').first;
      expect(note.type, NotificationType.event);
      expect(note.title, 'New event: Carrom tournament');
    });

    test('only the organizer cancels, and everyone going is told', () async {
      final start = now.add(const Duration(days: 1));
      final event = await events.create(NewSocietyEvent(
        title: 'Terrace movie night',
        category: EventCategory.other,
        venue: 'Tower B terrace',
        startsAt: start,
        endsAt: start.add(const Duration(hours: 3)),
      ));

      backend.sessionUserId = 'usr_res_new';
      await events.rsvp(event.id, people: 2);
      await expectLater(events.cancel(event.id), throwsA(isA<ForbiddenException>()));

      backend.sessionUserId = residentId;
      final cancelled = await events.cancel(event.id);
      expect(cancelled.isCancelled, isTrue);
      expect(backend.notificationsFor('usr_res_new').first.title, 'Cancelled: Terrace movie night');
      await expectLater(events.rsvp(event.id, people: 1), throwsA(isA<ConflictException>()));
    });

    test('event JSON from the backend is parsed', () {
      final event = EventDto.fromJson({
        'id': 'e9',
        'title': 'Yoga',
        'category': 'SPORTS',
        'venue': 'Terrace',
        'startsAt': '2026-11-29T02:00:00Z',
        'endsAt': '2026-11-29T03:00:00Z',
        'organizer': {'id': 'u2', 'name': 'Lakshmi'},
        'goingCount': 12,
        'myPeople': 2,
        'cancelled': false,
      });
      expect(event.category, EventCategory.sports);
      expect(event.goingCount, 12);
      expect(event.myPeople, 2);
      expect(event.organizerId, 'u2');
    });

    test('poll and event notifications open the screen for residents only', () {
      expect(routeForNotification(NotificationType.poll, 'p1', UserRole.resident), AppRoutes.residentPoll('p1'));
      expect(routeForNotification(NotificationType.event, 'e1', UserRole.resident), AppRoutes.residentEvent('e1'));
      expect(routeForNotification(NotificationType.event, 'e1', UserRole.guard), isNull);
    });
  });
}
