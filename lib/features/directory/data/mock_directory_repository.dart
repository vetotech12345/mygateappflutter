import '../../../mock/mock_backend.dart';
import '../../../mock/mock_directory.dart';
import '../../../shared/models/paginated.dart';
import '../domain/directory.dart';

/// DEVELOPMENT ONLY. The directory is for residents only.
class MockDirectoryRepository implements DirectoryRepository {
  MockDirectoryRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<List<SocietyContact>> getContacts() async {
    await _backend.simulateLatency();
    _backend.requireResident();
    return _backend.societyContacts();
  }

  @override
  Future<Paginated<DirectoryEntry>> getResidents({String? query, int page = 0, int size = 50}) async {
    await _backend.simulateLatency();
    _backend.requireResident();
    return Paginated.slice(_backend.directoryEntries(query: query), page: page, pageSize: size);
  }

  @override
  Future<bool> getShowMyNumber() async {
    await _backend.simulateLatency();
    return _backend.directoryShowMobile[_backend.requireResident().id] ?? false;
  }

  @override
  Future<bool> setShowMyNumber(bool show) async {
    await _backend.simulateLatency();
    _backend.directoryShowMobile[_backend.requireResident().id] = show;
    return show;
  }
}
