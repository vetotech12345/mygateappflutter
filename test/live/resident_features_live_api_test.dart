// End-to-end contract test for the resident safety and community features
// against a running backend. Skipped by default.
//
// Covers what core_live_api_test.dart does not: SOS / emergency alerts,
// polls, events, gate passes, kid exit passes, family members, pets,
// directory and feedback. It drives the app's real repositories and DTOs as
// the resident and the guard, so a path, field or enum mismatch fails here
// instead of on a phone.
//
// Needs the backend running with the dev profile (demo accounts, OTP 123456),
// on a database where Kabir Mehta (A-1204) is a minor (fresh dev seed):
//   flutter test test/live/resident_features_live_api_test.dart --dart-define=LIVE_API_BASE_URL=http://localhost:8080
// To run the whole folder, add --concurrency=1: the files share the demo
// accounts, and in parallel one file's notifications break another's
// unread-count check.
//
// It creates data (alerts, polls, events, passes, pets) in that database and
// removes or closes what it can.

import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/alerts/data/emergency_alert_remote_data_source.dart';
import 'package:society_app/features/alerts/data/emergency_alert_repository_impl.dart';
import 'package:society_app/features/alerts/domain/emergency_alert.dart';
import 'package:society_app/features/directory/data/directory_repository_impl.dart';
import 'package:society_app/features/events/data/event_repository_impl.dart';
import 'package:society_app/features/events/domain/society_event.dart';
import 'package:society_app/features/family/data/family_repository_impl.dart';
import 'package:society_app/features/family/domain/household_member.dart';
import 'package:society_app/features/gate_pass/data/gate_pass_repository_impl.dart';
import 'package:society_app/features/gate_pass/domain/gate_pass.dart';
import 'package:society_app/features/guard/data/guard_repository_impl.dart';
import 'package:society_app/features/help/data/feedback_repository_impl.dart';
import 'package:society_app/features/kid_pass/data/kid_pass_repository_impl.dart';
import 'package:society_app/features/kid_pass/domain/kid_exit_pass.dart';
import 'package:society_app/features/pets/data/pet_repository_impl.dart';
import 'package:society_app/features/pets/domain/pet.dart';
import 'package:society_app/features/polls/data/poll_repository_impl.dart';
import 'package:society_app/features/polls/domain/poll.dart';

import 'live_support.dart';

extension on LiveSession {
  EmergencyAlertRepositoryImpl get alerts => EmergencyAlertRepositoryImpl(EmergencyAlertRemoteDataSource(api));
  PollRepositoryImpl get polls => PollRepositoryImpl(api);
  EventRepositoryImpl get events => EventRepositoryImpl(api);
  GatePassRepositoryImpl get gatePasses => GatePassRepositoryImpl(api);
  KidPassRepositoryImpl get kidPasses => KidPassRepositoryImpl(api);
  FamilyRepositoryImpl get family => FamilyRepositoryImpl(api);
  PetRepositoryImpl get pets => PetRepositoryImpl(api);
  DirectoryRepositoryImpl get directory => DirectoryRepositoryImpl(api);
  FeedbackRepositoryImpl get feedback => FeedbackRepositoryImpl(api);
  GuardRepositoryImpl get guard => GuardRepositoryImpl(GuardRemoteDataSource(api));
}

/// Unique suffix so re-runs against the same database never collide.
String _tag() => DateTime.now().millisecondsSinceEpoch.toString().substring(7);

/// Same, as letters, for fields that only accept a person's name.
String _letters() => String.fromCharCodes(_tag().codeUnits.map((c) => c - 48 + 97));

