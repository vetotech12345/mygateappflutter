// DEVELOPMENT ONLY. Society contacts and the residents directory of the mock
// backend. Mobile numbers are shown only for residents who opted in.

import '../features/auth/domain/app_user.dart';
import '../features/directory/domain/directory.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

/// Neighbours without demo accounts: (flat id, name, mobile, shares number).
const _neighbours = [
  ('flat_A_101', 'Sunil Deshpande', '9822100101', true),
  ('flat_A_603', 'Farah Khan', '9822100603', false),
  ('flat_A_902', 'Gaurav Patil', '9822100902', true),
  ('flat_B_402', 'Sanjay Kulkarni', '9823456701', true),
  ('flat_B_904', 'Rahul Sharma', '9822334455', false),
  ('flat_B_1201', 'Lakshmi Iyer', '9822101201', true),
  ('flat_C_201', 'Neha Kulkarni', '9822001144', false),
  ('flat_C_302', 'Vikas Rao', '9876500009', false),
  ('flat_C_701', 'Arjun Nair', '9822100701', true),
  ('flat_C_1101', 'Kavya Menon', '9845012345', true),
];

extension MockDirectory on MockBackend {
  List<SocietyContact> societyContacts() {
    final office = societyDirectory[society.id]?.contactPhone ?? '+91 20 4000 1234';
    return [
      SocietyContact(id: 'ct_gate_main', name: '${mainGate.name} security', role: 'Open 24 hours', phone: '+91 20 4000 1250', category: ContactCategory.security),
      SocietyContact(id: 'ct_gate_service', name: '${serviceGate.name} security', role: '7 AM – 10 PM', phone: '+91 20 4000 1251', category: ContactCategory.security),
      const SocietyContact(id: 'ct_112', name: 'National emergency', role: 'Police, fire and ambulance', phone: '112', category: ContactCategory.emergency),
      const SocietyContact(id: 'ct_108', name: 'Ambulance', role: 'Medical emergency', phone: '108', category: ContactCategory.emergency),
      const SocietyContact(id: 'ct_101', name: 'Fire brigade', role: 'Fire emergency', phone: '101', category: ContactCategory.emergency),
      const SocietyContact(id: 'ct_100', name: 'Police', role: 'Police control room', phone: '100', category: ContactCategory.emergency),
      const SocietyContact(id: 'ct_1091', name: "Women's helpline", role: '24 hours', phone: '1091', category: ContactCategory.emergency),
      SocietyContact(id: 'ct_office', name: 'Society office', role: 'Mon–Sat, 9 AM – 6 PM', phone: office, category: ContactCategory.office),
      const SocietyContact(id: 'ct_facility', name: 'Prakash Shinde', role: 'Facility manager', phone: '9822011122', category: ContactCategory.office),
      const SocietyContact(id: 'ct_chair', name: 'Dr. Anand Kulkarni', role: 'Chairperson', phone: '9822077788', category: ContactCategory.committee),
      const SocietyContact(id: 'ct_secretary', name: 'Meera Joshi', role: 'Secretary', phone: '9822033344', category: ContactCategory.committee),
      const SocietyContact(id: 'ct_treasurer', name: 'Vivek Rao', role: 'Treasurer', phone: '9822055566', category: ContactCategory.committee),
    ];
  }

  /// Resident accounts of [society] plus seeded neighbours, by tower, flat
  /// and name.
  List<DirectoryEntry> directoryEntries({String? query}) {
    final entries = <DirectoryEntry>[
      for (final account in accounts)
        if (account.user.role == UserRole.resident && account.user.isActive && account.user.name.trim().isNotEmpty)
          for (final flat in account.user.resident!.flats.where(flats.contains))
            DirectoryEntry(
              userId: account.user.id,
              name: account.user.displayName,
              flat: flat,
              mobile: (directoryShowMobile[account.user.id] ?? false) ? account.user.mobile : null,
            ),
      for (final (flatId, name, mobile, shares) in _neighbours)
        DirectoryEntry(name: name, flat: flats.firstWhere((f) => f.id == flatId), mobile: shares ? mobile : null),
    ];
    final q = query?.trim().toLowerCase() ?? '';
    final filtered = q.isEmpty
        ? entries
        : entries.where((e) => e.name.toLowerCase().contains(q) || e.flat.label.toLowerCase().contains(q)).toList();
    int flatNumber(FlatRef f) => int.tryParse(f.number) ?? 0;
    return filtered
      ..sort((a, b) {
        final byTower = a.flat.tower.compareTo(b.flat.tower);
        if (byTower != 0) return byTower;
        final byFlat = flatNumber(a.flat).compareTo(flatNumber(b.flat));
        return byFlat != 0 ? byFlat : a.name.compareTo(b.name);
      });
  }
}
