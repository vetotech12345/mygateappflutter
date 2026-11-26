// DEVELOPMENT ONLY. Pets registered to flats in the mock backend.

import '../core/errors/app_exception.dart';
import '../core/utils/validators.dart';
import '../features/pets/domain/pet.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

/// Longest breed / notes text.
const petBreedMaxLength = 40;
const petNotesMaxLength = 200;

void seedPets(MockBackend b) {
  final now = b.now;
  b.pets['flat_A_1204'] = [
    Pet(
      id: 'pet_1',
      name: 'Bruno',
      species: PetSpecies.dog,
      breed: 'Labrador',
      vaccinatedUntil: DateTime(now.year, now.month, now.day).add(const Duration(days: 120)),
      notes: 'Friendly, wears a red collar',
    ),
  ];
}

extension MockPets on MockBackend {
  List<Pet> petsOf(FlatRef flat) => List.unmodifiable(pets[flat.id] ?? const <Pet>[]);

  Pet addPet(FlatRef flat, PetDraft draft) {
    final list = pets.putIfAbsent(flat.id, () => []);
    if (list.length >= maxPetsPerFlat) {
      throw const ConflictException('A flat can register up to $maxPetsPerFlat pets.');
    }
    final pet = _build(nextId('pet'), draft);
    list.add(pet);
    return pet;
  }

  Pet updatePet(FlatRef flat, String petId, PetDraft draft) {
    final list = pets[flat.id] ?? <Pet>[];
    final index = list.indexWhere((p) => p.id == petId);
    if (index == -1) throw const NotFoundException('This pet was already removed.');
    return list[index] = _build(petId, draft);
  }

  void removePet(FlatRef flat, String petId) {
    final list = pets[flat.id] ?? <Pet>[];
    if (!list.any((p) => p.id == petId)) throw const NotFoundException('This pet was already removed.');
    list.removeWhere((p) => p.id == petId);
  }

  Pet _build(String id, PetDraft draft) {
    String? clean(String? text) => (text?.trim().isEmpty ?? true) ? null : text!.trim();
    final name = draft.name.trim();
    final breed = clean(draft.breed);
    final notes = clean(draft.notes);
    final until = draft.vaccinatedUntil;
    final errors = <String, String>{
      'name': ?Validators.text(name, field: 'Name', max: 30),
      if ((breed?.length ?? 0) > petBreedMaxLength) 'breed': 'Keep the breed under $petBreedMaxLength characters',
      if ((notes?.length ?? 0) > petNotesMaxLength) 'notes': 'Keep the notes under $petNotesMaxLength characters',
      if (until != null && (until.year < 2000 || until.isAfter(now.add(const Duration(days: 3 * 366)))))
        'vaccinatedUntil': 'Pick a date within the next 3 years',
    };
    if (errors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', errors);
    return Pet(
      id: id,
      name: name,
      species: draft.species,
      breed: breed,
      vaccinatedUntil: until == null ? null : DateTime(until.year, until.month, until.day),
      notes: notes,
    );
  }
}
