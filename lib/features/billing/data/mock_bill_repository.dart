import '../../../mock/mock_backend.dart';
import '../../../mock/mock_billing.dart';
import '../../../shared/models/paginated.dart';
import '../domain/maintenance_bill.dart';

/// DEVELOPMENT ONLY. Bills are for residents.
class MockBillRepository implements BillRepository {
  MockBillRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<BillSummary> getSummary() async {
    await _backend.simulateLatency();
    return _backend.billSummaryFor(_backend.requireResident());
  }

  @override
  Future<Paginated<MaintenanceBill>> getBills({required BillScope scope, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    return Paginated.slice(_backend.billsFor(_backend.requireResident(), scope), page: page, pageSize: size);
  }

  @override
  Future<MaintenanceBill> getBill(String id) async {
    await _backend.simulateLatency();
    return _backend.billFor(_backend.requireResident(), id);
  }
}
