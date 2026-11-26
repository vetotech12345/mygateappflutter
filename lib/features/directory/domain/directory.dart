import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';

enum ContactCategory {
  security('Security'),
  emergency('Emergency'),
  office('Society office'),
  committee('Managing committee');

  const ContactCategory(this.label);

  final String label;
}

/// A number published by the society (gates, office, committee) or a public
/// emergency line.
@immutable
class SocietyContact {
  const SocietyContact({required this.id, required this.name, required this.role, required this.phone, required this.category});

  final String id;
  final String name;

  /// e.g. "Secretary", "Main Gate".
  final String role;
  final String phone;
  final ContactCategory category;
}

/// One resident in the society directory. [mobile] is `null` unless that
/// resident chose to share it.
@immutable
class DirectoryEntry {
  const DirectoryEntry({required this.name, required this.flat, this.userId, this.mobile});

  final String? userId;
  final String name;
  final FlatRef flat;
  final String? mobile;
}

abstract interface class DirectoryRepository {
  Future<List<SocietyContact>> getContacts();

  /// Residents of the society, by tower and flat. [query] matches the name
  /// or the flat.
  Future<Paginated<DirectoryEntry>> getResidents({String? query, int page = 0, int size = 50});

  /// Whether the caller's number is shown to other residents.
  Future<bool> getShowMyNumber();
  Future<bool> setShowMyNumber(bool show);
}
