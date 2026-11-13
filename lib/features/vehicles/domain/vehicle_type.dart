/// Vehicle types supported by parking slots and rates (`CAR`, `BIKE`,
/// `SCOOTER`, `OTHER`).
enum VehicleType {
  car,
  bike,
  scooter,
  other;

  /// Two-wheelers share two-wheeler slots.
  bool get isTwoWheeler => this == bike || this == scooter;
}
