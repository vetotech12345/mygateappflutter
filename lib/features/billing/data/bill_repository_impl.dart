import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../parking/data/parking_json.dart';
import '../domain/maintenance_bill.dart';

/// Wire format (see docs/AMENITY_BILLING_API.md).
///
/// Bill:
/// ```json
/// { "id": "bill_1", "billNumber": "GR/2026-11/A-1204", "flat": { ... }, "period": "2026-11-01",
///   "issuedAt": "...", "dueDate": "2026-11-15",
///   "lines": [ { "label": "Maintenance", "amount": { "amount": "3750.00", "currency": "INR" } } ],
///   "total": { "amount": "4250.00", "currency": "INR" }, "paid": { "amount": "0.00", "currency": "INR" },
///   "status": "UNPAID", "note": null,
///   "payments": [ { "id": "pay_1", "amount": { ... }, "paidAt": "...", "method": "UPI", "reference": "4321..." } ] }
/// ```
/// Summary (`GET /maintenance-bills/summary`):
/// `{ "outstanding": { "amount": "4250.00", "currency": "INR" }, "overdueCount": 1, "nextDueDate": "2026-12-15" }`
abstract final class BillDto {
  static MaintenanceBill fromJson(Map<String, dynamic> json) => MaintenanceBill(
        id: json.reqString('id'),
        billNumber: json.optString('billNumber') ?? json.reqString('id'),
        flat: FlatRef.fromJson(json.reqObject('flat')),
        period: json.reqDate('period'),
        issuedAt: json.reqDate('issuedAt'),
        dueDate: json.reqDate('dueDate'),
        lines: json
            .objectList('lines')
            .map((l) => BillLine(label: l.reqString('label'), amount: l.moneyOrZero('amount')))
            .toList(),
        total: json.moneyOrZero('total'),
        paid: json.moneyOrZero('paid'),
        status: enumFromWire(BillStatus.values, json.optString('status'), BillStatus.unpaid),
        payments: json
            .objectList('payments')
            .map((p) => BillPayment(
                  id: p.reqString('id'),
                  amount: p.moneyOrZero('amount'),
                  paidAt: p.reqDate('paidAt'),
                  method: enumFromWire(BillPaymentMethod.values, p.optString('method'), BillPaymentMethod.cash),
                  reference: p.optString('reference'),
                ))
            .toList(),
        note: json.optString('note'),
      );

  static BillSummary summaryFromJson(Map<String, dynamic> json) => BillSummary(
        outstanding: json.moneyOrZero('outstanding'),
        overdueCount: json.intOr('overdueCount', 0),
        nextDueDate: json.optDate('nextDueDate'),
      );
}

class BillRepositoryImpl implements BillRepository {
  BillRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<BillSummary> getSummary() async => BillDto.summaryFromJson(await _api.getJson(ApiEndpoints.maintenanceBillSummary));

  @override
  Future<Paginated<MaintenanceBill>> getBills({required BillScope scope, int page = 0, int size = 20}) async {
    final json = await _api.getJson(ApiEndpoints.maintenanceBills, query: {'scope': enumToWire(scope), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, BillDto.fromJson);
  }

  @override
  Future<MaintenanceBill> getBill(String id) async => BillDto.fromJson(await _api.getJson(ApiEndpoints.maintenanceBill(id)));
}

/// Live builds whose server has no billing API yet (`BILLING_API` not set).
class UnavailableBillRepository implements BillRepository {
  const UnavailableBillRepository();

  static Never _unavailable() => throw const FeatureUnavailableException();

  @override
  Future<BillSummary> getSummary() async => _unavailable();

  @override
  Future<Paginated<MaintenanceBill>> getBills({required BillScope scope, int page = 0, int size = 20}) async => _unavailable();

  @override
  Future<MaintenanceBill> getBill(String id) async => _unavailable();
}
