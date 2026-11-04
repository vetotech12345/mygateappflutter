import '../../../mock/mock_backend.dart';
import '../../models/society_refs.dart';
import 'reference_data.dart';

/// DEVELOPMENT ONLY.
class MockReferenceDataRepository implements ReferenceDataRepository {
  MockReferenceDataRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<ReferenceData> getReferenceData() async => _backend.referenceData;

  @override
  Future<List<FlatRef>> getSocietyFlats() async {
    await _backend.simulateLatency();
    _backend.requireUser();
    return List.unmodifiable(_backend.flats);
  }
}
