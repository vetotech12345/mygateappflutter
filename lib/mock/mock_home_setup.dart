// DEVELOPMENT ONLY. "Add Home" on the mock backend: the societies of the
// society directory, their towers and flats, and flat requests that the
// Demo tools card approves or rejects as the society office would.

import '../core/errors/app_exception.dart';
import '../features/auth/domain/app_user.dart';
import '../features/home_setup/domain/home_setup.dart';
import '../features/notifications/domain/app_notification.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

/// A request with the user who sent it.
class MockHomeRequest {
  MockHomeRequest(this.userId, this.request);

  final String userId;
  HomeRequest request;
}

extension MockHomeSetup on MockBackend {
  static const maxPending = 3;

  List<CountryOption> homeCountries() {
    final counts = <String, int>{};
    for (final society in societyDirectory.values) {
      final country = society.country ?? 'India';
      counts[country] = (counts[country] ?? 0) + 1;
    }
    return [for (final e in counts.entries) CountryOption(name: e.key, societies: e.value)];
  }

  List<CityOption> homeCities({String? country, String? query}) {
    final byCity = <String, CityOption>{};
    for (final society in societyDirectory.values) {
      final city = society.city;
      if (city == null) continue;
      if (country != null && (society.country ?? 'India').toLowerCase() != country.toLowerCase()) continue;
      final previous = byCity[city];
      byCity[city] = CityOption(name: city, state: society.state, societies: (previous?.societies ?? 0) + 1);
    }
    final q = query?.trim().toLowerCase() ?? '';
    final cities = byCity.values.where((c) => q.isEmpty || c.name.toLowerCase().contains(q)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return [
      for (final c in cities) CityOption(name: c.name, state: c.state, societies: c.societies, popular: q.isEmpty),
    ];
  }

  List<SocietyOption> homeSocieties({String? city, String? query}) {
    final q = query?.trim().toLowerCase() ?? '';
    return [
      for (final s in societyDirectory.values)
        if ((city == null || s.city?.toLowerCase() == city.toLowerCase()) &&
            (q.isEmpty || s.name.toLowerCase().contains(q) || (s.addressLine1?.toLowerCase().contains(q) ?? false)))
          SocietyOption(
            id: s.id,
            name: s.name,
            address: [s.addressLine1, s.addressLine2].whereType<String>().join(', '),
            city: s.city,
            state: s.state,
            pinCode: s.pinCode,
          ),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  List<BuildingOption> homeBuildings(String societyId) {
    final society = societyDirectory[societyId];
    if (society == null) throw const NotFoundException('This society does not exist.');
    return [for (final t in society.towers) BuildingOption(id: t.id, code: t.code, name: t.name)];
  }

  List<FlatOption> homeFlats(String buildingId, {String? query}) {
    final q = query?.trim().toLowerCase() ?? '';
    return [
      for (final f in _flatsOfBuilding(buildingId))
        if (q.isEmpty || f.number.toLowerCase().contains(q) || (f.wing?.toLowerCase().contains(q) ?? false))
          FlatOption(id: f.id, number: f.number, wing: f.wing, floor: (int.tryParse(f.number) ?? 0) ~/ 100, label: f.label),
    ];
  }

  List<HomeRequest> myHomes() {
    final user = requireUser();
    final requests = [for (final r in homeRequests) if (r.userId == user.id) r.request];
    final requestedFlats = requests.map((r) => r.flat.id).toSet();
    // Flats the office linked directly (the seeded demo residents) are listed as approved.
    final resident = user.resident;
    final linked = <HomeRequest>[
      if (resident != null)
        for (final flat in resident.flats)
          if (!requestedFlats.contains(flat.id))
            HomeRequest(
              id: 'home_${user.id}_${flat.id}',
              society: resident.society,
              flat: flat,
              building: 'Tower ${flat.tower}',
              status: HomeRequestStatus.active,
              isOwner: resident.occupancy == OccupancyType.owner,
              primary: flat == resident.primaryFlat,
              createdAt: now,
            ),
    ];
    int rank(HomeRequest r) => switch (r.status) {
          HomeRequestStatus.active => 0,
          HomeRequestStatus.pending => 1,
          HomeRequestStatus.rejected => 2,
        };
    return [...linked, ...requests]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  HomeRequest requestHome(NewHomeRequest request) {
    final user = requireUser();
    if (!user.isProfileComplete) throw const ValidationException('Add your name to your profile before adding a flat.');
    if (!request.relation.occupancyOptions.contains(request.occupancyStatus)) {
      throw const ValidationException('Only owners can say the flat is let out or empty.');
    }
    final mine = homeRequests.where((r) => r.userId == user.id).toList();
    final alreadyLinked = user.resident?.flats.any((f) => f.id == request.flatId) ?? false;
    if (alreadyLinked || mine.any((r) => r.request.flat.id == request.flatId && r.request.status != HomeRequestStatus.rejected)) {
      throw const ConflictException('You have already added this flat.');
    }
    if (mine.where((r) => r.request.isPending).length >= maxPending) {
      throw const ConflictException('You already have 3 flats waiting for approval. Cancel one to add another.');
    }
    final (society, building, flat) = _locateFlat(request.flatId);
    mine.where((r) => r.request.flat.id == request.flatId).forEach(homeRequests.remove);
    final created = HomeRequest(
      id: nextId('freq'),
      society: society,
      flat: flat,
      building: building,
      relation: request.relation,
      occupancyStatus: request.occupancyStatus,
      isOwner: request.relation == HomeRelation.owner || request.relation == HomeRelation.coOwner,
      status: HomeRequestStatus.pending,
      ownerName: request.relation == HomeRelation.tenant ? request.ownerName : null,
      ownerMobile: request.relation == HomeRelation.tenant ? request.ownerMobile : null,
      selfRequested: true,
      cancellable: true,
      documents: [
        for (final (i, upload) in request.documents.indexed) HomeDocument(id: 'doc_$i', name: upload.name),
      ],
      createdAt: now,
    );
    homeRequests.add(MockHomeRequest(user.id, created));
    return created;
  }

  void cancelHomeRequest(String id) {
    final user = requireUser();
    final index = homeRequests.indexWhere((r) => r.userId == user.id && r.request.id == id);
    if (index == -1) throw const NotFoundException('This request does not exist.');
    if (!homeRequests[index].request.isPending) {
      throw const ConflictException('Only a request that is still waiting for approval can be cancelled.');
    }
    homeRequests.removeAt(index);
  }

  /// Demo tools: the society office approves (or rejects) the signed-in
  /// user's waiting requests. Approval makes a newcomer a resident.
  int decideMyHomeRequests({required bool approve}) {
    final userId = sessionUserId;
    if (userId == null) return 0;
    var decided = 0;
    for (final entry in homeRequests.where((r) => r.userId == userId && r.request.isPending)) {
      final r = entry.request;
      entry.request = HomeRequest(
        id: r.id,
        society: r.society,
        flat: r.flat,
        building: r.building,
        relation: r.relation,
        occupancyStatus: r.occupancyStatus,
        isOwner: r.isOwner,
        status: approve ? HomeRequestStatus.active : HomeRequestStatus.rejected,
        rejectionReason: approve ? null : 'The office could not verify this request.',
        ownerName: r.ownerName,
        ownerMobile: r.ownerMobile,
        selfRequested: true,
        documents: r.documents,
        createdAt: r.createdAt,
        approvedAt: approve ? now : null,
      );
      if (approve) _linkFlat(userId, r);
      notify(
        userId,
        type: NotificationType.general,
        title: approve ? 'Residence approved' : 'Request not approved',
        body: approve
            ? 'You can now use the app for ${r.flat.label}.'
            : 'Your request for ${r.flat.label} was not approved. Reason: The office could not verify this request.',
        referenceId: r.id,
        referenceType: 'RESIDENCE',
      );
      decided++;
    }
    return decided;
  }

  void _linkFlat(String userId, HomeRequest request) {
    final account = accountById(userId);
    if (account == null) return;
    final user = account.user;
    final current = user.resident;
    final flats = [...?current?.flats, request.flat];
    account.user = AppUser(
      id: user.id,
      name: user.name,
      mobile: user.mobile,
      email: user.email,
      role: UserRole.resident,
      isActive: user.isActive,
      isProfileComplete: user.isProfileComplete,
      avatarUrl: user.avatarUrl,
      resident: ResidentProfile(
        society: current?.society ?? request.society,
        flats: flats,
        primaryFlat: current?.primaryFlat ?? request.flat,
        occupancy: current?.occupancy ?? (request.relation == HomeRelation.tenant ? OccupancyType.tenant : OccupancyType.owner),
      ),
      memberships: user.memberships,
      activeSocietyId: user.activeSocietyId ?? request.society.id,
    );
  }

  Iterable<FlatRef> _flatsOfBuilding(String buildingId) sync* {
    for (final society in societyDirectory.values) {
      for (final tower in society.towers) {
        if (tower.id != buildingId) continue;
        if (society.id == this.society.id) {
          yield* flats.where((f) => f.tower == tower.code);
          return;
        }
        final floors = (tower.floorCount ?? 4).clamp(1, 20);
        final wings = tower.wings.isEmpty ? <String?>[null] : tower.wings;
        for (final wing in wings) {
          for (var floor = 1; floor <= floors; floor++) {
            for (var unit = 1; unit <= 4; unit++) {
              final number = '${floor * 100 + unit}';
              yield FlatRef(id: 'mflat_${tower.id}_${wing ?? ''}_$number', tower: tower.code, number: number, wing: wing);
            }
          }
        }
        return;
      }
    }
    throw const NotFoundException('This building does not exist.');
  }

  (SocietyRef, String, FlatRef) _locateFlat(String flatId) {
    for (final society in societyDirectory.values) {
      for (final tower in society.towers) {
        for (final flat in _flatsOfBuilding(tower.id)) {
          if (flat.id == flatId) {
            return (SocietyRef(id: society.id, name: society.name, city: society.city), tower.name, flat);
          }
        }
      }
    }
    throw const NotFoundException('This flat does not exist.');
  }
}
