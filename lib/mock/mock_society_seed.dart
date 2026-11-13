// DEVELOPMENT ONLY. Society profiles, memberships and flat details for the
// mock backend: the demo resident belongs to two active societies and has a
// pending membership in a third, so society switching can be tried.

import '../features/auth/domain/app_user.dart';
import '../features/society/domain/society.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

const lakeviewSociety = SocietyRef(id: 'soc_lakeview', name: 'Lakeview Towers', city: 'Bengaluru');
const palmMeadowsSociety = SocietyRef(id: 'soc_palm', name: 'Palm Meadows', city: 'Hyderabad');

/// The demo resident's flat in Lakeview Towers (tower with wings).
const lakeviewFlat = FlatRef(id: 'flat_LV_T1N_0802', tower: 'T1', wing: 'North', number: '0802');

void seedSocietyData(MockBackend b) {
  // ---------------------------------------------------------------- profiles
  b.societyDirectory.addAll({
    b.society.id: SocietyProfile(
      id: b.society.id,
      code: 'GREENWOOD',
      name: b.society.name,
      addressLine1: 'Survey No. 42, Baner Road',
      addressLine2: 'Near Balewadi Phata',
      city: 'Pune',
      state: 'Maharashtra',
      pinCode: '411045',
      country: 'India',
      contactPhone: '+91 20 4000 1234',
      contactEmail: 'office@greenwood.example',
      officeHours: 'Mon–Sat, 9:00 AM – 6:00 PM',
      towers: const [
        TowerSummary(id: 'twr_gw_A', code: 'A', name: 'Tower A', floorCount: 14),
        TowerSummary(id: 'twr_gw_B', code: 'B', name: 'Tower B', floorCount: 14),
        TowerSummary(id: 'twr_gw_C', code: 'C', name: 'Tower C', floorCount: 14),
      ],
    ),
    lakeviewSociety.id: const SocietyProfile(
      id: 'soc_lakeview',
      code: 'LAKEVIEW',
      name: 'Lakeview Towers',
      addressLine1: '12 Lake Road, Bellandur',
      city: 'Bengaluru',
      state: 'Karnataka',
      pinCode: '560103',
      country: 'India',
      contactPhone: '+91 80 4100 5678',
      contactEmail: 'help@lakeview.example',
      officeHours: 'Daily, 10:00 AM – 7:00 PM',
      towers: [
        TowerSummary(id: 'twr_lv_T1', code: 'T1', name: 'Tower 1', floorCount: 18, wings: ['North', 'South']),
        TowerSummary(id: 'twr_lv_T2', code: 'T2', name: 'Tower 2', floorCount: 16),
      ],
    ),
    palmMeadowsSociety.id: const SocietyProfile(
      id: 'soc_palm',
      code: 'PALM',
      name: 'Palm Meadows',
      addressLine1: 'Road No. 7, Kondapur',
      city: 'Hyderabad',
      state: 'Telangana',
      pinCode: '500084',
      country: 'India',
    ),
  });

  // ------------------------------------------------------------ flat details
  for (final flat in b.flats) {
    final number = int.tryParse(flat.number) ?? 0;
    final unit = number % 100;
    final large = unit == 1 || unit == 4;
    b.flatDetails[flat.id] = FlatDetails(
      id: flat.id,
      towerCode: flat.tower,
      towerName: 'Tower ${flat.tower}',
      floor: number ~/ 100,
      number: flat.number,
      label: flat.label,
      flatType: large ? '3 BHK' : '2 BHK',
      areaSqft: large ? 1450 : 1080,
    );
  }
  b.extraFlats.add(lakeviewFlat);
  b.flatDetails[lakeviewFlat.id] = const FlatDetails(
    id: 'flat_LV_T1N_0802',
    towerCode: 'T1',
    towerName: 'Tower 1',
    wing: 'North',
    floor: 8,
    number: '0802',
    label: 'T1-North-0802',
    flatType: '3 BHK',
    areaSqft: 1610,
  );

  // ------------------------------------------------------------- memberships
  for (final account in b.accounts) {
    final user = account.user;
    final society = user.society ?? b.society;
    final memberships = [
      SocietyMembership(
        societyId: society.id,
        societyName: society.name,
        roleCode: user.role == UserRole.guard ? 'GUARD' : 'RESIDENT',
        status: MembershipStatus.active,
      ),
      if (user.id == 'usr_res_aarav') ...[
        SocietyMembership(
          societyId: lakeviewSociety.id,
          societyName: lakeviewSociety.name,
          roleCode: 'RESIDENT',
          status: MembershipStatus.active,
        ),
        SocietyMembership(
          societyId: palmMeadowsSociety.id,
          societyName: palmMeadowsSociety.name,
          roleCode: 'RESIDENT',
          status: MembershipStatus.pending,
        ),
      ],
    ];
    account.user = user.copyWith(memberships: memberships, activeSocietyId: society.id);
  }

  // The same person seen from each society (what /users/me returns with the
  // matching X-Society-Id).
  final aarav = b.accountById('usr_res_aarav')!.user;
  b.userSocietyProfiles[aarav.id] = {
    b.society.id: aarav,
    lakeviewSociety.id: AppUser(
      id: aarav.id,
      name: aarav.name,
      mobile: aarav.mobile,
      email: aarav.email,
      role: UserRole.resident,
      memberships: aarav.memberships,
      activeSocietyId: lakeviewSociety.id,
      resident: const ResidentProfile(
        society: lakeviewSociety,
        flats: [lakeviewFlat],
        primaryFlat: lakeviewFlat,
        occupancy: OccupancyType.owner,
      ),
    ),
  };
}
