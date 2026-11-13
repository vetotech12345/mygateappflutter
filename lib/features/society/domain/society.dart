import 'package:flutter/foundation.dart';

import '../../auth/domain/app_user.dart';

@immutable
class TowerSummary {
  const TowerSummary({required this.id, required this.code, required this.name, this.floorCount, this.wings = const []});

  final String id;
  final String code;
  final String name;
  final int? floorCount;
  final List<String> wings;
}

/// Society details shown to residents and guards. Managed by the society
/// administration; read-only in the app.
@immutable
class SocietyProfile {
  const SocietyProfile({
    required this.id,
    required this.name,
    this.code,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pinCode,
    this.country,
    this.contactPhone,
    this.contactEmail,
    this.officeHours,
    this.towers = const [],
  });

  final String id;
  final String? code;
  final String name;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pinCode;
  final String? country;
  final String? contactPhone;
  final String? contactEmail;
  final String? officeHours;
  final List<TowerSummary> towers;

  /// Multi-line postal address, or `null` when none is published.
  String? get fullAddress {
    final cityLine = [city, state].whereType<String>().where((p) => p.isNotEmpty).join(', ');
    final lines = [
      addressLine1,
      addressLine2,
      [cityLine, pinCode].whereType<String>().where((p) => p.isNotEmpty).join(' – '),
      country,
    ].whereType<String>().where((line) => line.trim().isNotEmpty).toList();
    return lines.isEmpty ? null : lines.join('\n');
  }
}

/// Full flat record (`GET /flats/{id}`): adds tower name, wing, floor, type
/// and area to the [FlatRef] embedded in the user profile.
@immutable
class FlatDetails {
  const FlatDetails({
    required this.id,
    required this.towerCode,
    required this.number,
    required this.label,
    this.towerName,
    this.wing,
    this.floor,
    this.flatType,
    this.areaSqft,
    this.isActive = true,
  });

  final String id;
  final String towerCode;
  final String? towerName;
  final String? wing;
  final int? floor;
  final String number;
  final String label;
  final String? flatType;
  final int? areaSqft;
  final bool isActive;

  /// "Ground floor", "Floor 12", "Basement 1".
  String? get floorLabel {
    final value = floor;
    if (value == null) return null;
    if (value == 0) return 'Ground floor';
    if (value < 0) return 'Basement ${-value}';
    return 'Floor $value';
  }
}

abstract interface class SocietyRepository {
  /// Address, contacts and towers of the active society.
  Future<SocietyProfile> getMySociety();

  /// Details of one of the caller's flats.
  Future<FlatDetails> getFlatDetails(String flatId);

  /// Re-reads the signed-in user in [societyId]'s context. The backend
  /// validates the membership; the returned user's `activeSocietyId` says
  /// which society it actually used.
  Future<AppUser> loadUserInSociety(String societyId);
}
