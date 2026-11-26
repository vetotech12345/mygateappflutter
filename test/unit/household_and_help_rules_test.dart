import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/features/directory/data/mock_directory_repository.dart';
import 'package:society_app/features/directory/domain/directory.dart';
import 'package:society_app/features/help/data/mock_feedback_repository.dart';
import 'package:society_app/features/pets/data/mock_pet_repository.dart';
import 'package:society_app/features/pets/data/pet_dto.dart';
import 'package:society_app/features/pets/domain/pet.dart';
import 'package:society_app/features/service_visit/domain/service_category.dart';
import 'package:society_app/features/visitors/data/mock_visitor_repository.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';
import 'package:society_app/features/visitors/domain/visitor_repository.dart';
import 'package:society_app/mock/mock_backend.dart';

import '../helpers/test_harness.dart';

const _flatId = 'flat_A_1204';

void main() {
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

  group('service visits', () {
    test('are visitor invites of type SERVICE that can be listed on their own', () async {
      final visitors = MockVisitorRepository(backend);
      final visit = await visitors.invite(VisitorInvite(
        name: 'Ramesh Kumar',
        mobile: '9811000011',
        typeCode: serviceVisitorType,
        flatId: _flatId,
        purpose: ServiceCategory.plumber.purposeWith(' UrbanFix '),
        validFrom: now,
        validUntil: now.add(const Duration(hours: 3)),
      ));
      expect(visit.status, VisitorStatus.preApproved);
      expect(visit.purpose, 'Plumber · UrbanFix');
      expect(visit.passCode, isNotNull);
      expect(ServiceCategory.electrician.purposeWith('  '), 'Electrician');

      final expected = await visitors.getVisitors(const VisitorQuery(scope: VisitorScope.expected, typeCode: serviceVisitorType));
      expect(expected.items.map((v) => v.id), contains(visit.id));
      expect(expected.items.every((v) => v.typeCode == serviceVisitorType), isTrue);
      final all = await visitors.getVisitors(const VisitorQuery(scope: VisitorScope.history, size: 200));
      expect(all.items.any((v) => v.typeCode != serviceVisitorType), isTrue, reason: 'other types still show without the filter');
    });
  });

  group('pets', () {
    late MockPetRepository pets;
    setUp(() => pets = MockPetRepository(backend));

    test('a flat lists, adds, edits and removes its pets', () async {
      expect((await pets.getPets(_flatId)).map((p) => p.name), ['Bruno']);

      final misty = await pets.add(
        _flatId,
        PetDraft(name: ' Misty ', species: PetSpecies.cat, breed: ' ', vaccinatedUntil: DateTime(2027, 2, 1, 15, 30)),
      );
      expect(misty.name, 'Misty');
      expect(misty.breed, isNull);
      expect(misty.vaccinatedUntil, DateTime(2027, 2, 1), reason: 'kept as a date');

      final renamed = await pets.update(_flatId, misty.id, const PetDraft(name: 'Misty Mehta', species: PetSpecies.cat));
      expect(renamed.name, 'Misty Mehta');
      expect(renamed.vaccinatedUntil, isNull);

      await pets.remove(_flatId, misty.id);
      expect((await pets.getPets(_flatId)).map((p) => p.id), ['pet_1']);
      await expectLater(pets.remove(_flatId, misty.id), throwsA(isA<NotFoundException>()));
    });

    test('pets are validated, limited per flat and private to the flat', () async {
      await expectFieldError(pets.add(_flatId, const PetDraft(name: ' ', species: PetSpecies.dog)), 'name', 'Name is required');
      await expectFieldError(
        pets.add(_flatId, PetDraft(name: 'Rex', species: PetSpecies.dog, breed: 'x' * 41)),
        'breed',
        'Keep the breed under 40 characters',
      );
      await expectFieldError(
        pets.add(_flatId, PetDraft(name: 'Rex', species: PetSpecies.dog, vaccinatedUntil: DateTime(2035))),
        'vaccinatedUntil',
        'Pick a date within the next 3 years',
      );
      await expectLater(pets.getPets('flat_B_402'), throwsA(isA<ForbiddenException>()));

      for (var i = 0; i < maxPetsPerFlat - 1; i++) {
        await pets.add(_flatId, PetDraft(name: 'Pet $i', species: PetSpecies.other));
      }
      await expectLater(pets.add(_flatId, const PetDraft(name: 'One more', species: PetSpecies.bird)), throwsA(isA<ConflictException>()));

      backend.sessionUserId = guardId;
      await expectLater(pets.getPets(_flatId), throwsA(isA<ForbiddenException>()));
    });

    test('vaccination shows as valid, due soon, overdue or not added', () {
      Pet withDate(DateTime? until) => Pet(id: 'p', name: 'P', species: PetSpecies.dog, vaccinatedUntil: until);
      expect(withDate(null).vaccinationAt(now), VaccinationState.unknown);
      expect(withDate(DateTime(2026, 11, 25)).vaccinationAt(now), VaccinationState.overdue);
      expect(withDate(DateTime(2026, 11, 26)).vaccinationAt(now), VaccinationState.dueSoon, reason: 'valid through today');
      expect(withDate(DateTime(2026, 12, 20)).vaccinationAt(now), VaccinationState.dueSoon);
      expect(withDate(DateTime(2027, 3, 1)).vaccinationAt(now), VaccinationState.valid);
    });

    test('pet JSON keeps the vaccination date as a calendar date', () {
      final pet = PetDto.fromJson({'id': 'p1', 'name': 'Bruno', 'species': 'DOG', 'vaccinatedUntil': '2027-03-12'});
      expect(pet.vaccinatedUntil, DateTime(2027, 3, 12));
      expect(
        PetDto.toJson(PetDraft(name: ' Bruno ', species: PetSpecies.dog, vaccinatedUntil: DateTime(2027, 3, 2), notes: ' ')),
        {'name': 'Bruno', 'species': 'DOG', 'breed': null, 'vaccinatedUntil': '2027-03-02', 'notes': null},
      );
    });
  });

  group('directory', () {
    late MockDirectoryRepository directory;
    setUp(() => directory = MockDirectoryRepository(backend));

    test('lists security, emergency, office and committee numbers', () async {
      final contacts = await directory.getContacts();
      expect(contacts.map((c) => c.category).toSet(), ContactCategory.values.toSet());
      expect(contacts.firstWhere((c) => c.id == 'ct_112').phone, '112');
      expect(contacts.firstWhere((c) => c.id == 'ct_office').phone, '+91 20 4000 1234');

      backend.sessionUserId = guardId;
      await expectLater(directory.getContacts(), throwsA(isA<ForbiddenException>()));
    });

    test('residents are listed by tower and flat; numbers only when shared', () async {
      final page = await directory.getResidents();
      final labels = page.items.map((e) => e.flat.label).toList();
      expect(labels.first, 'A-101');
      expect(labels.indexOf('A-1204'), greaterThan(labels.indexOf('A-902')), reason: 'numeric flat order');

      final me = page.items.firstWhere((e) => e.userId == residentId);
      expect(me.mobile, isNull, reason: 'hidden by default');
      expect(page.items.firstWhere((e) => e.name == 'Sunil Deshpande').mobile, '9822100101');
      expect(page.items.firstWhere((e) => e.name == 'Farah Khan').mobile, isNull);

      expect((await directory.getResidents(query: 'kulkarni')).items.map((e) => e.name), ['Sanjay Kulkarni', 'Neha Kulkarni']);
      expect((await directory.getResidents(query: 'b-402')).items.single.name, 'Sanjay Kulkarni');
    });

    test('a resident can choose to share their number', () async {
      expect(await directory.getShowMyNumber(), isFalse);
      expect(await directory.setShowMyNumber(true), isTrue);
      final me = (await directory.getResidents(query: 'Aarav')).items.single;
      expect(me.mobile, '9876543210');
    });
  });

  group('feedback', () {
    test('is stored when it says enough', () async {
      final feedback = MockFeedbackRepository(backend);
      await expectFieldError(feedback.send('Too short'), 'message', 'Write between 10 and 1000 characters');
      await feedback.send('  Please add a dark mode for the guard app.  ');
      expect(backend.feedback.single.message, 'Please add a dark mode for the guard app.');
      expect(backend.feedback.single.userId, residentId);
    });
  });
}
