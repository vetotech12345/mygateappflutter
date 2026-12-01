import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/home_setup_repository_impl.dart';
import '../data/mock_home_setup_repository.dart';
import '../domain/home_setup.dart';

final homeSetupRepositoryProvider = Provider<HomeSetupRepository>((ref) {
  return selectRepository<HomeSetupRepository>(
    ref,
    mock: MockHomeSetupRepository.new,
    real: () => HomeSetupRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

final homeCountriesProvider = FutureProvider.autoDispose<List<CountryOption>>(
  (ref) => ref.watch(homeSetupRepositoryProvider).getCountries(),
);

/// Cities of a country (null: every country).
final homeCitiesProvider = FutureProvider.autoDispose.family<List<CityOption>, String?>(
  (ref, country) => ref.watch(homeSetupRepositoryProvider).getCities(country: country),
);

/// Society search on Add Home.
final homeSocietiesProvider =
    FutureProvider.autoDispose.family<List<SocietyOption>, ({String? country, String? city, String query})>(
  (ref, args) => ref
      .watch(homeSetupRepositoryProvider)
      .getSocieties(country: args.country, city: args.city, query: args.query.trim().isEmpty ? null : args.query.trim()),
);

final homeBuildingsProvider = FutureProvider.autoDispose.family<List<BuildingOption>, String>(
  (ref, societyId) => ref.watch(homeSetupRepositoryProvider).getBuildings(societyId),
);

final homeFlatsProvider = FutureProvider.autoDispose.family<List<FlatOption>, String>(
  (ref, buildingId) => ref.watch(homeSetupRepositoryProvider).getFlats(buildingId),
);

/// The user's flats and requests (My homes / Manage Flats).
final myHomesProvider = FutureProvider.autoDispose<List<HomeRequest>>((ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(currentUserProvider.select((u) => u?.id));
  return ref.watch(homeSetupRepositoryProvider).getMyHomes();
});

/// The Add Home form, step by step as in the screens: country → city →
/// society → building → flat → owner or tenant → occupancy → documents.
@immutable
class AddHomeForm {
  const AddHomeForm({
    this.country = 'India',
    this.city,
    this.society,
    this.building,
    this.flat,
    this.side,
    this.relation,
    this.occupancyStatus,
    this.documents = const [],
    this.ownerName = '',
    this.ownerMobile = '',
  });

  final String? country;
  final String? city;
  final SocietyOption? society;
  final BuildingOption? building;
  final FlatOption? flat;

  /// The Owner / Tenant buttons; [relation] narrows "Owner" down.
  final HomeSide? side;
  final HomeRelation? relation;
  final HomeOccupancyStatus? occupancyStatus;
  final List<HomeUpload> documents;
  final String ownerName;
  final String ownerMobile;

  bool get canSubmit => flat != null && relation != null && occupancyStatus != null;

  AddHomeForm copyWith({
    String? country,
    String? city,
    SocietyOption? society,
    BuildingOption? building,
    FlatOption? flat,
    HomeSide? side,
    HomeRelation? relation,
    HomeOccupancyStatus? occupancyStatus,
    List<HomeUpload>? documents,
    String? ownerName,
    String? ownerMobile,
  }) =>
      AddHomeForm(
        country: country ?? this.country,
        city: city ?? this.city,
        society: society ?? this.society,
        building: building ?? this.building,
        flat: flat ?? this.flat,
        side: side ?? this.side,
        relation: relation ?? this.relation,
        occupancyStatus: occupancyStatus ?? this.occupancyStatus,
        documents: documents ?? this.documents,
        ownerName: ownerName ?? this.ownerName,
        ownerMobile: ownerMobile ?? this.ownerMobile,
      );

  NewHomeRequest toRequest() => NewHomeRequest(
        flatId: flat!.id,
        relation: relation!,
        occupancyStatus: occupancyStatus!,
        ownerName: relation == HomeRelation.tenant ? ownerName : null,
        ownerMobile: relation == HomeRelation.tenant ? ownerMobile : null,
        documents: documents,
      );
}

enum HomeSide { owner, tenant }

class AddHomeController extends Notifier<AddHomeForm> {
  static const maxDocuments = 3;

  @override
  AddHomeForm build() => const AddHomeForm();

  /// Choosing an earlier step clears the steps after it.
  void selectCountry(String country) {
    if (country == state.country) return;
    state = AddHomeForm(country: country);
  }

  void selectCity(String city) {
    if (city == state.city) return;
    state = AddHomeForm(country: state.country, city: city);
  }

  void selectSociety(SocietyOption society) {
    if (society.id == state.society?.id) return;
    state = AddHomeForm(country: state.country, city: state.city ?? society.city, society: society);
  }

  void selectFlat(BuildingOption building, FlatOption flat) {
    state = AddHomeForm(
      country: state.country,
      city: state.city,
      society: state.society,
      building: building,
      flat: flat,
    );
  }

  /// Back to the building list (the Building field was tapped).
  void clearBuilding() {
    state = AddHomeForm(country: state.country, city: state.city, society: state.society);
  }

  void selectSide(HomeSide side) {
    state = AddHomeForm(
      country: state.country,
      city: state.city,
      society: state.society,
      building: state.building,
      flat: state.flat,
      side: side,
      relation: side == HomeSide.tenant ? HomeRelation.tenant : null,
    );
  }

  void selectRelation(HomeRelation relation) {
    final keepStatus = state.occupancyStatus != null && relation.occupancyOptions.contains(state.occupancyStatus);
    state = AddHomeForm(
      country: state.country,
      city: state.city,
      society: state.society,
      building: state.building,
      flat: state.flat,
      side: relation == HomeRelation.tenant ? HomeSide.tenant : HomeSide.owner,
      relation: relation,
      occupancyStatus: keepStatus ? state.occupancyStatus : null,
      documents: state.documents,
      ownerName: state.ownerName,
      ownerMobile: state.ownerMobile,
    );
  }

  void selectOccupancy(HomeOccupancyStatus status) => state = state.copyWith(occupancyStatus: status);

  void addDocument(HomeUpload document) {
    if (state.documents.length >= maxDocuments) return;
    state = state.copyWith(documents: [...state.documents, document]);
  }

  void removeDocument(HomeUpload document) =>
      state = state.copyWith(documents: [for (final d in state.documents) if (!identical(d, document)) d]);

  void setOwnerName(String value) => state = state.copyWith(ownerName: value);

  void setOwnerMobile(String value) => state = state.copyWith(ownerMobile: value);

  void reset() => state = const AddHomeForm();
}

final addHomeFormProvider = NotifierProvider.autoDispose<AddHomeController, AddHomeForm>(AddHomeController.new);

class HomeSetupActions {
  HomeSetupActions(this._ref);

  final Ref _ref;

  HomeSetupRepository get _repository => _ref.read(homeSetupRepositoryProvider);

  Future<HomeRequest> request(NewHomeRequest request) async {
    final created = await _repository.requestHome(request);
    _ref.invalidate(myHomesProvider);
    // The society membership is now pending; the profile reflects it.
    await _ref.read(authControllerProvider.notifier).refreshUser();
    return created;
  }

  Future<void> cancel(String id) async {
    await _repository.cancelRequest(id);
    _ref.invalidate(myHomesProvider);
    await _ref.read(authControllerProvider.notifier).refreshUser();
  }

  /// Re-reads the flats and the profile (pull to refresh, or a decision push).
  Future<void> refresh() async {
    _ref.invalidate(myHomesProvider);
    await _ref.read(authControllerProvider.notifier).refreshUser();
  }

  Future<void> sendTestNotification() => _repository.sendTestNotification();
}

final homeSetupActionsProvider = Provider<HomeSetupActions>(HomeSetupActions.new);
