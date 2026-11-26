import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/pet.dart';

extension PetSpeciesUi on PetSpecies {
  IconData get icon => switch (this) {
        PetSpecies.dog || PetSpecies.cat => Icons.pets_rounded,
        PetSpecies.bird => Icons.flutter_dash_rounded,
        PetSpecies.rabbit => Icons.cruelty_free_outlined,
        PetSpecies.other => Icons.pets_outlined,
      };
}

extension PetUi on Pet {
  /// "Labrador · Dog"
  String get kind => [?breed, species.label].join(' · ');

  (String, StatusTone) vaccinationLabelAt(DateTime now) {
    final until = vaccinatedUntil;
    return switch (vaccinationAt(now)) {
      VaccinationState.unknown => ('Vaccination not added', StatusTone.neutral),
      VaccinationState.overdue => ('Vaccination overdue since ${Formatters.date(until!)}', StatusTone.danger),
      VaccinationState.dueSoon => ('Vaccination due ${Formatters.date(until!)}', StatusTone.warning),
      VaccinationState.valid => ('Vaccinated till ${Formatters.date(until!)}', StatusTone.success),
    };
  }
}