void main() {
  const skip = liveSkipReason;

  late LiveSession resident;
  late LiveSession guard;
  late String flatId;

  setUpAll(() async {
    if (skip != null) return;
    resident = await signInLive(liveResidentMobile);
    guard = await signInLive(liveGuardMobile);
    flatId = resident.user.resident!.primaryFlat.id;
    await guard.guard.setDuty(onDuty: true);
    // A flat can have only one open alert: close any left by an earlier run.
    final open = await resident.alerts.getAlerts(activeOnly: true, size: 50);
    for (final alert in open.items.where((a) => a.flat.id == flatId && a.status.isOpen)) {
      await resident.alerts.cancel(alert.id, reason: 'Live test clean-up');
    }
  });

  group('emergency alerts (SOS)', () {
    test('resident raises, guard acknowledges, responds and resolves', () async {
      final raised = await resident.alerts.raise(NewEmergencyAlert(
        category: AlertCategory.medical,
        flatId: flatId,
        note: 'Live test: elderly parent fainted',
      ));
      expect(raised.status, AlertStatus.raised);
      expect(raised.flat.id, flatId);

      await expectLater(
        resident.alerts.raise(NewEmergencyAlert(category: AlertCategory.fire, flatId: flatId)),
        throwsA(isA<AppException>()),
        reason: 'only one open alert per flat',
      );

      final active = await guard.alerts.getAlerts(activeOnly: true);
      expect(active.items.map((a) => a.id), contains(raised.id));

      final acknowledged = await guard.alerts.acknowledge(raised.id);
      expect(acknowledged.status, AlertStatus.acknowledged);
      expect(acknowledged.acknowledgedBy, isNotNull);

      final responding = await guard.alerts.markResponding(raised.id);
      expect(responding.status, AlertStatus.responding);

      final resolved = await guard.alerts.resolve(raised.id, note: 'Ambulance called, family with them');
      expect(resolved.status, AlertStatus.resolved);
      expect(resolved.closedAt, isNotNull);

      final seen = await resident.alerts.getAlert(raised.id);
      expect(seen.status, AlertStatus.resolved);
      expect(seen.history, isNotEmpty);
    }, skip: skip);

    test('resident cancels a false alarm; a resident cannot acknowledge', () async {
      final raised = await resident.alerts.raise(NewEmergencyAlert(category: AlertCategory.liftStuck, flatId: flatId));
      await expectLater(resident.alerts.acknowledge(raised.id), throwsA(isA<AppException>()));
      final cancelled = await resident.alerts.cancel(raised.id, reason: 'Lift started again');
      expect(cancelled.status, AlertStatus.cancelled);
      await expectLater(guard.alerts.acknowledge(raised.id), throwsA(isA<AppException>()));
    }, skip: skip);
  });

  group('polls', () {
    test('create, vote, change vote, close early', () async {
      final poll = await resident.polls.create(NewPoll(
        question: 'Live test ${_tag()}: should the gym open at 5 AM?',
        options: const ['Yes', 'No'],
        closesAt: DateTime.now().add(const Duration(days: 2)),
      ));
      expect(poll.options, hasLength(2));
      expect(poll.hasVoted, isFalse);

      final open = await resident.polls.getPolls(scope: PollScope.open, size: 50);
      expect(open.items.map((p) => p.id), contains(poll.id));

      final voted = await resident.polls.vote(poll.id, poll.options.first.id);
      expect(voted.myOptionId, poll.options.first.id);
      expect(voted.totalVotes, 1);

      final changed = await resident.polls.vote(poll.id, poll.options.last.id);
      expect(changed.myOptionId, poll.options.last.id);
      expect(changed.totalVotes, 1);

      final closed = await resident.polls.close(poll.id);
      expect(closed.closedEarlyAt, isNotNull);
      await expectLater(resident.polls.vote(poll.id, poll.options.first.id), throwsA(isA<AppException>()));

      final past = await resident.polls.getPolls(scope: PollScope.closed, size: 50);
      expect(past.items.map((p) => p.id), contains(poll.id));
      expect((await resident.polls.getPoll(poll.id)).myOptionId, poll.options.last.id);
    }, skip: skip);

    test('rejects a poll with one option', () async {
      await expectLater(
        resident.polls.create(NewPoll(
          question: 'Live test ${_tag()}: only one answer?',
          options: const ['Only'],
          closesAt: DateTime.now().add(const Duration(days: 1)),
        )),
        throwsA(isA<ValidationException>()),
      );
    }, skip: skip);
  });

  group('events', () {
    test('create, RSVP, withdraw, cancel', () async {
      final startsAt = DateTime.now().add(const Duration(days: 3));
      final event = await resident.events.create(NewSocietyEvent(
        title: 'Live test ${_tag()} Diwali mela',
        category: EventCategory.festival,
        venue: 'Clubhouse lawn',
        startsAt: startsAt,
        endsAt: startsAt.add(const Duration(hours: 3)),
        description: 'Stalls, music and food.',
      ));
      expect(event.isCancelled, isFalse);

      final upcoming = await resident.events.getEvents(scope: EventScope.upcoming, size: 50);
      expect(upcoming.items.map((e) => e.id), contains(event.id));

      final going = await resident.events.rsvp(event.id, people: 3);
      expect(going.myPeople, 3);
      expect(going.goingCount, greaterThanOrEqualTo(3));

      final withdrawn = await resident.events.rsvp(event.id, people: 0);
      expect(withdrawn.myPeople ?? 0, 0);

      final cancelled = await resident.events.cancel(event.id);
      expect(cancelled.isCancelled, isTrue);
      await expectLater(resident.events.rsvp(event.id, people: 1), throwsA(isA<AppException>()));
      expect((await resident.events.getEvent(event.id)).isCancelled, isTrue);
    }, skip: skip);
  });

  group('gate passes', () {
    NewGatePass draft() => NewGatePass(
          flatId: flatId,
          purpose: GatePassPurpose.repair,
          items: const [GatePassItem(name: 'Microwave oven'), GatePassItem(name: 'Chair', quantity: 2)],
          carrierName: 'Live Test Repairs',
          carrierMobile: '9811122233',
          validFrom: DateTime.now().subtract(const Duration(minutes: 5)),
          validUntil: DateTime.now().add(const Duration(hours: 4)),
        );

    test('resident creates, guard verifies the code and lets the items out', () async {
      final pass = await resident.gatePasses.create(draft());
      expect(pass.status, GatePassStatus.active);
      expect(pass.code, isNotEmpty);
      expect(pass.items, hasLength(2));

      final current = await resident.gatePasses.getPasses(scope: GatePassScope.current, size: 50);
      expect(current.items.map((p) => p.id), contains(pass.id));

      final found = await guard.gatePasses.findByCode(pass.code);
      expect(found.id, pass.id);

      final out = await guard.gatePasses.allowExit(pass.id);
      expect(out.status, GatePassStatus.exited);
      expect(out.checkedAt, isNotNull);
      await expectLater(guard.gatePasses.allowExit(pass.id), throwsA(isA<AppException>()));

      final past = await resident.gatePasses.getPasses(scope: GatePassScope.past, size: 50);
      expect(past.items.map((p) => p.id), contains(pass.id));
    }, skip: skip);

    test('guard stops items; resident cancels another pass', () async {
      final stopped = await guard.gatePasses.reject(
        (await resident.gatePasses.create(draft())).id,
        reason: 'Carrier did not match the pass',
      );
      expect(stopped.status, GatePassStatus.rejected);
      expect(stopped.rejectionReason, 'Carrier did not match the pass');

      final cancelled = await resident.gatePasses.cancel((await resident.gatePasses.create(draft())).id);
      expect(cancelled.status, GatePassStatus.cancelled);
      await expectLater(guard.gatePasses.findByCode('ZZZZZZ'), throwsA(isA<AppException>()));
    }, skip: skip);
  });

  group('kid exit passes', () {
    test('parent creates, guard records exit and return', () async {
      final members = await resident.family.getMembers(flatId);
      final child = members.where((m) => m.isMinor).firstOrNull;
      expect(child, isNotNull, reason: 'dev seed adds Kabir Mehta (minor) to A-1204');

      // Passes for one child may not overlap: cancel any left by an earlier run.
      final current = await resident.kidPasses.getPasses(scope: KidPassScope.current, size: 50);
      for (final old in current.items.where((p) => p.childMemberId == child!.id && p.status == KidPassStatus.active)) {
        await resident.kidPasses.cancel(old.id);
      }

      final pass = await resident.kidPasses.create(NewKidExitPass(
        flatId: flatId,
        childMemberId: child!.id,
        validFrom: DateTime.now().subtract(const Duration(minutes: 1)),
        validUntil: DateTime.now().add(const Duration(hours: 2)),
        companion: 'Tuition teacher',
        note: 'Back by 7 PM',
      ));
      expect(pass.status, KidPassStatus.active);
      expect(pass.childName, child.name);

      final guardView = await guard.kidPasses.getPasses(scope: KidPassScope.current, size: 50);
      expect(guardView.items.map((p) => p.id), contains(pass.id));

      final out = await guard.kidPasses.markExit(pass.id);
      expect(out.status, KidPassStatus.exited);
      expect(out.exitAt, isNotNull);

      final back = await guard.kidPasses.markReturn(pass.id);
      expect(back.status, KidPassStatus.returned);
      expect(back.returnAt, isNotNull);
      expect((await resident.kidPasses.getPass(pass.id)).history, isNotEmpty);
    }, skip: skip);

    test('an adult cannot get a kid pass', () async {
      final adult = (await resident.family.getMembers(flatId)).firstWhere((m) => !m.isMinor);
      await expectLater(
        resident.kidPasses.create(NewKidExitPass(
          flatId: flatId,
          childMemberId: adult.id,
          validFrom: DateTime.now(),
          validUntil: DateTime.now().add(const Duration(hours: 1)),
        )),
        throwsA(isA<AppException>()),
      );
    }, skip: skip);
  });

  group('family members and pets', () {
    test('add, update and remove a family member', () async {
      final added = await resident.family.add(
        flatId,
        // The backend allows letters only in names.
        FamilyMemberDraft(name: 'Live Tester ${_letters()}', relation: FamilyRelation.relative),
      );
      expect(added.relation, FamilyRelation.relative);
      expect(added.hasAppAccess, isFalse);
      expect((await resident.family.getMembers(flatId)).map((m) => m.id), contains(added.id));

      final updated = await resident.family.update(
        flatId,
        added.id,
        FamilyMemberDraft(name: added.name, relation: FamilyRelation.grandparent),
      );
      expect(updated.relation, FamilyRelation.grandparent);

      await resident.family.remove(flatId, added.id);
      expect((await resident.family.getMembers(flatId)).map((m) => m.id), isNot(contains(added.id)));
    }, skip: skip);

    test('add, update and remove a pet', () async {
      final pet = await resident.pets.add(
        flatId,
        PetDraft(
          name: 'Bruno ${_tag()}',
          species: PetSpecies.dog,
          breed: 'Indie',
          vaccinatedUntil: DateTime.now().add(const Duration(days: 200)),
        ),
      );
      expect(pet.species, PetSpecies.dog);
      expect(pet.vaccinatedUntil, isNotNull);

      final updated = await resident.pets.update(
        flatId,
        pet.id,
        PetDraft(name: pet.name, species: PetSpecies.dog, breed: 'Labrador', notes: 'Friendly'),
      );
      expect(updated.breed, 'Labrador');
      expect((await resident.pets.getPets(flatId)).map((p) => p.id), contains(pet.id));

      await resident.pets.remove(flatId, pet.id);
      expect((await resident.pets.getPets(flatId)).map((p) => p.id), isNot(contains(pet.id)));
    }, skip: skip);
  });

  group('directory and feedback', () {
    test('contacts, residents search and my listing', () async {
      final contacts = await resident.directory.getContacts();
      expect(contacts, isNotEmpty, reason: 'dev seed has society contacts');

      final residents = await resident.directory.getResidents();
      expect(residents.items, isNotEmpty);
      await resident.directory.getResidents(query: 'Mehta');

      final before = await resident.directory.getShowMyNumber();
      expect(await resident.directory.setShowMyNumber(!before), !before);
      expect(await resident.directory.getShowMyNumber(), !before);
      await resident.directory.setShowMyNumber(before);
    }, skip: skip);

    test('feedback is accepted', () async {
      await expectLater(
        resident.feedback.send('Live test ${_tag()}: the visitor approval screen is very clear.'),
        completes,
      );
    }, skip: skip);
  });
}
