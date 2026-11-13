import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../vehicles/domain/vehicle_type.dart';

/// A server-provided amount in minor units (paise). The app never derives an
/// amount from rates; it only formats what the backend returns.
@immutable
class Money implements Comparable<Money> {
  const Money(this.minorUnits, {this.currency = 'INR'});

  const Money.zero([this.currency = 'INR']) : minorUnits = 0;

  /// Parses `"120.00"`, `120` or `120.5` without floating-point drift for
  /// decimal strings.
  factory Money.parse(Object? amount, {String currency = 'INR'}) {
    if (amount is int) return Money(amount * 100, currency: currency);
    if (amount is num) return Money((amount * 100).round(), currency: currency);
    final text = amount?.toString().trim() ?? '';
    final match = RegExp(r'^(-?)(\d+)(?:\.(\d{1,}))?$').firstMatch(text);
    if (match == null) return Money(0, currency: currency);
    final negative = match.group(1) == '-';
    final whole = int.parse(match.group(2)!);
    final fraction = (match.group(3) ?? '').padRight(2, '0').substring(0, 2);
    final value = whole * 100 + int.parse(fraction);
    return Money(negative ? -value : value, currency: currency);
  }

  final int minorUnits;
  final String currency;

  bool get isZero => minorUnits == 0;
  bool get isPositive => minorUnits > 0;

  /// Decimal string for request bodies: `"120.00"`.
  String toDecimalString() {
    final sign = minorUnits < 0 ? '-' : '';
    final abs = minorUnits.abs();
    return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
  }

  /// "₹1,234.50" (Indian digit grouping for INR).
  String format() {
    final formatter = currency == 'INR'
        ? NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2)
        : NumberFormat.currency(name: currency, decimalDigits: 2);
    return formatter.format(minorUnits / 100);
  }

  Map<String, dynamic> toJson() => {'amount': toDecimalString(), 'currency': currency};

  @override
  int compareTo(Money other) => minorUnits.compareTo(other.minorUnits);

  @override
  bool operator ==(Object other) => other is Money && other.minorUnits == minorUnits && other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => format();
}

/// What a parking area or slot is meant for. Allocation rules for each usage
/// are configured by the society and enforced by the backend.
enum ParkingUsage {
  resident,
  visitor,
  paid,

  /// Society-owned vehicles.
  society,

  /// Management staff.
  staff,

  /// Maintenance and service vehicles.
  service,
  emergency,

  /// Authorised common use.
  common,

  /// Reserved society slots.
  reserved,
}

/// Who a vehicle at the gate belongs to.
enum VehicleCategory { resident, visitor, paid, society, staff, service, emergency }

enum PermitType { resident, temporary, visitor, paidMonthly, society, staff, service, emergency }

enum PermitStatus { active, pendingPayment, expired, revoked, suspended }

@immutable
class ParkingAreaRef {
  const ParkingAreaRef({required this.id, required this.name, this.level});

  final String id;
  final String name;

  /// "B1", "Ground", "Open"...
  final String? level;

  @override
  bool operator ==(Object other) => other is ParkingAreaRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

@immutable
class ParkingSlotRef {
  const ParkingSlotRef({required this.id, required this.number, required this.area, this.vehicleTypes = const {}});

  final String id;

  /// Society-visible slot number, e.g. "B1-042".
  final String number;
  final ParkingAreaRef area;
  final Set<VehicleType> vehicleTypes;

  /// "B1-042 · Basement 1".
  String get label => '$number · ${area.name}';

  @override
  bool operator ==(Object other) => other is ParkingSlotRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

@immutable
class PermitRef {
  const PermitRef({required this.id, required this.permitNumber, this.type, this.status, this.validUntil});

  final String id;
  final String permitNumber;
  final PermitType? type;
  final PermitStatus? status;
  final DateTime? validUntil;
}
