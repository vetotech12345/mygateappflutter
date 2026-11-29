import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../parking/domain/parking_common.dart';

/// Status the society office sets on a bill. Whether an unpaid bill is
/// overdue comes from its due date ([MaintenanceBill.isOverdueAt]).
enum BillStatus { unpaid, partiallyPaid, paid, waived }

enum BillPaymentMethod {
  upi('UPI'),
  cash('Cash'),
  cheque('Cheque'),
  bankTransfer('Bank transfer'),
  online('Online');

  const BillPaymentMethod(this.label);

  final String label;
}

@immutable
class BillLine {
  const BillLine({required this.label, required this.amount});

  /// "Maintenance (1,250 sq ft × ₹3)", "Sinking fund", "Late fee".
  final String label;
  final Money amount;
}

@immutable
class BillPayment {
  const BillPayment({required this.id, required this.amount, required this.paidAt, required this.method, this.reference});

  final String id;
  final Money amount;
  final DateTime paidAt;
  final BillPaymentMethod method;

  /// UPI / cheque / transaction number recorded by the office.
  final String? reference;
}

/// One flat's maintenance bill for a month. Amounts come from the server;
/// the app only adds them up for display.
@immutable
class MaintenanceBill {
  const MaintenanceBill({
    required this.id,
    required this.billNumber,
    required this.flat,
    required this.period,
    required this.issuedAt,
    required this.dueDate,
    required this.lines,
    required this.total,
    required this.paid,
    required this.status,
    this.payments = const [],
    this.note,
  });

  final String id;
  final String billNumber;
  final FlatRef flat;

  /// First day of the billed month.
  final DateTime period;
  final DateTime issuedAt;

  /// Last day to pay without a late fee.
  final DateTime dueDate;
  final List<BillLine> lines;
  final Money total;

  /// Sum of recorded payments.
  final Money paid;
  final BillStatus status;
  final List<BillPayment> payments;
  final String? note;

  /// What is still owed (never negative).
  Money get balance {
    final left = total.minorUnits - paid.minorUnits;
    return Money(left < 0 ? 0 : left, currency: total.currency);
  }

  bool get isSettled => status == BillStatus.paid || status == BillStatus.waived || balance.isZero;

  /// Unpaid after the end of its due date.
  bool isOverdueAt(DateTime now) {
    if (isSettled) return false;
    final endOfDue = DateTime(dueDate.year, dueDate.month, dueDate.day + 1);
    return !now.isBefore(endOfDue);
  }

  /// Whole days until (positive) or since (negative) the due date.
  int daysToDue(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }
}

/// Totals for the resident's flats, shown at the top of the bills screen.
@immutable
class BillSummary {
  const BillSummary({required this.outstanding, required this.overdueCount, this.nextDueDate});

  final Money outstanding;
  final int overdueCount;
  final DateTime? nextDueDate;

  bool get allClear => outstanding.isZero;
}

/// `due`: not yet settled. `paid`: paid or waived (history).
enum BillScope { due, paid }

abstract interface class BillRepository {
  Future<BillSummary> getSummary();
  Future<Paginated<MaintenanceBill>> getBills({required BillScope scope, int page = 0, int size = 20});
  Future<MaintenanceBill> getBill(String id);
}
