import '../../../mock/mock_backend.dart';
import '../../../mock/mock_home_setup.dart';
import '../../notifications/domain/app_notification.dart';
import '../domain/home_setup.dart';

/// DEVELOPMENT ONLY. Add Home on the mock backend; approve or reject the
/// requests from Profile → Demo tools.
class MockHomeSetupRepository implements HomeSetupRepository {
  MockHomeSetupRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<List<CountryOption>> getCountries() async {
    await _backend.simulateLatency();
    return _backend.homeCountries();
  }

  @override
  Future<List<CityOption>> getCities({String? country, String? query}) async {
    await _backend.simulateLatency();
    return _backend.homeCities(country: country, query: query);
  }

  @override
  Future<List<SocietyOption>> getSocieties({String? country, String? city, String? query}) async {
    await _backend.simulateLatency();
    return _backend.homeSocieties(city: city, query: query);
  }

  @override
  Future<List<BuildingOption>> getBuildings(String societyId) async {
    await _backend.simulateLatency();
    return _backend.homeBuildings(societyId);
  }

  @override
  Future<List<FlatOption>> getFlats(String buildingId, {String? query}) async {
    await _backend.simulateLatency();
    return _backend.homeFlats(buildingId, query: query);
  }

  @override
  Future<List<HomeRequest>> getMyHomes() async {
    await _backend.simulateLatency();
    return _backend.myHomes();
  }

  @override
  Future<HomeRequest> requestHome(NewHomeRequest request) async {
    await _backend.simulateLatency();
    return _backend.requestHome(request);
  }

  @override
  Future<void> cancelRequest(String id) async {
    await _backend.simulateLatency();
    _backend.cancelHomeRequest(id);
  }

  @override
  Future<void> sendTestNotification() async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    _backend.notify(
      user.id,
      type: NotificationType.general,
      title: 'Test notification',
      body: 'Notifications are working on this phone.',
      force: true,
    );
  }
}
