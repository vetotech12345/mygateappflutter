import '../../../core/utils/json_reader.dart';
import '../domain/pet.dart';

/// ```json
/// { "id": "pet_1", "name": "Bruno", "species": "DOG", "breed": "Labrador",
///   "vaccinatedUntil": "2027-03-12", "notes": "Friendly, red collar" }
/// ```
abstract final class PetDto {
  static Pet fromJson(Map<String, dynamic> json) {
    final until = json.optString('vaccinatedUntil');
    final parsed = until == null ? null : DateTime.tryParse(until);
    return Pet(
      id: json.reqString('id'),
      name: json.reqString('name'),
      species: enumFromWire(PetSpecies.values, json.optString('species'), PetSpecies.other),
      breed: json.optString('breed'),
      // A date without a time: keep the calendar day whatever the time zone.
      vaccinatedUntil: parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day),
      notes: json.optString('notes'),
    );
  }

  static Map<String, dynamic> toJson(PetDraft draft) {
    final until = draft.vaccinatedUntil;
    String two(int n) => n.toString().padLeft(2, '0');
    String? text(String? value) => (value?.trim().isEmpty ?? true) ? null : value!.trim();
    return {
      'name': draft.name.trim(),
      'species': enumToWire(draft.species),
      'breed': text(draft.breed),
      'vaccinatedUntil': until == null ? null : '${until.year}-${two(until.month)}-${two(until.day)}',
      'notes': text(draft.notes),
    };
  }
}
