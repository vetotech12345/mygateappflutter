import 'package:flutter/foundation.dart';

import '../../l10n/l10n.dart';
import '../../core/utils/json_reader.dart';

@immutable
class SocietyRef {
  const SocietyRef({required this.id, required this.name, this.city});

  factory SocietyRef.fromJson(Map<String, dynamic> json) =>
      SocietyRef(id: json.reqString('id'), name: json.reqString('name'), city: json.optString('city'));

  final String id;
  final String name;
  final String? city;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'city': city};
}

@immutable
class FlatRef {
  const FlatRef({required this.id, required this.tower, required this.number, this.wing});

  factory FlatRef.fromJson(Map<String, dynamic> json) => FlatRef(
        id: json.reqString('id'),
        tower: json.reqString('tower'),
        number: json.reqString('number'),
        wing: json.optString('wing'),
      );

  final String id;

  /// Tower / wing name, e.g. "A".
  final String tower;

  /// Flat number within the tower, e.g. "1204".
  final String number;

  /// Optional wing inside the tower, e.g. "East" (sent by the backend).
  final String? wing;

  /// "A-1204", or "A-East-1204" when the tower has wings (same as the backend).
  String get label => wing == null ? '$tower-$number' : '$tower-$wing-$number';

  String get towerLabel => CurrentStrings.value.towerLabel(tower);

  /// "Tower A, Flat 1204" in the app language.
  String get towerAndNumber => CurrentStrings.value.towerFlatValue(tower, number);

  Map<String, dynamic> toJson() => {'id': id, 'tower': tower, 'number': number, if (wing != null) 'wing': wing};

  @override
  bool operator ==(Object other) => other is FlatRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

enum MembershipStatus { active, pending, inactive }

/// One society the user belongs to, from `memberships[]` in `/users/me`.
@immutable
class SocietyMembership {
  const SocietyMembership({
    required this.societyId,
    required this.societyName,
    required this.roleCode,
    required this.status,
  });

  factory SocietyMembership.fromJson(Map<String, dynamic> json) => SocietyMembership(
        societyId: json.reqString('societyId'),
        societyName: json.optString('societyName') ?? 'Society',
        roleCode: (json.optString('role') ?? 'UNKNOWN').toUpperCase(),
        status: enumFromWire(MembershipStatus.values, json.optString('status'), MembershipStatus.active),
      );

  final String societyId;
  final String societyName;

  /// Backend role in that society: `RESIDENT`, `GUARD`, `SOCIETY_ADMIN`...
  final String roleCode;
  final MembershipStatus status;

  bool get isActive => status == MembershipStatus.active;

  /// Roles the mobile app supports. Admin-only memberships belong to the web
  /// dashboard.
  bool get isSupportedInApp => roleCode == 'RESIDENT' || roleCode == 'GUARD';

  String get roleLabel => switch (roleCode) {
        'RESIDENT' => 'Resident',
        'GUARD' => 'Security staff',
        'SOCIETY_ADMIN' => 'Society admin',
        _ => lookupRoleLabel(roleCode),
      };

  Map<String, dynamic> toJson() => {
        'societyId': societyId,
        'societyName': societyName,
        'role': roleCode,
        'status': enumToWire(status),
      };

  @override
  bool operator ==(Object other) =>
      other is SocietyMembership && other.societyId == societyId && other.roleCode == roleCode && other.status == status;

  @override
  int get hashCode => Object.hash(societyId, roleCode, status);
}

/// "SUPER_ADMIN" -> "Super admin".
String lookupRoleLabel(String code) {
  final words = code.toLowerCase().split('_').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return code;
  final text = words.join(' ');
  return text[0].toUpperCase() + text.substring(1);
}

@immutable
class GateRef {
  const GateRef({required this.id, required this.name});

  factory GateRef.fromJson(Map<String, dynamic> json) => GateRef(id: json.reqString('id'), name: json.reqString('name'));

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) => other is GateRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
