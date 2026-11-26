import 'package:flutter/foundation.dart';

/// Most pets one flat can register.
const maxPetsPerFlat = 6;

/// A vaccination ending within this time shows as "due soon".
const petVaccinationReminder = Duration(days: 30);

enum PetSpecies {
  dog('Dog'),
  cat('Cat'),
  bird('Bird'),
  rabbit('Rabbit'),
  other('Other');

  const PetSpecies(this.label);

  final String label;
}

enum VaccinationState { unknown, valid, dueSoon, overdue }

/// A pet registered to a flat, so security can recognise it and the
/// society can keep vaccination records.
@immutable
class Pet {
  const Pet({required this.id, required this.name, required this.species, this.breed, this.vaccinatedUntil, this.notes});

  final String id;
  final String name;
  final PetSpecies species;
  final String? breed;

  /// Last day the anti-rabies vaccination is valid (date only).
  final DateTime? vaccinatedUntil;

  /// e.g. "Friendly, wears a red collar".
  final String? notes;

  VaccinationState vaccinationAt(DateTime now) {
    final until = vaccinatedUntil;
    if (until == null) return VaccinationState.unknown;
    final today = DateTime(now.year, now.month, now.day);
    if (until.isBefore(today)) return VaccinationState.overdue;
    if (until.isBefore(today.add(petVaccinationReminder))) return VaccinationState.dueSoon;
    return VaccinationState.valid;
  }
}

@immutable
class PetDraft {
  const PetDraft({required this.name, required this.species, this.breed, this.vaccinatedUntil, this.notes});

  final String name;
  final PetSpecies species;
  final String? breed;
  final DateTime? vaccinatedUntil;
  final String? notes;
}

abstract interface class PetRepository {
  Future<List<Pet>> getPets(String flatId);
  Future<Pet> add(String flatId, PetDraft draft);
  Future<Pet> update(String flatId, String petId, PetDraft draft);
  Future<void> remove(String flatId, String petId);
}
