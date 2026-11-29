// DEVELOPMENT ONLY. Monthly maintenance bills of the mock backend: the last
// few months for every demo flat, the newest one unpaid.

import '../core/errors/app_exception.dart';
import '../features/auth/domain/app_user.dart';
import '../features/billing/domain/maintenance_bill.dart';
import '../features/parking/domain/parking_common.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';

void seedBills(MockBackend b) {
  final now = b.now;
  final flat = b.flats.firstWhere((f) => f.id == 'flat_A_1204', orElse: () => b.flats.first);
  const maintenance = Money(375000);
  const sinkingFund = Money(50000);
  const water = Money(30000);
  const total = Money(455000);

  MaintenanceBill bill(int monthsAgo, {required BillStatus status, Money paid = const Money.zero(), List<BillPayment> payments = const [], List<BillLine> extra = const []}) {
    final period = DateTime(now.year, now.month - monthsAgo);
    final lines = [
      const BillLine(label: 'Maintenance (1,250 sq ft × ₹3)', amount: maintenance),
      const BillLine(label: 'Sinking fund', amount: sinkingFund),
      const BillLine(label: 'Water charges', amount: water),
      ...extra,
    ];
    final sum = lines.fold(0, (s, l) => s + l.amount.minorUnits);
    final tag = '${period.year}-${period.month.toString().padLeft(2, '0')}';
    return MaintenanceBill(
      id: 'bill_$tag',
      billNumber: 'GR/$tag/${flat.tower}-${flat.number}',
      flat: flat,
      period: period,
      issuedAt: DateTime(period.year, period.month, 1, 9),
      dueDate: DateTime(period.year, period.month, 15),
      lines: lines,
      total: Money(sum),
      paid: paid,
      status: status,
      payments: payments,
    );
  }

  DateTime paidOn(int monthsAgo, int day) => DateTime(now.year, now.month - monthsAgo, day, 11, 30);

  b.maintenanceBills.addAll([
    // This month: issued, not yet paid (overdue once the 15th has passed).
    bill(0, status: BillStatus.unpaid),
    // Last month: paid late, with a late fee and two instalments.
    bill(
      1,
      status: BillStatus.paid,
      paid: const Money(475000),
      extra: const [BillLine(label: 'Late fee', amount: Money(20000))],
      payments: [
        BillPayment(id: 'pay_1', amount: const Money(200000), paidAt: paidOn(1, 18), method: BillPaymentMethod.upi, reference: 'UPI 4321 8765 0091'),
        BillPayment(id: 'pay_2', amount: const Money(275000), paidAt: paidOn(1, 22), method: BillPaymentMethod.cheque, reference: 'Cheque 004512'),
      ],
    ),
    bill(2, status: BillStatus.paid, paid: total, payments: [
      BillPayment(id: 'pay_3', amount: total, paidAt: paidOn(2, 9), method: BillPaymentMethod.online, reference: 'TXN 88120'),
    ]),
    bill(3, status: BillStatus.paid, paid: total, payments: [
      BillPayment(id: 'pay_4', amount: total, paidAt: paidOn(3, 12), method: BillPaymentMethod.cash),
    ]),
  ]);
}

extension MockBilling on MockBackend {
  bool _ownsBillFlat(AppUser user, FlatRef flat) => user.resident?.flats.any((f) => f.id == flat.id) ?? false;

  List<MaintenanceBill> billsFor(AppUser user, BillScope scope) {
    final mine = maintenanceBills.where((bill) => _ownsBillFlat(user, bill.flat));
    final list = mine.where((bill) => bill.isSettled == (scope == BillScope.paid)).toList();
    return scope == BillScope.due
        ? (list..sort((a, b) => a.dueDate.compareTo(b.dueDate)))
        : (list..sort((a, b) => b.period.compareTo(a.period)));
  }

  MaintenanceBill billFor(AppUser user, String id) {
    final bill = maintenanceBills.firstWhere(
      (b) => b.id == id,
      orElse: () => throw const NotFoundException('This bill no longer exists.'),
    );
    if (!_ownsBillFlat(user, bill.flat)) throw const ForbiddenException('This bill belongs to another flat.');
    return bill;
  }

  BillSummary billSummaryFor(AppUser user) {
    final due = billsFor(user, BillScope.due);
    final now = this.now;
    return BillSummary(
      outstanding: Money(due.fold(0, (sum, bill) => sum + bill.balance.minorUnits)),
      overdueCount: due.where((bill) => bill.isOverdueAt(now)).length,
      nextDueDate: due.where((bill) => !bill.isOverdueAt(now)).map((bill) => bill.dueDate).firstOrNull,
    );
  }
}
